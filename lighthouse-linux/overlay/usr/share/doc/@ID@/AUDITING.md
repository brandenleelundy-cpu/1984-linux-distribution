# Security auditing

Auditing has two parts. Open "Security Audit" in the menu for both.

## The check-up

Once a week, lynis checks how the computer is set up and gives it a score out of
100. Problems raise an alert on the desktop. Run one yourself with
`sudo security-audit`.

The score helps you compare this computer with itself over time. It isn't a
grade, and 100 isn't the goal: some advice is for servers. The checks that don't
suit a personal computer are switched off in /etc/lynis/custom.prf, each with its
reason.

## The audit log

The system records changes to itself, and which account made them:

- accounts, passwords and administrator rights
- login rules and things that start by themselves
- the firewall, AppArmor, software sources and the security tools
- kernel modules loaded, and the clock changed, by a person

It also records sign-ins, failed passwords and the commands run with sudo.

See them with `sudo security-audit --events week` (or today, or month).
"The system" means a background service made the change, not a signed-in person.

## What it doesn't record

It doesn't record which programs people run, which websites they visit or which of
their own files they open. The log stays on this computer, only administrators
can read it, and it is limited to 40 MB, with the oldest entries deleted first.

On a computer you share, tell the other people that this log exists.

To switch it off: `sudo systemctl disable --now auditd`. An alert will remind you
that it is off, which you can approve.

## Limits

Someone with administrator rights can change or delete the log. Software installed
by Debian's package tools is logged separately, in /var/log/apt/history.log.
