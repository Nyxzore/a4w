# a4w: Arch for Wits

> **Unofficial student project.** Arch for Wits is a personal project by a Wits student. It is
> not made, endorsed or supported by the University of the Witwatersrand. The desktop uses the
> colours of wits.ac.za; the Wits name, logo and brand belong to the University, and no Wits logo
> is included.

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
system. Stay nearby: you will be asked for your password and some Y/n questions (press Enter).

### If the install fails
If the install stops, the desktop may not be there yet, so there may be no browser or copy and
paste on this machine. Use another device, such as a phone:
1. Take a photo of the red error lines on the screen. Scroll up first if the error is not at the bottom.
2. Open an issue at https://github.com/Nyxzore/a4w/issues and attach the photo.

Do not include passwords in the photos.

## After install
1. Reboot (type `reboot`).
2. At the text login on the first screen, log in with your username and password. The desktop
   starts by itself; there is no graphical login screen.
3. Press ALT+T for a terminal.
4. Wireshark's capture rights and the brightness keys only work after you log out and back in, so
   reboot first.
5. If the keys do nothing, run `hyprctl configerrors` in a terminal and read the error.

## Choosing a faster mirror
The installer does not change your mirror list. To pick mirrors near you, see the Arch wiki
page on reflector: https://wiki.archlinux.org/title/Mirrors

## Repository layout

```
install.sh        runs the steps in lib/ in order
lib/              the install steps (packages, system settings, desktop, PostgreSQL, IDEs)
packages/         pacman packages, one per line ("#" for comments), grouped by course
config/           mirrors ~/.config: every file here is copied to the same path there
assets/           wallpapers (Wits campus photos)
CREDITS.md        credits and licences, also shown on the desktop as "About Arch for Wits"
LICENSE           the licence for the code (MIT)
```

To add a package, put it in the right file under `packages/`. To add a config file, put it
under `config/` at the path it should have inside `~/.config`. If you had changed a config
file that the installer replaces, your old version is kept next to it as `<name>.<date and time>.bak`.

## Colours

The desktop's colours are inspired by the colours used on wits.ac.za. The palette is in
`config/noctalia/palettes/Wits.json`.

| Colour | Hex | Used for |
|---|---|---|
| Wits blue | `#043673` | desktop and terminal background |
| Wits gold | `#917248` | logo, active window border, buttons |
| Wits bronze (light) | `#ad9566` | prompt arrow, fastfetch labels (kept lighter so text is readable) |
| Faculty of Science blue (light) | `#80aee4` | current folder in the prompt, fastfetch host |
| Grey | `#b8b8b8` | git branch in the prompt |
| Error red | `#ff8b76` | the failed-command arrow (`✗ ❯`) |

The blue and gold are the values from a published listing of Wits colours. That listing says
they are close approximations, not the official brand specification.

## Credits

- **Wallpapers:** photos of Wits by Chante Schatz, Shivan Parusnath, Heather Elke and Christophe
  Hendrickx, from Wikimedia Commons under CC BY-SA 4.0.
- **Colours:** inspired by the colours used on wits.ac.za (Wits blue, Wits bronze, Faculty of
  Science blue).
- **Software:** Arch Linux, Hyprland, Noctalia, kitty, Luciole and fastfetch.
- **Licence:** code under the MIT licence (see [LICENSE](LICENSE)); wallpapers under CC BY-SA 4.0.

Full credits, with links and licences, are in [CREDITS.md](CREDITS.md). On an installed system they
are in the app launcher (ALT+R) under "About Arch for Wits".
