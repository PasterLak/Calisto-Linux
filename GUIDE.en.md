# Calisto: what is inside and how to use it

Calisto is a regular Arch Linux with a ready-made desktop. It is updated from the official Arch repositories, so there is no need to reinstall it for updates.

## Installation

1. Write the ISO to a USB stick (Ventoy, Rufus in DD mode or Fedora Media Writer).
2. Turn off Secure Boot in the BIOS.
3. Start from the stick and check Wi-Fi, sound and screen. Nothing is written to the disk until you start the installer.
4. Open "Install Calisto" on the desktop. The first page lets you choose the language.
5. On the disk page, "Erase disk" deletes the whole disk. Keep Btrfs as the file system, otherwise there are no snapshots.
6. You can also turn on encryption there: without the password nobody can read the disk. The boot menu asks for it before you choose a system. The keyboard layout there is **English**, and on an old laptop the check takes up to a minute. A forgotten password cannot be recovered.

A short assistant opens at the first login: language, internet, look, office and printers. You can skip any step, everything is also in Calisto Settings.

The live system logs in by itself: user `live`, no password. This user is not copied to the installed system.
If the screen stays black, choose "simple graphics" in the boot menu.

## Shortcuts (Super is the Windows key)

| Keys | Action |
|---|---|
| Super+F1 | list of all shortcuts |
| Super+Enter | terminal; if a folder is open, the terminal starts there |
| Space on a file | preview as on a Mac, on the desktop and in Files. Again closes it |
| Super (alone) or Super+D | programs and search |
| Super+R | quick search: programs, files, commands |
| Super+E, Super+B | files, browser |
| Super+T | tile the windows and back |
| Super+Space | one window: free or tiled |
| Super+C, Super+Q or Alt+F4 | close the window |
| Super+F, Super+Shift+F | maximize, full screen |
| Super+←, → | window to the left or right edge, as in Windows. The opposite arrow brings it back |
| Super+↑, ↓ | window over the whole desktop, back to its size, minimize. At an edge: top or bottom corner |
| Super+Alt+arrows | go to the window next to it |
| Super+Shift+←, → | window to the left or right half of the screen |
| Super+Shift+↑, ↓ | window over the whole desktop, back to the old size. In tiling mode all four swap windows |
| Super+M, Super+Shift+M | minimize, bring back |
| Super+H | show the desktop |
| Super+1…3, with Shift | workspace, move the window there |
| Super+4, with Shift | second monitor, move the window there |
| Super+Ctrl+←, → | window to the next monitor |
| Super+Tab, Super+O, Alt+Tab | overview of workspaces, all windows side by side, next window |
| Super+P, F7 | displays: position, scale. On a ThinkPad also F9 notifications, F12 Calisto settings |
| Super+V | clipboard history |
| Super+W, Super+Shift+W | random wallpaper, choose a wallpaper |
| Super+Shift+C | caffeine: do not sleep |
| Super+Shift+N | night light |
| Super+Shift+X | color picker |
| Super+L, Super+X | lock, shut down |
| Ctrl+Shift+Esc | task manager, press again to close it |
| Super+U | update the system |
| Print or Super+Shift+S, Ctrl+Print, Alt+Print | screenshot of an area, the screen, a window |
| Super+Shift+R | record the screen with sound: start and stop. Videos are in `Videos/Screencasts` |
| Alt+Shift | keyboard layout: German, Russian |

**Mouse:** drag a window by its top bar or anywhere with Super held down. Resize it at the edge or with Super and the right button.

**Touchpad:**

| Gesture | What it does |
|---|---|
| tap, tap with two fingers | click, right click |
| two fingers | scroll; in Firefox left and right go back and forward; pinch zooms |
| three or four fingers sideways | next workspace |
| three or four fingers up, down | all windows side by side, programs; the opposite gesture closes them |
| drag a window to the left or right edge, a corner, the top | half, quarter, whole desktop; dragging it away restores its size |
| pinch with four fingers | programs |
| spread four fingers | show the desktop, again to bring the windows back |

In the view of all windows (fingers up or Super+O) drag a window onto another desktop at the top, close it with the cross, or press 1, 2, 3 to go to a desktop.

Old touchpads (for example ThinkPad X220) may only recognize two fingers. Use Super+Tab, Super+D and Super+H instead.

## The desktop

- **Panel, left:** programs, three workspaces, pinned and open programs, downloads, connected drives (click to open or eject), trash. Drives also appear on the desktop.
- **Panel, center:** processor temperature, used memory in gigabytes, clock, music.
- **Panel, right:** tray, clipboard, caffeine (cup), keyboard layout, sound, network and quick settings, battery, notifications, updates, settings (gear), power (red).
- **Gear:** a click opens Calisto Settings, a right click opens all settings of the shell.
- **Sound:** a click mutes, the wheel changes the volume.
- **Notifications:** a right click turns on "Do not disturb".
- **Downloads:** a click shows the latest files, a right click opens the folder.
- **Trash:** a click opens it, a right click empties it after asking. You can drop files on it.
- **Programs (Super+D):** drag icons to sort them. Drop one icon on the middle of another to make a folder. Right click: folders, hide, put on the desktop.
- **Desktop:** right click, `Desktop Preferences`: wallpaper, icon size, what to show. Your own templates for "Create new" go to `~/Templates`, your own wallpapers to `~/Wallpaper`.

## Look

Everything is in Calisto Settings, "Appearance". The same works in the terminal:

| Command | What it changes |
|---|---|
| `calisto-theme NAME` | theme: `calisto`, `calisto-light`, `latte`, `mocha`, `tokyo`, `nord`, `gruvbox`, `rose`, `everforest`, `dracula`, `kanagawa`, `aurora`, `sunset`, `graphite`, or `auto` for colors from the wallpaper |
| `calisto-theme --colors muted` or `vivid` | muted or strong colors |
| `calisto-theme --accent COLOR`, `--folders COLOR` | accent and folder color |
| `calisto-theme --glass strong`, `soft`, `off` | transparency |
| `calisto-theme --effects full`, `light`, `off` | graphics: high, medium, low. Low has no blur, shadows, transparency or animations |
| `calisto-theme --battery same`, `full`, `light`, `off` | graphics on battery, the old value returns when plugged in |
| `calisto-theme --size`, `--gap`, `--bar`, `--icons` | size, distance, shape and icon colors of the panel |
| `calisto-theme --shape`, `--border`, `--clock` | window corners, window border, clock on the desktop |

**Light themes** are `calisto-light` and `latte`. The panel, windows, terminal and wallpaper change together. Programs that are already open may need a restart. The login screen always stays dark.

**Profile picture:** settings of the shell (Super+comma), the person icon next to the search field, the pencil: 16 ready pictures or your own.

## Commands

| Command | What it does |
|---|---|
| `calisto-update` | updates Calisto, Arch, AUR, Flatpak and the window buttons |
| `calisto-office libre` or `craft` | installs LibreOffice or ArtCraft Office |
| `calisto-nvidia` | downloads and installs the NVIDIA driver (GTX 16xx, RTX 20xx and newer) |
| `calisto-rollback [number]` | makes a snapshot the main system |
| `sudo calisto-rollback --clean` | deletes the old system left after a rollback |
| `calisto-plugins` | rebuilds the window buttons for a new Hyprland version |
| `calisto-wallpaper random` | random wallpaper |
| `calisto-settings` | Calisto Settings |
| `calisto-guide` | this guide |
| `calisto-edit FILE` | text and code editor |
| `calisto-view FILE` | photo viewer |
| `calisto-tasks` | task manager |
| `calisto-record` | record the screen: start, stop |
| `calisto-record --encoder` | shows what records the video: graphics card (`vaapi`, `nvenc`) or processor (`x264`) |

## Programs

Firefox, Nautilus (files), kitty (terminal), Calisto editor and photo viewer, Loupe (crop photos), Celluloid (video), Amberol (music), calculator, Snapshot (camera), Iotas (notes), Fragments (torrents), Papers (PDF), document scanner, Bazaar (store).

**Editor:** Ctrl+S save, Ctrl+Shift+S save as, Ctrl+O open, Ctrl+T new tab, Ctrl+W close, Ctrl+F find, Ctrl+H replace, Ctrl+G go to line, Ctrl+wheel text size. Unsaved text is not lost: after a shutdown or crash the editor opens it again.

**Photos:** the arrows go through the folder, the wheel zooms, a double click shows 1:1, R rotates, F full screen, Delete moves to the trash, Ctrl+C copies.

**Office** is not on the image, choose it in Calisto Settings. LibreOffice is proven and opens almost everything. ArtCraft Office looks like Microsoft Office but is very new, so keep copies of important documents. You can install both.

**Install more:** **Bazaar** (Flatpak from Flathub), `sudo pacman -S name` (Arch), `yay -S name` (AUR).

## Laptop

- **Power:** saver, balanced and performance are in the battery icon. Calisto Settings has separate choices for mains and battery.
- **Protect the battery:** Calisto Settings, "Protect the battery": choose a limit and press "Apply to hardware". If the laptop cannot do this, the window says so.
- **External monitor:** desktops 1–3 are on the laptop, desktop 4 on the monitor. Unplug it and its windows move to the laptop, plug it in and they return. With the lid closed only the external screen is used.
- **Power button:** a short press does nothing, so the laptop does not turn off by accident. To shut down: Super+X.
- **Low battery:** a warning at 5 %, the laptop turns itself off at 2 %.
- **Fingerprint:** if there is a reader, Calisto Settings shows "Fingerprint". Record a finger there, then the lock screen accepts it. Logging in still needs the password.
- **Firmware:** `fwupdmgr update`.

## Updates

The programs and settings of Calisto are regular packages, `calisto-update` installs them. Only packages signed by Calisto are accepted.

Your settings are kept. At the next login the old, your and the new version are compared: what you did not change is updated, what you changed stays yours. Older files are in `~/.local/state/calisto/backup` (the last five updates).

`calisto-update --server ADDRESS` sets where Calisto updates come from (`https://…`, `file:///folder`, `off`).

## Snapshots and rollback

A snapshot of the system is made before and after every installation or update with pacman, old ones are deleted automatically. Your files in `/home` are not part of it and do not change in a rollback: **this is not a backup.** For backups use Pika Backup in Calisto Settings.

If something broke after an update:
1. Open the snapshots in the boot menu and choose the last good one.
2. The system starts from it temporarily, changes outside `/home` are lost after a restart.
3. To keep it: `sudo calisto-rollback`, then restart. The old system stays on the disk as `@vor-rollback-…`. After a week the update offers to delete it.

## Drivers and settings

- **Graphics:** AMD and Intel (Mesa, Vulkan, video acceleration). NVIDIA: nouveau works right away. For GTX 16xx, RTX 20xx and newer, `Calisto Settings` has the item “NVIDIA driver”: it downloads and installs the open driver (command `calisto-nvidia`), then restart.
- **Memory:** compressed zram up to 8 GB. When memory runs out, `earlyoom` closes the largest program before the computer freezes.
- **Network:** the ufw firewall is on, incoming connections are blocked.
- **SSD:** weekly TRIM, Btrfs compression.
- **Your own Hyprland settings:** write them to `~/.config/hypr/user.lua`, it is loaded last.

## If something is wrong

| Problem | What to do |
|---|---|
| No window buttons after an update | `calisto-plugins`, then log in again. If the version is too new, wait a few days |
| Error in the Hyprland settings | check your `user.lua`, then `hyprctl reload` |
| The panel is gone | it returns by itself after a few seconds. If not: Super+Enter, then `dms restart` |
| Restore the Calisto settings | examples are in `/etc/skel/.config`, your older ones in `~/.local/state/calisto/backup` |
| `.pacnew` files after an update | `sudo pacdiff` |

## Next to Windows or another Linux

Back up important files first. In Windows turn off BitLocker (or save the key) and fast startup, then shut the computer down completely.

1. **Replace a partition:** choose the partition of the other Linux at the bottom. Windows stays.
2. **Install alongside:** choose the Windows partition and move the border. Windows gets smaller.
3. **Erase disk:** deletes the whole disk together with Windows.
4. **Manual partitioning:** mount the EFI partition as `/boot/efi` and do not format it.

The stick has GParted. Windows appears in the boot menu by itself.

**Order in the boot menu:** open **Boot Menu** in Calisto Settings, drag the systems, choose the default and the waiting time, press Save. If you run `grub-mkconfig` yourself, the order is lost. Use `sudo calisto-boot apply` instead.
