# Calisto Linux

Arch Linux with a ready-made desktop: Hyprland, DankMaterialShell and a set of small programs of its own. Interface in German, Russian and English.

![Desktop](docs/desktop.jpg)

| Programs | Settings | Light theme |
|---|---|---|
| ![Programs](docs/apps.jpg) | ![Settings](docs/settings.jpg) | ![Light theme](docs/light.jpg) |

## What is inside

- Free or tiled windows, touchpad gestures, 14 themes, three graphics levels for weak and strong computers
- Own settings, program menu, editor, photo viewer, screen recorder and guide
- Graphical installer, also next to Windows, with optional encryption
- Btrfs snapshots before every update, rollback from the boot menu
- Signed updates that keep your own changes to the settings

## Guide

[English](GUIDE.en.md) · [Deutsch](GUIDE.de.md) · [Русский](GUIDE.md)

## Updates

New images already know the update server. On an older installation run this once:

    calisto-update --server https://raw.githubusercontent.com/PasterLak/Calisto-Linux/packages

Then press Super+U or run `calisto-update`. The packages are in the [`packages`](../../tree/packages) branch.

## Build the image

On Arch Linux, as root, with `archiso` installed: `build.sh`. The packages in `pkgs/` have to be built first with `tools/pkg.sh NAME`. Details are in the [Russian guide](GUIDE.md#как-пересобрать-образ).

This is a personal project and still young. Back up your files before installing.
