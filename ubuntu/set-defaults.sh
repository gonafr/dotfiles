#!/bin/bash

# Asks for password every 4 hours (14400 seconds) instead of the default 15 minutes (900 seconds)
gsettings set org.gnome.desktop.screensaver lock-delay 14400

# Set the dock position to the bottom of the screen
gsettings set org.gnome.shell.extensions.dash-to-dock dock-position 'BOTTOM'

# Make the dock size smaller (default is 48, range is 16-64)
gsettings set org.gnome.shell.extensions.dash-to-dock dash-max-icon-size 32

# Set the dock to not extend its height to fill the screen
gsettings set org.gnome.shell.extensions.dash-to-dock extend-height false

# Call the ubuntu-gnome-blue-dark.sh script to set dark mode and blue accent
bash "$(dirname "$0")/ubuntu-gnome-blue-dark.sh" set

# Set the terminal color scheme to 'nord' and the interface style to 'dark'
gsettings set "org.gnome.Ptyxis.Profile:/org/gnome/Ptyxis/Profiles/$(gsettings get org.gnome.Ptyxis default-profile-uuid | tr -d "'")/" palette 'nord' && gsettings set org.gnome.Ptyxis interface-style 'dark'

# Change mouse trackpad orientation to natural scrolling false (default is true)
gsettings set org.gnome.desktop.peripherals.touchpad natural-scroll false

# Set HackNerdFont as the default font for the terminal
gsettings set org.gnome.desktop.interface monospace-font-name 'Hack Nerd Font 12'

# Set the default browser to Microsoft Edge
xdg-settings set default-web-browser microsoft-edge.desktop