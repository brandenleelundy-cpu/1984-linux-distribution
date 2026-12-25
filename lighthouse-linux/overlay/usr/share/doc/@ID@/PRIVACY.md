# Privacy in @NAME@

@NAME@ collects nothing about you. There is no account, no usage reporting and
no server that belongs to @NAME@.

The computer does keep a security log for its own administrator: sign-ins, changes
to the system and commands run with sudo. It never leaves the computer, and it
doesn't record the programs, websites or files people use. See AUDITING.md.

## What is set up for you

- Firefox: data reporting and studies off, strict tracking protection, HTTPS
  first, no sponsored content, no search suggestions sent as you type, DuckDuckGo
  as the search engine, and uBlock Origin installed.
- Firewall: on. Incoming connections are blocked unless you allow them.
- Wi-Fi: a different made-up hardware address for each network, and the
  computer's name is not sent.
- The computer doesn't announce itself on the local network.
- Enlightenment's update check and VLC's online lookups are off.

You can change any of these. The Firefox settings are in
/etc/firefox/policies/policies.json.

## What still contacts the internet

- Debian's servers, for software and security updates.
- The Linux firmware service (fwupd.org), for the list of hardware updates.
- A time server, to keep the clock right.
- Firefox: malicious site lists, certificate checks, browser and add-on data, and
  a small check for public Wi-Fi login pages.
- uBlock Origin, to update its blocking lists.
- Enlightenment's screenshot tool, only if you press Share: it uploads the picture
  to the public site enlightenment.org. Use Save to keep it private.
- Whatever you open or install yourself.

These servers see your internet address, as any server does.

## What this can't do

- It doesn't hide you. Your internet provider can see which servers you connect
  to, and websites can see your internet address. Tor Browser helps with that.
- Sites you sign in to know who you are.
- It doesn't protect your files if the computer is stolen. Choose "Encrypt
  system" in the installer for that.

Run `privacy-check` at any time to see the current state.
