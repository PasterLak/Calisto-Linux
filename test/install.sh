# Проходит установщик в виртуалке: пользователь tester, пароль test. Подключается через source, нужна функция v.
# MODE=erase (весь диск) | replace (вместо последнего раздела) | alongside (сжать раздел). Диск для двух последних готовит test/disk.sh.
MODE=${MODE:-erase}
for f in h disk; do v sh "echo $(base64 -w0 "$(dirname "${BASH_SOURCE[0]}")/$f.sh") | base64 -d > /root/$f.sh" >/dev/null; done
n(){ v click .692 .789; sleep 2; }
if [ $MODE = erase ]; then v sh 'pkill calamares; umount -R /tmp/calamares-root* 2>/dev/null; wipefs -qaf /dev/vda? /dev/vda; blkdiscard -f /dev/vda; partprobe /dev/vda'
else T=60 v sh 'pkill calamares; bash /root/disk.sh 2>&1 | grep -E "big.bin|vda|error"; mount /dev/vda1 /mnt/e; echo bcd > /mnt/e/EFI/Microsoft/Boot/BCD; sync; umount /mnt/e'; fi
v sh '. /root/h.sh; h dispatch "hl.dsp.exec_cmd(\"sudo -E calamares -d > /tmp/cala.log 2>&1\")"'
sleep 9; v sh '. /root/h.sh; h dispatch "hl.dsp.window.move({ x = 240, y = 114, window = \"class:io.calamares.calamares\" })"; h clients | grep -B9 "class: io.calamares" | grep "at:"'; sleep 5; n; n; n; sleep 3
case $MODE in
  erase) v click .284 .21;;
  replace) v click .284 .284; sleep 2; v click .65 .618;;
  alongside) v click .284 .212; sleep 2; v click .411 .618;;
esac
sleep 2; v shot part; n
v click .331 .191; sleep .5; v type tester; v click .331 .429; v type test; v click .459 .429; v type test; sleep 1; n; v shot sum
# START=1 сразу запускает установку: у установщика два вопроса, второй подтверждается мышкой
[ -z "${START:-}" ] || { n; sleep 3; v click .529 .565; sleep 4; v shot inst; }
