# The backdoor scan

@NAME@ looks for rootkits and backdoors by itself, in the background:

- Every 10 minutes, a quick check of accounts, automatic starts, running
  programs, network connections and whether your protections are on.
- Once a day, a full scan that also checks every program file.

Anything new raises an alert on the desktop. It stays until you close it, and
comes back at each login and every four hours until you have reviewed it. Open
"Security Alerts" in the menu, or run `sudo backdoor-scan`.

It only reports. It never deletes or changes your files, and sends nothing
anywhere.

## What it looks for

- Program files that differ from the ones Debian installed
- New or changed things that start by themselves: services, scheduled jobs, login
  scripts, network and device scripts
- New keys that let someone log in over the network
- Accounts with secret administrator rights, no password, or new powers
- Programs with extra rights that aren't from Debian
- Code loaded into every program, and kernel modules that hide themselves
- Programs running from hiding places such as /tmp, or from memory only
- New programs that accept connections from the network
- The firewall, AppArmor or automatic updates being off or out of date
- Five or more wrong passwords within an hour
- Known rootkits, using chkrootkit and rkhunter

The first scan, about 10 minutes after the first start, records what is normal.
Later scans report what changed.

## If it reports something

Most findings are things you did yourself, such as installing a program that
didn't come from Debian. If you recognise it, run `sudo backdoor-scan --review`
and answer y. If that item changes again later, it is reported again.

If you don't recognise it:

1. Disconnect from the network.
2. Don't type passwords on that computer.
3. Start from the live USB stick and scan from there, as described below.
4. If it still looks wrong, copy your documents off, reinstall, and change your
   passwords from another device. After a real break-in, cleaning up is not
   reliable.

## Scanning from outside

A good rootkit controls the running system, so it can hide from any scanner that
runs inside it. Scanning from the live USB stick avoids that:

1. Start the computer from the live USB stick.
2. Find the system's disk with `lsblk`.
3. Run `sudo mount -o ro /dev/sda2 /mnt`, using your disk's name.
   For an encrypted disk, first run `sudo cryptsetup open /dev/sda2 disk`, then
   `sudo mount -o ro /dev/mapper/disk /mnt`.
4. Run `sudo backdoor-scan --root /mnt`.

Kernel, running-program and network checks don't apply there.

## Limits

- "Nothing suspicious found" doesn't prove the computer is clean.
- rkhunter's list of known rootkits dates from 2018. New ones are more likely to
  be noticed by the change checks than by name.
- Someone with administrator rights can alter the scanner or its records.
- If the computer was already broken into at the first scan, that state may have
  been recorded as normal.
- It doesn't scan documents, downloads or the computer's firmware.
