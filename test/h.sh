u(){ U=$(id -u ${1}); sudo -u $1 XDG_RUNTIME_DIR=/run/user/$U WAYLAND_DISPLAY=wayland-1 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/$U/bus HYPRLAND_INSTANCE_SIGNATURE=$(ls -t /run/user/$U/hypr | head -1) "${@:2}"; }
h(){ u live hyprctl "$@"; }
