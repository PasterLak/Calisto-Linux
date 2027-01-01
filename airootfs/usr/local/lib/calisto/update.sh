# Общее для calisto-update и calisto-office. Подключается через source.
case ${LANG:0:2} in
  ru) lk_ask="Прошлое обновление оборвалось, и pacman остался заблокирован. Снять блокировку и продолжить? [Y/n] "; lk_fix="Прошлое обновление оборвалось: ставлю ядро заново, чтобы система точно загрузилась."; lk_busy="Сейчас работает другая установка программ. Жду, пока она закончится, Ctrl+C отменяет.";;
  de) lk_ask="Das letzte Update wurde unterbrochen, pacman ist noch gesperrt. Sperre aufheben und fortfahren? [Y/n] "; lk_fix="Das letzte Update wurde unterbrochen: Der Kernel wird neu installiert, damit das System sicher startet."; lk_busy="Gerade läuft eine andere Installation. Bitte warten, Strg+C bricht ab.";;
  *)  lk_ask="The last update was interrupted and pacman is still locked. Remove the lock and go on? [Y/n] "; lk_fix="The last update was interrupted: reinstalling the kernel so that the system starts for sure."; lk_busy="Another installation is running. Waiting for it to finish, Ctrl+C cancels.";;
esac

# Без своего сервера yay искал бы пакеты с нашими именами в AUR, а там их может выложить кто угодно
own=()
grep -q '^\[calisto\]' /etc/pacman.conf || own=(--ignore "$(pacman -Qq | grep -E '^calisto(-|$)' | paste -sd,)")

# upgrade ПАРАМЕТРЫ yay: обновляет систему (и ставит названное), разбирается с остатками прошлого обрыва
upgrade() {
  local lock=/var/lib/pacman/db.lck a rc broken= awake=(systemd-inhibit --what=sleep:handle-lid-switch --who="Calisto Update" --why="Installing packages")
  "${awake[@]}" true 2>/dev/null || awake=(env)
  if [[ -e $lock ]] && pgrep -x pacman >/dev/null; then echo -e "\e[1;33m$lk_busy\e[0m"; while pgrep -x pacman >/dev/null; do sleep 1; done; sleep 1; fi
  if [[ -e $lock ]] && ! pgrep -x pacman >/dev/null; then
    read -rp "$lk_ask" a; [[ -z $a || $a == [yYjJдД]* ]] || return 1
    sudo rm -f "$lock" || return 1; broken=1
  fi
  "${awake[@]}" yay -Syu --answerupgrade None "${own[@]}" "$@"; rc=$?
  if [[ $broken && $rc == 0 ]]; then echo -e "\e[1;33m$lk_fix\e[0m"; sudo pacman -S --noconfirm "$(cat "/usr/lib/modules/$(uname -r)/pkgbase" 2>/dev/null || echo linux)"; rc=$?; fi
  return $rc
}
# Окно спрашивает, прежде чем закрыться крестиком: оборванное обновление может оставить систему без загрузки
window() { local title=$1; shift; exec kitty -o confirm_os_window_close=1 --title "$title" "$@"; }
