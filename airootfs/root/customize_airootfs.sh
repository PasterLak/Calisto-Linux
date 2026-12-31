#!/usr/bin/env bash
# Выполняется один раз при сборке образа, внутри системы.
set -e
locale-gen
ln -sf /usr/share/zoneinfo/Europe/Berlin /etc/localtime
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
# Настройки новых пользователей и меню загрузки готовит пакет calisto (system-setup). Проверяем, что он отработал
test -s /etc/skel/.config/calisto/theme.json; test -s /etc/skel/.local/state/calisto/version; test -s /usr/share/calisto/grub/icons/windows.png
grep -q 'class submenu' /etc/grub.d/10_linux; grep -q '/usr/share/calisto/qt-colors.conf' /etc/skel/.config/qt6ct/qt6ct.conf
# Драйвер NVIDIA лежит на образе отдельно, установщик ставит его только на машины с такой картой
mkdir -p /opt/calisto/nvidia
# Пароль при входе открывает и связку ключей, иначе программы просят его отдельно
printf '%s\n' '-auth      optional     pam_gnome_keyring.so' '-session   optional     pam_gnome_keyring.so auto_start' >> /etc/pam.d/greetd
pacman-key --init >/dev/null 2>&1; pacman-key --populate >/dev/null 2>&1
pacman -Syw --noconfirm --cachedir /opt/calisto/nvidia nvidia-open nvidia-utils egl-wayland libva-nvidia-driver
gpgconf --homedir /etc/pacman.d/gnupg --kill all || true
rm -rf /etc/pacman.d/gnupg /var/lib/pacman/sync/*
find /etc -name '*.pacnew' -delete
