# a4w: Arch for Wits

> **Unofficial student project.** Arch for Wits is a personal project by a Wits student. It is
> not made, endorsed or supported by the University of the Witwatersrand. The desktop uses the
> colours of wits.ac.za; the Wits name, logo and brand belong to the University, and no Wits logo
> is included.

![Animation of the install: a plain terminal on a fresh Arch install runs bash a4w/install.sh, twelve squares fill up and become the WITS logo, and the view pulls back to show the Arch for Wits desktop](assets/showcase.gif)

## Setup
To set this up make sure you are not signed in as root user but as a user with sudo privileges. 

Type these cmds into the terminal
```sh
sudo pacman -S git  
```

```sh
git clone https://github.com/Nyxzore/a4w
```

```sh
bash a4w/install.sh
```

The install takes 30 minutes to an hour or more and downloads several GB. It upgrades the whole
system. Stay nearby: you will be asked for your password and some questions. Press
Enter to accept the default, but type `y` if it asks to remove a conflicting package.

## After install
1. Reboot (type `reboot`).
2. At the text login on the first screen, log in with your username and password. The desktop
   starts by itself; there is no graphical login screen.

## Keyboard shortcuts

SUPER is the ⊞ (Windows) key. Press SUPER+/ on the desktop to see this list.

| Keys | Action |
|---|---|
| SUPER (tap) or SUPER+R | Open the app launcher |
| SUPER+T or SUPER+Return | Open a terminal |
| SUPER+E | Open the file manager |
| SUPER+Q | Close the window |
| SUPER+F | Toggle fullscreen |
| SUPER+V | Toggle floating |
| ALT+Tab | Switch windows |
| SUPER+arrow keys | Move between windows |
| SUPER+1 to SUPER+0 | Switch workspace (add SHIFT to move the window there) |
| SUPER+S | Copy a screenshot of an area |
| SUPER+W | Choose a wallpaper |
| SUPER+L | Lock the screen |
| SUPER+P | Power menu |
| SUPER+/ | Show the shortcut list |

## Installing more software
Use `sudo pacman -S <name>` for packages in the Arch repositories. For anything else, `yay` is
installed: `yay <search words>` searches the Arch repositories and the AUR, and `yay` on its own
updates everything. AUR packages are uploaded by users and not checked by Arch, so only install ones
you trust. Do not run `yay` with `sudo`.

## Download mirror
The installer puts the official Arch mirror in Johannesburg first in `/etc/pacman.d/mirrorlist`.
Your existing mirrors stay below it as fallbacks, and the original list is saved as
`/etc/pacman.d/mirrorlist.a4w-backup`. If you are not in South Africa, see the Arch wiki page on
mirrors to pick closer ones: https://wiki.archlinux.org/title/Mirrors

To restore the original list:

```bash
sudo cp /etc/pacman.d/mirrorlist.a4w-backup /etc/pacman.d/mirrorlist
```

## Credits

- **Wallpapers:** photos of Wits by Chante Schatz, Shivan Parusnath, Heather Elke and Christophe
  Hendrickx, from Wikimedia Commons under CC BY-SA 4.0.
- **Colours:** inspired by the colours used on wits.ac.za (Wits blue, Wits bronze, Faculty of
  Science blue).
- **Software:** Arch Linux, Hyprland, Noctalia, kitty, Luciole and fastfetch.
- **Licence:** code under the MIT licence (see [LICENSE](LICENSE)); wallpapers under CC BY-SA 4.0.

Full credits, with links and licences, are in [CREDITS.md](CREDITS.md). On an installed system they
are in the app launcher (SUPER+R) under "About Arch for Wits".
