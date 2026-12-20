# a4w: Arch for Wits

> **Unofficial student project.** Arch for Wits is a personal project by a Wits student. It is
> not made, endorsed or supported by the University of the Witwatersrand. The desktop uses the
> colours of wits.ac.za; the Wits name, logo and brand belong to the University, and no Wits logo
> is included.

![The Arch for Wits desktop](assets/screenshot.png)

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

## After install
1. Reboot (type `reboot`).
2. At the text login on the first screen, log in with your username and password. The desktop
   starts by itself; there is no graphical login screen.

## Choosing a faster mirror
The installer does not change your mirror list. To pick mirrors near you, see the Arch wiki
page on reflector: https://wiki.archlinux.org/title/Mirrors

## Credits

- **Wallpapers:** photos of Wits by Chante Schatz, Shivan Parusnath, Heather Elke and Christophe
  Hendrickx, from Wikimedia Commons under CC BY-SA 4.0.
- **Colours:** inspired by the colours used on wits.ac.za (Wits blue, Wits bronze, Faculty of
  Science blue).
- **Software:** Arch Linux, Hyprland, Noctalia, kitty, Luciole and fastfetch.
- **Licence:** code under the MIT licence (see [LICENSE](LICENSE)); wallpapers under CC BY-SA 4.0.

Full credits, with links and licences, are in [CREDITS.md](CREDITS.md). On an installed system they
are in the app launcher (⊞+R) under "About Arch for Wits".
