# Ставит окно виртуалки по центру экрана: у него нет рамки, а WSL открывает его где попало. Вызывает window.sh
Add-Type @"
using System; using System.Text; using System.Runtime.InteropServices;
public class W { public delegate bool P(IntPtr h, IntPtr l);
[DllImport("user32.dll")] public static extern bool EnumWindows(P p, IntPtr l);
[DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
[DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
[DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out R r);
[DllImport("user32.dll")] public static extern int GetSystemMetrics(int i);
[DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
[DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr a, int x, int y, int w, int c, uint f);
public struct R { public int L,T,Rt,B; } }
"@
[W]::SetProcessDPIAware() | Out-Null
$last = ''
foreach ($i in 1..40) {
  $script:hit = [IntPtr]::Zero
  [W]::EnumWindows({ param($h, $l) $s = New-Object Text.StringBuilder 300; [W]::GetWindowText($h, $s, 300) | Out-Null; if ([W]::IsWindowVisible($h) -and "$s" -like 'QEMU (Calisto-window*') { $script:hit = $h }; $true }, [IntPtr]::Zero) | Out-Null
  if ($script:hit -ne [IntPtr]::Zero) {
    $r = New-Object W+R; [W]::GetWindowRect($script:hit, [ref]$r) | Out-Null; $w = $r.Rt - $r.L; $h = $r.B - $r.T
    # Размер меняется, пока машина загружается; после каждой смены ставим заново. Сдвинутое пользователем не трогаем
    if ("$w x $h" -ne $last) { $last = "$w x $h"; [W]::SetWindowPos($script:hit, [IntPtr]::Zero, [Math]::Max(0, ([W]::GetSystemMetrics(0) - $w) / 2), [Math]::Max(0, ([W]::GetSystemMetrics(1) - $h) / 2), 0, 0, 5) | Out-Null }
    if ($args[0] -eq 'once') { break }
  }
  Start-Sleep 1
}
