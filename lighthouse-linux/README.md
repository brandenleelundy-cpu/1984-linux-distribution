# Build your own Debian-based distribution

This project builds a bootable ISO with Debian 13, the Enlightenment
desktop running on X (Xorg), your own name and look, and a graphical installer.

## Build it

You need Debian 13 (a virtual machine is fine) with about 20 GB free and an
internet connection. Keep the project on a normal Linux disk, not a shared
folder, and in a path without spaces.

    sudo apt update
    sudo apt install live-build
    sudo ./build.sh

The ISO and its checksum land in `out/`. If the build stops, the reason is near
the end of `build/build.log`.

## Try it

    sudo apt install qemu-system-x86 qemu-system-gui qemu-utils ovmf
    ./test.sh           # older BIOS-style boot
    ./test.sh --uefi    # modern UEFI boot

The live session normally logs in by itself. If it asks, the user is `user` and
the password is `live`. Use the installer in there to try a full install onto
the virtual disk.

## Change it

| To change | Edit |
|---|---|
| Name, version, tagline, accent colour | `distro.conf` |
| Installed software | `packages/*.list` |
| Wallpaper | `branding/wallpaper.png` (`wallpaper.svg` is its source) |
| Boot screen | `branding/splash.svg` |
| Enlightenment's default settings | `hooks/0600-enlightenment.hook.chroot` |
| Launcher bar | `overlay/etc/skel/.e/e/applications/bar/default/.order` |
| Programs started at login | `overlay/etc/skel/.e/e/applications/startup/.order` |
| Default settings for new users | `overlay/etc/skel/` |
| Any other file in the system | `overlay/`, which mirrors `/` |
| Anything that needs a command | add a script to `hooks/` ending in `.hook.chroot` |

Then run `sudo ./build.sh` again. Downloads are reused. To start completely
fresh, delete the `build` folder first.

## How Enlightenment is set up

- New users go straight to the desktop. The first-login wizard is skipped.
- Only the X session is offered at the login screen, not the Wayland one.
- Enlightenment ignores the usual autostart folders. To start a program at login,
  add its `.desktop` file name to the startup list above.
- Networking uses NetworkManager, with its icon in the bar, not ConnMan.
- The wallpaper is stretched to fill the screen, so use a 16:9 picture.
- These are defaults for new users. Existing users keep their own settings.

## Privacy

This is a system that doesn't watch you. The settings are in `overlay/etc/firefox`,
`overlay/etc/NetworkManager` and `hooks/0700-privacy.hook.chroot`. What they do, and
what still goes online, is in `overlay/usr/share/doc/@ID@/PRIVACY.md`. Keep that file
true when you add software. On the running system, run `privacy-check`.

## Security

Settings are in `overlay/etc` and `hooks/0750-security.hook.chroot`, and explained
in `overlay/usr/share/doc/@ID@/SECURITY.md`. The live system doesn't lock its
screen. Installed systems do.

The backdoor scan is `overlay/usr/local/sbin/backdoor-scan`, scheduled by
`backdoor-scan.timer` (daily) and `backdoor-watch.timer` (every 10 minutes) in
`overlay/etc/systemd/system`, and explained in
`overlay/usr/share/doc/@ID@/BACKDOORS.md`.

Auditing: what gets logged is in `overlay/etc/audit/rules.d`, and the weekly
check-up is `overlay/usr/local/sbin/security-audit`. Don't add rules that record
what people do with their own files or programs, or change PRIVACY.md if you do.

Don't add your own `/etc/calamares/modules/partition.conf` to change encryption
without testing. The wrong LUKS version gives systems that can't start.

## Before you share it

- Change the name in `distro.conf`, and check that nobody else is using it.
- Test a full install on real hardware, with Secure Boot on and off.
- The installed boot menu still says "Debian". That is deliberate:
  `overlay/etc/default/grub.d/10-distributor.cfg` explains why.
- The installer's pictures and slideshow are still Debian's. They live in
  `/etc/calamares/branding/debian/`, and you can replace them through `overlay/`.
- The name contains "Linux", a trademark. Before you offer this to the public,
  request the free sublicense: https://www.linuxfoundation.org/legal/the-linux-mark
- Read Debian's trademark policy, and don't suggest yours is an official release.
- Many packages have licences that require you to offer their source code to
  people you give the ISO to. Check these before you publish it.
- Updates come from Debian's servers. Your own changes only reach people who
  already installed if you publish them as packages in your own repository.
