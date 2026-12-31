#!/usr/bin/env bash
# Открывает Calisto окном на рабочем столе Windows (QEMU через WSLg). Запуск: «Calisto test.cmd» рядом с ISO.
# Диск машины /srv/vm/user.qcow2 остаётся между запусками. Аргумент reset стирает его, disk загружает установленную систему без ISO.
# Рисует видеокарта Windows (virtio-gl поверх d3d12 из WSL). GPU=off: рисует процессор, если 3D не заводится. ADAPTER: часть имени видеокарты.
RES=${RES:-1920x1080}   # разрешение экрана машины
D=/srv/vm; mkdir -p $D; cd $D
export DISPLAY=:0 WAYLAND_DISPLAY=wayland-0 XDG_RUNTIME_DIR=/mnt/wslg/runtime-dir PULSE_SERVER=unix:/mnt/wslg/PulseServer
if [[ ${GPU:-on} == off ]]; then export GDK_BACKEND=x11; vga=virtio-vga; ui=gtk,zoom-to-fit=on,window-close=on,show-menubar=off
else vga=virtio-vga-gl; ui=sdl,gl=on,window-close=on      # через X11 кадр 3D обрезается до 480 строк, поэтому Wayland
  export SDL_VIDEODRIVER=${SDL_VIDEODRIVER:-wayland} LD_LIBRARY_PATH=/usr/lib/wsl/lib GALLIUM_DRIVER=d3d12 MESA_D3D12_DEFAULT_ADAPTER_NAME=${ADAPTER:-NVIDIA}; fi
if pgrep -f 'name Calisto-window' >/dev/null; then echo "Окно уже открыто"; exit 0; fi
[[ $1 == reset ]] && rm -f user.qcow2 user-vars.fd
[[ -f user.qcow2 ]] || qemu-img create -q -f qcow2 user.qcow2 60G
[[ -f user-vars.fd ]] || cp /usr/share/edk2/x64/OVMF_VARS.4m.fd user-vars.fd
iso=$(ls -t "$(dirname "$(realpath "$0")")"/../../calisto-*.iso | head -1); cd=()
fast=/srv/build/out/$(basename "$iso"); [[ -f $fast && $(stat -c %s "$fast") == $(stat -c %s "$iso") ]] && iso=$fast     # тот же образ на быстром диске WSL
[[ $1 == disk ]] || cd=(-drive "file=$iso,if=none,id=cd,media=cdrom,readonly=on" -device virtio-scsi-pci -device scsi-cd,drive=cd,bootindex=0)
# QEMU передаёт гостю размер окна как разрешение экрана, поэтому держим окно нужного размера, пока машина загружается
size() {
  for i in $(seq 60); do
    w=$(xdotool search --name 'Calisto-window' 2>/dev/null | tail -1)
    [[ -n $w ]] && [[ $(xdotool getwindowgeometry "$w" | awk '/Geometry/{print $2}') != "$RES" ]] && xdotool windowsize "$w" "${RES%x*}" "${RES#*x}"
    sleep 1
  done
}
if [[ ${GPU:-on} == off ]]; then size &
else /mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(wslpath -w "$(dirname "$(realpath "$0")")/center.ps1")" >/dev/null 2>&1 & fi
exec qemu-system-x86_64 -name Calisto-window,process=calisto-window -enable-kvm -machine q35 -cpu host -smp 8 -m 5G \
  -drive if=pflash,format=raw,readonly=on,file=/usr/share/edk2/x64/OVMF_CODE.4m.fd -drive if=pflash,format=raw,file=user-vars.fd \
  -device $vga,xres=${RES%x*},yres=${RES#*x} -display $ui -device qemu-xhci -device usb-tablet -device usb-kbd \
  -nic user,model=virtio-net-pci -audiodev pa,id=snd -device intel-hda -device hda-duplex,audiodev=snd \
  -qmp unix:user-qmp.sock,server,nowait -device virtio-serial -chardev socket,path=user-ga.sock,server=on,wait=off,id=ga -device virtserialport,chardev=ga,name=org.qemu.guest_agent.0 \
  -drive file=user.qcow2,if=virtio,discard=unmap "${cd[@]}"
