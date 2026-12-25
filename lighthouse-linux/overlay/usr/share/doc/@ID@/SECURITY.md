# Security in @NAME@

## What is set up for you

- Security updates install every day by themselves. The computer never restarts
  on its own, so restart it now and then to finish kernel updates.
- The screen locks when the computer sleeps, and soon after it blanks (about five
  minutes without use). To lock it yourself, press Ctrl+Alt+L.
- AppArmor limits what programs with a profile can do. Not every program has one.
- The firewall blocks incoming connections, and remote login isn't installed.
- The kernel hides details that help attackers, and rarely used network protocols
  are blocked.
- New passwords need at least 10 characters. Home folders are private.
- Crashed programs don't leave memory dumps on disk.
- Automatic scans look for rootkits, backdoors and switched-off protections, and
  show an alert on the desktop. See BACKDOORS.md.
- A weekly check-up scores the setup, and a log records changes to the system. See
  AUDITING.md.
- Processor security fixes are included. For other hardware, run
  `fwupdmgr update`.
- KeePassXC keeps your passwords in one encrypted file. Back that file up.

## What only you can do

- Choose "Encrypt system" when you install. Without it, anyone holding the disk
  can read it. If you forget the passphrase, your files are gone.
- Leave Secure Boot on in the computer's firmware settings.
- Keep backups.
- Install software from Debian's own sources where you can.

## Limits

No system is unbreakable. These settings block common attacks and reduce the
damage from others. They don't protect you from a program you choose to run and
give your password to.

Run `privacy-check` to see the current state.
