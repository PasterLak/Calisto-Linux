#!/usr/bin/env bash
# Выполняется один раз при сборке образа, внутри системы.
set -e
locale-gen
ln -sf /usr/share/zoneinfo/Europe/Berlin /etc/localtime
glib-compile-schemas /usr/share/glib-2.0/schemas
sed -i 's/^hosts:.*/hosts: mymachines mdns_minimal [NOTFOUND=return] resolve [!UNAVAIL=return] files myhostname dns/' /etc/nsswitch.conf
sed -i 's/^ENABLED=.*/ENABLED=yes/' /etc/ufw/ufw.conf
systemctl enable NetworkManager bluetooth greetd calisto-live ufw cups.socket avahi-daemon \
  tuned tuned-ppd systemd-timesyncd systemd-resolved fstrim.timer paccache.timer snapper-cleanup.timer \
  grub-btrfsd vmtoolsd vmware-vmblock-fuse vboxservice systemd-oomd
systemctl --global enable pipewire.socket pipewire-pulse.socket wireplumber
fc-cache -r
rm -f /usr/share/applications/calamares.desktop /usr/share/wayland-sessions/hyprland-uwsm.desktop
sed -i 's/^#\?GRUB_BTRFS_SUBMENUNAME=.*/GRUB_BTRFS_SUBMENUNAME="Calisto Snapshots"/' /etc/default/grub-btrfs/config
systemctl set-default graphical.target
# Цвета темы по умолчанию для новых пользователей
XDG_CONFIG_HOME=/etc/skel/.config python3 /usr/local/bin/calisto-theme calisto --files
cp /etc/skel/.config/calisto/qt-colors.conf /usr/share/calisto/
sed -i 's|/etc/skel/.config/calisto/qt-colors.conf|/usr/share/calisto/qt-colors.conf|' /etc/skel/.config/qt6ct/qt6ct.conf
# kitty: обычный значок терминала вместо кота
mkdir -p /usr/local/share/applications; sed 's/^Icon=.*/Icon=terminal/' /usr/share/applications/kitty.desktop > /usr/local/share/applications/kitty.desktop
# Меню GRUB: без строк «Loading…», у пунктов свои значки, Windows без имени раздела
sed -i "/echo.*\"\$message\"/d; /Advanced options for/s/ \\\\\$menuentry_id_option/ --class submenu&/" /etc/grub.d/10_linux
sed -i "s/ \\\\\$menuentry_id_option 'uefi-firmware'/ --class settings&/" /etc/grub.d/30_uefi-firmware
sed -i "s/^menuentry '\$(echo \"\${LONGNAME} \$onstr\"/menuentry '\$(echo \"\${LONGNAME}\"/" /etc/grub.d/30_os-prober
sed -i "s/^submenu '\${submenuname}'/& --class submenu/" /etc/grub.d/41_snapshots-btrfs
for f in 10_linux 30_uefi-firmware 30_os-prober 41_snapshots-btrfs; do bash -n /etc/grub.d/$f; done
# Тема GRUB: шрифт и значки систем
g=/usr/share/calisto/grub; mkdir -p $g/icons
for s in 18 20 32; do grub-mkfont -n Calisto -s $s -o $g/calisto-$s.pf2 /usr/share/fonts/Adwaita/AdwaitaSans-Regular.ttf 2>/dev/null; done
cp /usr/share/calisto/logo.png $g/icons/calisto.png
icon() { local f; f=$(find -L /usr/share/icons/Colloid-Grey-Nord-Dark /usr/share/icons/Colloid-Grey-Nord-Light -path '*scalable*' -name "$2.svg" | head -1); [[ -n $f ]] && rsvg-convert -w 64 -h 64 "$f" -o "$g/icons/$1.png" || echo "GRUB: нет значка $2"; }
icon windows distributor-logo-windows; icon fedora distributor-logo-fedora; icon gnu-linux distributor-logo-archlinux; icon submenu preferences-system-time; icon settings preferences-system
# Драйвер NVIDIA лежит на образе отдельно, установщик ставит его только на машины с такой картой
mkdir -p /opt/calisto/nvidia
# Пароль при входе открывает и связку ключей, иначе программы просят его отдельно
printf '%s\n' '-auth      optional     pam_gnome_keyring.so' '-session   optional     pam_gnome_keyring.so auto_start' >> /etc/pam.d/greetd
pacman-key --init >/dev/null 2>&1; pacman-key --populate >/dev/null 2>&1
pacman -Syw --noconfirm --cachedir /opt/calisto/nvidia nvidia-open nvidia-utils egl-wayland libva-nvidia-driver
gpgconf --homedir /etc/pacman.d/gnupg --kill all || true
rm -rf /etc/pacman.d/gnupg /var/lib/pacman/sync/*
find /etc -name '*.pacnew' -delete
