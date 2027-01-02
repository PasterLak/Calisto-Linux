# Calisto: правила для агентов

Calisto это образ Arch Linux: Hyprland (конфиг на Lua) + DankMaterialShell 2.2 (`dms`) + свои программы на Python/GTK4. Пользователь пишет по-русски, отвечать по-русски. Интерфейс программ на трёх языках: de, ru, en.

## Карта

| Что | Где |
|---|---|
| Свои программы (`calisto-*`) | `airootfs/usr/local/bin/`, общая логика `airootfs/usr/local/lib/calisto/` |
| Настройки нового пользователя | `airootfs/etc/skel/.config/` (`hypr/`, `dms/`, `pcmanfm-qt/`, `qt6ct/`) |
| Виджеты панели и стола | `airootfs/etc/skel/.config/dms/plugins/calisto*/Widget.qml`, включаются в `plugin_settings.json` и `settings.json` |
| Клавиши | `airootfs/etc/skel/.config/hypr/dms/binds.lua` |
| Цвета всего | `calisto-theme`: одна палитра пишет файлы для оболочки, GTK, Qt, терминала |
| Свои пакеты | `pkgs/` (значки, стиль меню Qt, кнопки окон, установщик) |
| Обновления | `airootfs` делится на две части: список `pkgs/calisto/files` входит в пакет `calisto` и обновляется у пользователя, остальное только в образе. После установки и обновления работает `usr/local/lib/calisto/system-setup`, настройки пользователя переносит `migrate.py` |
| Программы образа | `packages.x86_64`; шаги сборки `airootfs/root/customize_airootfs.sh` |
| Описание для пользователя | `GUIDE.md` (в пакет копирует `tools/pkg.sh`) |

## Команды

Из Git Bash ставь `MSYS_NO_PATHCONV=1`, иначе путь `/mnt/p` испортится. Скрипт с `$` передавай через `bash -s < файл`: `wsl.exe -- bash -c "…$x…"` теряет переменные.

| Задача | Команда (WSL `calisto-build`, root, папка `/mnt/p/Linux/Calisto/src`) |
|---|---|
| Быстрая проверка логики | `python test/apps_test.py`, `python test/migrate_test.py` (можно в Windows), `bash test/shell_test.sh` (fstab, батареи, NVIDIA) |
| Выпуск обновления | поднять `VERSION`, `bash tools/release.sh`: подписанный репозиторий в `../repo`. На сервер выкладывать только по просьбе: `bash tools/publish.sh` из Git Bash заменяет ветку `packages` на GitHub, исходники уходят обычным `git push origin main` |
| Проверка окон (щелчки, края, обзор, второй экран), ~1 мин | `python3 test/windows_test.py`, когда в тестовой машине выполнен вход. Закрывает открытые там окна |
| Тестовая машина | `python3 test/vm.py start ISO`, `up`, затем `shot`, `key`, `click`, `drag`, `sh` |
| Положить правки в машину без сборки ISO | `bash test/push.sh [пакет…]` |
| Собрать пакет | `bash tools/pkg.sh ИМЯ`, журнал `/srv/ИМЯ.log` |
| Собрать ISO | `bash build.sh`, журнал `/srv/build.log`. `CALISTO_ZSTD=3` черновик: быстрее и не затирает готовый образ |

## Правила

- Правку сначала проверяй через `test/push.sh` и снимок экрана, ISO собирай один раз в конце.
- Окно `Calisto test.cmd` и диск `/srv/vm/user.qcow2` принадлежат пользователю. Проверяй только через `vm.py`: у него другой диск.
- Новая программа, нужная столу: `depends` в `pkgs/calisto/PKGBUILD` (придёт с обновлением) и `packages.x86_64`. Новый файл вне папок из `pkgs/calisto/files` в обновление не попадёт.
- `../signing` это ключ подписи: не показывать, не копировать в git, не выкладывать.
- Не правь файлы пакетов Arch в образе: обновление их затрёт. Меняй через настройки, плагин или свой пакет.
- Новый текст в окнах добавляй сразу на de, ru и en. Новую клавишу или окно вноси в `GUIDE.md`.
- Коммить только свои файлы и только когда просят.
- Комментариев в коде не писать. Неочевидное записывать в `.agent/notes.md`.

## Экономия токенов

- Снимок смотри шириной 900 (`W=900`), несколько состояний склеивай в один файл (`magick a.png b.png +append`).
- Не читай целиком `calisto-theme`, `settings.json`, `GUIDE.md`, журналы сборки: ищи нужное и читай кусок.
- Исходники оболочки лежат в `/srv/shell/src/quickshell`, pcmanfm-qt и libfm-qt в `/srv/pq`. Ищи там, а не в сети.
- Перед поиском причины прочитай `.agent/notes.md`: многое уже выяснено. Новое неочевидное дописывай туда одной строкой, устаревшее удаляй.
