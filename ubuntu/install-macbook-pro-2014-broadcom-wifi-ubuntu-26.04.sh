# This script installs the Broadcom WiFi driver on a MacBook Pro 2014 running Ubuntu 26.04.
# It works offline: it extracts the driver packages from macbook-pro-2014-broadcom-wifi-ubuntu-26.04.tar.gz, which must be in the home directory, and installs them using dpkg.
# Finally, it unloads any conflicting drivers from memory and loads the Broadcom driver.

cd ~
tar xzf macbook-pro-2014-broadcom-wifi-ubuntu-26.04.tar.gz
cd ~/wifi-debs
sudo dpkg -i *.deb

# Unload conflicting drivers (and any old copy of wl) from memory, then load the Broadcom driver
# The following command removes the conflicting drivers (b43, bcma, ssb, brcmfmac, wl) and then loads the Broadcom driver (wl).
sudo modprobe -r b43 bcma ssb brcmfmac wl
sudo modprobe wl