# Заметки по проекту

Только то, чего не видно из кода. Одна строка на факт.

## Оболочка (dms)
- QML встроен в `/usr/bin/dms`, в системе файлов его нет. Читать исходники тега v2.2.2.
- `dms ipc call settings set КЛЮЧ ЗНАЧЕНИЕ` меняет только простые значения, списки и объекты нельзя.
- `FolderListModel` с несуществующей папкой молча показывает текущую. Поэтому `calisto-session` заранее создаёт папку корзины.
- Профили `acProfileName` и `batteryProfileName`: "" не менять, 0 экономия, 1 баланс, 2 производительный. Действуют только при наличии батареи.

- Своего цвета у встроенных кнопок панели нет, поэтому правая часть панели из плагинов `calisto*` на основе `calistoKit/Pill.qml`. Цвета пишет `calisto-theme` в `~/.config/calisto/panel.json`.
- Тёмная полоса под прозрачной панелью это её тень (`barElevationEnabled`), включена только при `--bar solid`.

## Питание
- Стоит `tuned-ppd` вместо `power-profiles-daemon`: у второго профиль performance есть не на всяком железе (в виртуалке нет). API D-Bus тот же. `sysctl` из `/etc/sysctl.d` tuned не перебивает (проверено: swappiness остаётся 150).

## Рабочий стол
- Значки и меню стола рисует pcmanfm-qt. Скругление меню и подмену пункта «Desktop Preferences» на `calisto-desk` делает стиль Qt `pkgs/calisto-qt-style`; пункт он узнаёт по значку `preferences-desktop`.
- pcmanfm-qt при выходе записывает свои настройки. Менять `settings.conf` можно только после его остановки.
- Пункты «Создать» берутся из папки шаблонов, её наполняет `calisto-session` один раз (`~/.config/calisto/templates-done`).
- Hyprland отдаёт клавиатуру слою стола (OnDemand) от одного движения мыши над ним, хотя окно считает активным: меню программ закрывалось, поиск в настройках не печатал. Настройки `follow_mouse` не помогают. `DeskKeyboard` в `pkgs/calisto-qt-style` даёт столу клавиатуру только после щелчка; функции LayerShellQt берёт через `dlsym` из самого pcmanfm-qt, чтобы стиль не получил лишней зависимости. Ушедший фокус возвращает явный `hl.dsp.focus`.

- Вторая команда `pcmanfm-qt`, запущенная раньше, чем стол занял имя `org.pcmanfm.PCManFM` на D-Bus, сама становится главной и закрывается: стол чёрный. `calisto-desktop` ждёт имя и поднимает стол, если он упал.
- У программ GTK4 с кнопками в своей шапке рамку hyprbars отключать в `plugins.lua`, иначе заголовка два.

- Окна под панель не пускает `fit()` в `calisto.lua`: при открытии и проверкой раз в 0,3 с (hyprbars съедает отпускание мыши, событием это не поймать). Зазор задают `spacing` и `bottomGap` панели (`GAP` в `calisto-theme`).
- В `hl.gesture` имена щипка наоборот: `pinchin` это развести пальцы. Проверять жесты: `test/touchpad.py` внутри машины.

## Меню программ
- `calisto-apps` только зовёт службу по D-Bus (`busctl`), само окно в `/usr/local/lib/calisto/apps.py`. Python ради одного вызова на слабом ноутбуке стоил секунды.
- Окно нарочно не закрывается при потере фокуса: иначе оно пропадало при перетаскивании.
- Удалённые программы остаются в `apps.json`, чтобы порядок не сбивался при обновлениях.

## Скорость
- Каждый кадр слоя с размытием стоит дорого: анимация колец на часах держала Hyprland на 31 % ядра в простое, без неё 4 %. Виджеты менять редко и без анимации.
- Окна на GTK без картинок и прокрутки кода рисовать через `GSK_RENDERER=cairo`: меню 0,2 с вместо 1,5 с, 100 МБ вместо 415. Переменную не передавать запускаемым программам. GTK создаёт отрисовку заново при каждом показе окна, поэтому убирать её у себя нельзя.
- Live-образ: `systemd.condition_needs_update=0` пропускает `ldconfig` (7,7 с). `10-calisto.preset` не даёт systemd включить networkd и homed при первом запуске.

## Проверка в машине
- Экран ноутбука: `RES=1360x768 CPUS=2 vm.py start ISO`. На ширине 1366 снимок выходит перекошенным, это QEMU.
- Температуры процессора в виртуалке нет, на панели прочерк.
- Автовход greetd срабатывает один раз за загрузку, `push.sh` для этого удаляет `/run/greetd*.run`.
- Окно `Calisto test.cmd` рисует видеокарта: `virtio-vga-gl` + Mesa d3d12 (нужны `qemu-hw-display-virtio-vga-gl`, `virglrenderer`, `qemu-ui-sdl`, `LD_LIBRARY_PATH=/usr/lib/wsl/lib`). Только SDL через Wayland: через X11 видно лишь верхние 480 строк. `GDK_BACKEND=x11` убирает рамку окна. `vm.py shot` с 3D не работает. Проверка: в журнале Hyprland `Renderer: virgl (D3D12 (NVIDIA…))`. Запасной режим `GPU=off`.
- `FAST=1 test/push.sh` кладёт файлы без перезапуска сеанса.
- `pkill -f ИМЯ` внутри `vm.py sh` убивает и саму команду, если имя есть в её строке: писать `[и]мя` и отдельным вызовом.

## Графика, питание, корзина (31.12.2026)
- `effects` в theme.json = «Графика» в окне Calisto. `battery` = графика от аккумулятора, `plugged` = что вернуть у розетки. Следит `calisto-power` (udevadm monitor). Проверка в машине: `modprobe test_power`, писать on/off в `/sys/module/test_power/parameters/{ac_online,usb_online}` (оба!).
- Открытые окна GTK 4 не перечитывают gtk.css. Сплошной фон в низкой графике включает `@media (prefers-reduced-motion: reduce)` в apps.css; ключ отдаёт свой бэкенд портала `lowportal.py` внутри calisto-apps (portal-gtk 1.15 его не знает). После правки hyprland-portals.conf перезапусти xdg-desktop-portal. `force_rgbx` в Hyprland не годится: чёрные прямоугольники вокруг меню.
- Приём файлов мышкой: DropArea из PluginComponent в кнопках с horizontalBarPill не создаётся, поэтому своя в Pill.qml.
- vm.py drag: `STEPS=80` (плавно). С 20 шагами Qt иногда не начинает перенос, это ошибка теста, а не стола. Клавиша y в машине это z (немецкая раскладка).
- Порядок на столе: SortColumn=crtime. user-home.desktop создаётся заново при каждом входе, поэтому calisto-desktop закрепляет его первым.
- Панель на 1366: слева у всех `overflowMode: bar`, у программ не больше 3 открытых сверх закреплённых (+N), иначе левая часть пряталась целиком.
- `test/apps.sh`: запускает все программы меню и ждёт их окна. Консольным программам нужен xdg-terminal-exec, GParted нужен xhost.
- `dms ipc call control-center …` не работает: на панели нет штатной кнопки. Быстрые настройки: `dms ipc call widget toggle calistoNetwork` (так открывается любой наш плагин).
- `test/apps.sh`: Камера сначала показывает окно разрешения портала, поэтому её FAIL ложный, проверяй отдельно.

## Пакеты, обновления, установка (31.12.2026)
- mkarchiso кладёт airootfs до пакетов, поэтому `build.sh` убирает из профиля всё, что входит в `calisto` (иначе «exists in filesystem»).
- `/etc/skel` пакету не принадлежит: его каждый раз строит `system-setup` из `/usr/share/calisto/skel`. Чистая копия лежит в `~/.local/state/calisto/skel`, с ней `migrate.py` сравнивает файлы пользователя.
- Без секции `[calisto]` в pacman.conf yay искал бы наши пакеты в AUR, поэтому `calisto-update` передаёт `--ignore`. Недоступный сервер останавливает всё обновление, как и любой другой репозиторий.
- Шифрование: LUKS1 (GRUB не умеет Argon2), ключ в initramfs, `encrypt` в HOOKS и `cryptdevice` дописывает `calisto-postinstall`. Пароль у GRUB на английской раскладке.
- Проверка обновления: копия src в `/srv/reltest`, номер выше, `tools/release.sh`, `python3 -m http.server 8700` в папке repo, в машине `calisto-update --server http://10.0.2.2:8700`.
- В установщике после «Install» есть второй вопрос, клавиша Enter его не подтверждает: `v click .529 .565`.
- Память ПК: машине хватает `MEM=3G` после установки; фоновые команды Claude Code при нехватке памяти убивает.
- Снимок snap-pac «pre» содержит `/var/lib/pacman/db.lck`, поэтому `calisto-rollback` его удаляет.
- Пароль в тесте печатать не раньше, чем экран входа виден на снимке: после `drop_caches` он появляется позже 7 с после старта процесса, и текст теряется. Выглядит как зависший вход, но в журнале нет попытки.
- После отладки диска машины через `qemu-nbd` обязательно `umount` и `qemu-nbd -d`: мёртвый nbd с примонтированным btrfs тормозит весь WSL в десятки раз.
- Hyprland принимает от программы `set_minimized`, но события `window.minimize` не шлёт и умение не объявляет, GTK отключает кнопку. Это исправляет свой плагин `pkgs/calisto-hyprbars/minimize.cpp` (в пакете `calisto-hyprbars`, пересобирает `calisto-plugins`). Свои программы сворачивает `minimize.py`: группу действий класть до создания заголовка.
- `hyprctl output create headless` в тестовой машине сбивает мышь до перезапуска сеанса.
- «Настройки Calisto» держит наготове служба `calisto-welcome --gapplication-service` (около 45 МБ, на машинах меньше 2,5 ГБ не запускается), зовёт её `calisto-settings` по D-Bus. После закрытия окно строится заново, перед показом сверяются `theme.json` и `dms/settings.json`. Настройки оболочки кнопка `calistoSettings` загружает через 15 с после входа.
- Аватар выбирают на странице `user_accounts` в настройках оболочки. Папку с готовыми картинками подставляет `calistoSettings` через `CacheData.fileBrowserSettings.profile.lastPath`.
- Команда `pkill -f имя` внутри `vm.py sh` убивает и сам этот вызов, если имя есть дальше в строке: останавливать отдельной командой.
- `dms run` после падения оболочки сам не поднимается: его держит цикл в `calisto-session`. Вместе с `allow_session_lock_restore` это возвращает экран блокировки, иначе Hyprland показывает «lockscreen app died».
- Битая картинка в `/var/lib/AccountsService/icons` роняла экран входа в чёрный экран: читать её только под `try`.
- Nautilus не отдаёт список вкладок по D-Bus. Вкладку корзины закрывает `send_shortcut` Ctrl+W: последняя вкладка закрывает и окно.
- Слабую видеокарту при первом входе узнаёт `calisto-session` по строкам «Using: OpenGL ES» и «Renderer» в `hyprland.log` (HD3000 это ES 3.0) и ставит среднюю графику.
- `systemd-oomd` без `ManagedOOM` ничего не делает, поэтому `earlyoom`; параметры в `earlyoom.service.d/calisto.conf`.
- Светлые темы перечислены в `LIGHT` в `calisto-theme`, признак `light` лежит в `theme.json` и `hypr/theme.lua`. Свои окна GTK берут его через `look.follow()`. При смене светлого на тёмное стол pcmanfm-qt останавливается и запускается заново, иначе он затрёт цвет подписей.
- Обои 19 и 20 светлые (`make-abstract.py … 19 20`). `calisto-wallpaper random` берёт встроенные обои только под яркость темы.
- Подсказка клавиш: `calisto-keys` переводит вывод `dms keybinds show hyprland` и кладёт его в `~/.config/dms/cheatsheets/calisto.json`. Новая клавиша в `binds.lua`: перевод добавить в `TEXT`, иначе попадёт в «Свои» без перевода.
- Руководство: `GUIDE.md` (ru, с разделами для разработки), `GUIDE.de.md`, `GUIDE.en.md`. Показывает `calisto-guide`, он понимает заголовки `##`, таблицы, списки, `**` и обратные кавычки.
- Запись: `calisto-record` один раз пробует VAAPI и NVENC через ffmpeg, итог в `~/.cache/calisto/encoder` до смены ядра. Если запись видеокартой оборвалась в первые 5 секунд, повторяет через x264.
- Отпечаток проверяется без датчика: в юнит fprintd добавить `FP_VIRTUAL_DEVICE=/run/x.sock`, снять `ProtectSystem`, `RestrictAddressFamilies`, `PrivateUsers`; в сокет писать `SCAN имя`. Окно запускать из сеанса (`hyprctl dispatch exec`), снаружи polkit отказывает.
- Правый щелчок по столу не должен переводить слой в Exclusive: смена через 80 мс закрывала только что открытое меню.
- `calisto-view`: GTK держит копию показанной текстуры в памяти видеокарты, пока жив объект текстуры. Поэтому в кэше лежат кадры glycin, а текстура создаётся при показе.
- Обновления лежат в ветке `packages` (один коммит, перезаписывается `tools/publish.sh`), pacman берёт их через raw.githubusercontent.com, кэш там до 5 минут. Адрес прописан в `airootfs/etc/pacman.conf` образа.
- Super+стрелки (`calisto.snap(d, true)`) ведут себя как в Windows: половины, четверти, весь стол, свернуть; переходы между положениями в `next_cell`. Super+Shift+стрелки прежние, фокус на Super+Alt+стрелки.
- Archiso сам копирует образ в RAM (не с CD, образ < 4 ГБ, памяти больше образа + 2 ГБ) и убирает `/run/archiso/bootmnt`. Путь к образу для установщика: ссылка `/run/calisto/airootfs.sfs` из `calisto-live`. В виртуалке проверять с `USB=1 MEM=9G`: с CD копирования нет.
- Hyprland с `scale = "auto"` даёт экрану 14" Full HD масштаб 1.5 (1280×720 точек). `hypr/panel.lua` читает EDID встроенного экрана и ставит 1.2; настройки пользователя грузятся позже и важнее.
- Окно установщика не должно расти само (`noexpand`): на «Summary» оно вырастало за край экрана вместе с кнопками.
- Размер окон панели: `density: dense` и `fontScale: 0.9` в `settings.json` уменьшают центр управления; у часов, питания и уведомлений ширина жёстко задана в оболочке, её меняют `Binding` в `calistoStats`, `calistoBattery`, `calistoBell`. Чтобы сама панель не сжалась, у неё свои `widgetPadding: 8` и `fontScale: 1.1`.
- Диски: `calisto-drives` (Gio.VolumeMonitor) пишет `$XDG_RUNTIME_DIR/calisto-drives.json` для виджета `calistoDrives` и ярлыки `calisto-drive-*.desktop` на стол. `metadata::trust` надо ставить до смены прав: стол перечитывает файл только по событию, иначе рисует знак «не проверен». Окно автозапуска pcmanfm-qt (`AutoRun`) открывало диски мимо Nautilus, оно выключено.
- Пробел: в Nautilus это `sushi`, на столе его зовёт `calisto-qt-style` через D-Bus и отдаёт клавиатуру, иначе Esc уходит столу.
- Занятая память: всего минус доступно, как в btop. `DgopService.usedMemoryKB` меньше: не считает общую память.
- pcmanfm-qt сам стирает место домашней папки из `desktop-items-*.conf`, поэтому `calisto-desktop` дописывает его при каждом входе.
- Развёрнутое окно Hyprland не поднимается через `bring_to_top`, пока над ним окна, открытые позже: остальные надо опустить `alter_zorder bottom`. Плиточное окно всегда ниже свободных, поэтому в свободном режиме `calisto.lua` делает его свободным при щелчке и стрелках. Режим плитки хранится в папке сеанса Hyprland, иначе `hyprctl reload` (смена темы) его сбрасывал.
- Все окна рядом: плагин-служба `calistoWindows` (IPC `calisto-windows open|close|toggle|down`), жесты зовут его из `M.swipe`. В движке QML оболочки нет `Array.flat`.
- Пока открыт слой с `WlrKeyboardFocus.Exclusive`, выбор окна не держится: при закрытии слоя Hyprland возвращает фокус прежнему окну. Окно выбирать после закрытия слоя.
- Конец перетаскивания Lua не видит. Его ловит плагин `minimize.cpp` (сигнал `dragController`) и зовёт `calisto.dropped` через `hyprctl eval`.
- В `ClippingRectangle` у вложенных элементов `parent` это внутренний слой, а не сам прямоугольник: обращаться по `id`.
- «Сделать фоном» в Nautilus идёт через портал Wallpaper. Ни hyprland, ни gtk его не дают, отвечает `lowportal.py` (служба `calisto-apps`).
- docx, odt, epub по типу считаются zip, и без своей программы их молча «открывал» Nautilus. Их ловит `calisto-noapp` (передаёт файл найденной программе или предлагает установить). «Сжать» на столе (pcmanfm-qt) требует `file-roller`.
