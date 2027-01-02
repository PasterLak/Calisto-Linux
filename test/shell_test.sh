#!/usr/bin/env bash
set -u
src=$(dirname "$(dirname "$(realpath "$0")")"); bin=$src/airootfs/usr/local/bin; t=$(mktemp -d); trap 'rm -rf "$t"' EXIT; bad=0
is() { [[ $2 == "$3" ]] && echo "OK $1" || { echo "FAIL $1: «$2» вместо «$3»"; bad=1; }; }

eval "$(sed -n '/^subvolumes() {/,/^}/p' "$bin/calisto-postinstall")"
findmnt() { case "$2 $3" in "SOURCE /") echo '/dev/x[/@]';; "UUID /") echo R;; "SOURCE /home") echo "$home";; "SOURCE /var/log") echo '/dev/x[/@log]';; *) return 1;; esac; }
table() { printf 'UUID=R / btrfs defaults 0 0\n%s\nUUID=D /data btrfs defaults 0 0\nUUID=E /boot/efi vfat defaults 0 2\n' "$1" > "$t/fstab"; subvolumes "$t/fstab"; awk '{print $1, $2, $4}' "$t/fstab" | cut -d, -f1 | sort | paste -sd';'; }
home=/dev/y; is "отдельный /home" "$(table 'UUID=H /home btrfs defaults 0 0')" 'UUID=D /data defaults;UUID=E /boot/efi defaults;UUID=H /home defaults;UUID=R / subvol=/@;UUID=R /var/log subvol=/@log'
home='/dev/x[/@home]'; is "весь диск" "$(table '/dev/mapper/r /home btrfs defaults 0 0')" 'UUID=D /data defaults;UUID=E /boot/efi defaults;UUID=R / subvol=/@;UUID=R /home subvol=/@home;UUID=R /var/log subvol=/@log'

battery() { mkdir -p "$t/$1/$2"; echo Battery > "$t/$1/$2/type"; echo "$3" > "$t/$1/$2/capacity"; [[ -z ${4:-} ]] || { echo "$4" > "$t/$1/$2/energy_now"; echo "$5" > "$t/$1/$2/energy_full"; }; }
charge() { CALISTO_SUPPLY=$t/$1 bash "$bin/calisto-power" --charge; }
battery one BAT0 42; is "одна батарея" "$(charge one)" 42
battery two BAT0 4 1 25; battery two BAT1 90 90 100; is "две батареи" "$(charge two)" 72
battery mix BAT0 10; battery mix BAT1 90 90 100; is "без ёмкости" "$(charge mix)" 50
mkdir "$t/none"; is "нет батареи" "$(charge none)" 100

eval "$(sed -n '/^card() {/,/^}/p' "$bin/calisto-nvidia")"
pci() { mkdir -p "$t/pci/a"; echo "$1" > "$t/pci/a/vendor"; echo "$2" > "$t/pci/a/class"; echo "$3" > "$t/pci/a/device"; CALISTO_PCI=$t/pci card && echo да || echo нет; }
is "RTX" "$(pci 0x10de 0x030000 0x2684)" да; is "GTX 1080" "$(pci 0x10de 0x030000 0x1b80)" нет; is "звук NVIDIA" "$(pci 0x10de 0x040300 0x22ba)" нет; is "AMD" "$(pci 0x1002 0x030000 0x7480)" нет
exit $bad
