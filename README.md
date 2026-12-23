Install Debian 13 first, then layer this on top. 

To build it, use Debian 13 (a virtual machine is fine) with about 20 GB free:

bash
tar xzf mydistro.tar.gz && cd mydistro
nano distro.conf          # set your name and version
sudo apt update && sudo apt install live-build
sudo ./build.sh
