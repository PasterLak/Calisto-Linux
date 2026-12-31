#!/usr/bin/env python3
"""Тестовая виртуалка (запускать в WSL от root).
vm.py start ISO [--bios] [--disk-only] | stop | shot ИМЯ | key meta_l-ret ... | type ТЕКСТ | click X Y [кнопка] (0..1) | move X Y [X Y ...] | sh КОМАНДА | wait СЕК"""
import base64, json, os, socket, subprocess, sys, time
D = "/srv/vm"; os.makedirs(D, exist_ok=True); QMP, GA = f"{D}/qmp", f"{D}/ga"
OUT = os.environ.get("SHOTS", D)

def qmp(*cmds):
    s = socket.socket(socket.AF_UNIX); s.connect(QMP); f = s.makefile("rw"); f.readline()
    r = None
    for c in ({"execute": "qmp_capabilities"},) + cmds:
        f.write(json.dumps(c) + "\n"); f.flush()
        while True:
            r = json.loads(f.readline())
            if "return" in r or "error" in r: break
        if "error" in r: print(r["error"])
    return r

def ga(cmd, timeout=60):
    s = socket.socket(socket.AF_UNIX); s.settimeout(8); s.connect(GA); f = s.makefile("rw")
    def q(e, **a):
        f.write(json.dumps({"execute": e, "arguments": a}) + "\n"); f.flush(); return json.loads(f.readline())["return"]
    pid = q("guest-exec", path="/bin/bash", arg=["-c", cmd], **{"capture-output": True})["pid"]
    end = time.time() + timeout
    while time.time() < end:
        r = q("guest-exec-status", pid=pid)
        if r["exited"]:
            for k in ("out-data", "err-data"):
                if k in r: print(base64.b64decode(r[k]).decode(errors="replace"), end="")
            return r.get("exitcode")
        time.sleep(.2)
    print("TIMEOUT")

def key(combo):
    qmp({"execute": "send-key", "arguments": {"keys": [{"type": "qcode", "data": k} for k in combo.split("-")], "hold-time": 80}})

a = sys.argv[1:]; c = a.pop(0)
if c == "start":
    bios = "--bios" in a; disk = "--disk-only" in a; iso = [x for x in a if not x.startswith("--")]
    for p in (QMP, GA):
        if os.path.exists(p): os.unlink(p)
    if not os.path.exists(f"{D}/disk.qcow2"): subprocess.run(["qemu-img", "create", "-q", "-f", "qcow2", f"{D}/disk.qcow2", "40G"], check=True)
    if not os.path.exists(f"{D}/vars.fd"): subprocess.run(["cp", "/usr/share/edk2/x64/OVMF_VARS.4m.fd", f"{D}/vars.fd"], check=True)
    q = ["qemu-system-x86_64", "-enable-kvm", "-cpu", "host", "-smp", os.environ.get("CPUS", "6"), "-m", os.environ.get("MEM", "5G"), "-display", "none", "-daemonize", "-pidfile", f"{D}/pid",
         "-device", "virtio-vga,xres=%s,yres=%s" % tuple(os.environ.get("RES", "1600x900").split("x")), "-device", "qemu-xhci", "-device", "usb-tablet", "-device", "usb-kbd",
         "-nic", "user,model=virtio-net-pci", "-qmp", f"unix:{QMP},server,nowait", "-device", "virtio-serial",
         "-chardev", f"socket,path={GA},server=on,wait=off,id=ga", "-device", "virtserialport,chardev=ga,name=org.qemu.guest_agent.0",
         "-drive", f"file={D}/disk.qcow2,if=virtio,discard=unmap", "-serial", f"file:{D}/serial.log"]
    if not bios: q += ["-machine", "q35", "-drive", "if=pflash,format=raw,readonly=on,file=/usr/share/edk2/x64/OVMF_CODE.4m.fd", "-drive", f"if=pflash,format=raw,file={D}/vars.fd"]
    if iso and os.environ.get("USB"): q += ["-device", "qemu-xhci", "-drive", f"file={iso[0]},if=none,id=cd,format=raw,readonly=on", "-device", "usb-storage,drive=cd,bootindex=0"]
    elif iso: q += ["-drive", f"file={iso[0]},if=none,id=cd,media=cdrom,readonly=on", "-device", "virtio-scsi-pci", "-device", "scsi-cd,drive=cd,bootindex=0"]
    subprocess.run(q, check=True); print("started")
elif c == "stop": qmp({"execute": "quit"})
elif c == "shot":
    qmp({"execute": "screendump", "arguments": {"filename": f"{D}/s.ppm"}}); time.sleep(.3)
    subprocess.run(["magick", f"{D}/s.ppm", "-resize", os.environ.get("W", "1100") + "x", f"{OUT}/{a[0]}.png"], check=True)
elif c == "key":
    for k in a: key(k); time.sleep(.25)
elif c == "type":
    M = {" ": "spc", ".": "dot", "-": "slash", "\n": "ret"}
    for ch in " ".join(a): key(M.get(ch, ch) if not ch.isupper() else "shift-" + ch.lower()); time.sleep(.13)
elif c == "click":
    x, y = (int(float(v) * 32767) for v in a[:2]); b = a[2] if len(a) > 2 else "left"
    qmp({"execute": "input-send-event", "arguments": {"events": [{"type": "abs", "data": {"axis": "x", "value": x}}, {"type": "abs", "data": {"axis": "y", "value": y}}]}}); time.sleep(.15)
    for down in (True, False):
        qmp({"execute": "input-send-event", "arguments": {"events": [{"type": "btn", "data": {"down": down, "button": b}}]}}); time.sleep(.08)
elif c == "move":
    p = [int(float(v) * 32767) for v in a]; at = p[:2]
    for tx, ty in [(p[i], p[i + 1]) for i in range(0, len(p), 2)]:
        for i in range(1, 13):
            x, y = (int(s + (e - s) * i / 12) for s, e in zip(at, (tx, ty)))
            qmp({"execute": "input-send-event", "arguments": {"events": [{"type": "abs", "data": {"axis": k, "value": q}} for k, q in (("x", x), ("y", y))]}}); time.sleep(.02)
        at = (tx, ty)
elif c == "drag":       # drag x1 y1 x2 y2
    x1, y1, x2, y2 = map(float, a[:4]); n = int(os.environ.get("STEPS", "20"))   # STEPS=80: плавно, как рукой
    mv = lambda x, y: qmp({"execute": "input-send-event", "arguments": {"events": [{"type": "abs", "data": {"axis": k, "value": int(q * 32767)}} for k, q in (("x", x), ("y", y))]}})
    btn = lambda d: qmp({"execute": "input-send-event", "arguments": {"events": [{"type": "btn", "data": {"down": d, "button": "left"}}]}})
    mv(x1, y1); time.sleep(.2); btn(True); time.sleep(.2)
    for i in range(1, n + 1): mv(x1 + (x2 - x1) * i / n, y1 + (y2 - y1) * i / n); time.sleep(.6 / n)
    if os.environ.get("HOLD"): sys.exit()      # HOLD=1: не отпускать, чтобы снять кадр
    time.sleep(.3); btn(False)
elif c == "sh": sys.exit(ga(" ".join(a), int(os.environ.get("T", "60"))) or 0)
elif c == "up":
    end = time.time() + int(a[0]) if a else time.time() + 90
    while time.time() < end:
        try:
            if ga("true", 5) == 0: print("agent up"); break
        except Exception: time.sleep(1)
    else: print("no agent")
elif c == "wait": time.sleep(float(a[0]))
