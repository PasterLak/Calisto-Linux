#!/bin/bash
# Запускает все программы из меню по очереди (внутри тестовой машины, от пользователя сеанса) и ждёт окно каждой до 12 с. Итог: OK секунды класс | FAIL
python3 - <<'P' | while IFS=$'\t' read -r id name; do
import gi; gi.require_version("Gio","2.0"); from gi.repository import Gio
for a in sorted(Gio.AppInfo.get_all(), key=lambda a: a.get_id()):
    if a.should_show(): print(a.get_id(), a.get_display_name(), sep="\t")
P
  [[ $id == org.calisto.record.desktop ]] && continue      # окна у записи экрана нет
  [[ -n $ONLY && ! $id =~ $ONLY ]] && continue
  old=$(hyprctl clients -j | jq -r '.[].address'); a=$(date +%s%N); r=FAIL
  f=$(python3 -W ignore -c 'import sys;from gi.repository import Gio;print(Gio.DesktopAppInfo.new(sys.argv[1]).get_filename())' "$id")
  hyprctl dispatch "hl.dsp.exec_cmd(\"gio launch $f >/tmp/app.log 2>&1\")" >/dev/null      # из самого сеанса: иначе polkit не найдёт окно пароля
  while (( $(date +%s%N) - a < 12000000000 )); do
    new=$(hyprctl clients -j | jq -r --arg o "$old" '.[]|select(.address as $a|$o|contains($a)|not)|"\(.address) \(.class) \(.size[0])x\(.size[1]) y\(.at[1])"' | head -1)
    [[ $new ]] && { r="OK $(( ($(date +%s%N) - a) / 100000000 ))ds"; break; }; sleep .2
  done
  echo "$r | $id | $name | ${new#* }"; [[ $r == FAIL ]] && tail -3 /tmp/app.log
  [[ $new ]] && { sleep .5; hyprctl dispatch "hl.dsp.window.close({ window = \"address:${new%% *}\" })" >/dev/null
    for _ in {1..20}; do hyprctl clients -j | grep -q "${new%% *}" || break; sleep .1; done; }      # адрес закрытого окна достаётся следующему: ждём, пока исчезнет
done
