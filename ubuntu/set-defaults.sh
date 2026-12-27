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

# Make the 3-finger swipes follow the fingers, like macOS (swipe up opens the overview), without changing the scroll direction above
# GNOME has no setting for this, so it uses a small extension. It only loads after logging out and back in.
# To check or disable the extension, run:
#   gnome-extensions info macos-3-finger-swipes@goncalorodrigues.com
#   gnome-extensions disable macos-3-finger-swipes@goncalorodrigues.com
# To remove it completely, disable it as above, then delete the installed copy:
#   rm -r ~/.local/share/gnome-shell/extensions/macos-3-finger-swipes@goncalorodrigues.com
# Also delete this block and the extension's folder in gnome-extensions, otherwise this script installs it again.
GESTURES_EXTENSION="macos-3-finger-swipes@goncalorodrigues.com"
mkdir -p "$HOME/.local/share/gnome-shell/extensions"
cp -R "$(dirname "$0")/gnome-extensions/$GESTURES_EXTENSION" "$HOME/.local/share/gnome-shell/extensions/"
# gnome-extensions enable fails until GNOME Shell has loaded the extension, so add it to the enabled list directly
ENABLED_EXTENSIONS="$(gsettings get org.gnome.shell enabled-extensions)"
if [[ "$ENABLED_EXTENSIONS" != *"'$GESTURES_EXTENSION'"* ]]; then
  if [[ "$ENABLED_EXTENSIONS" == "@as []" || "$ENABLED_EXTENSIONS" == "[]" ]]; then
    gsettings set org.gnome.shell enabled-extensions "['$GESTURES_EXTENSION']"
  else
    gsettings set org.gnome.shell enabled-extensions "${ENABLED_EXTENSIONS%]}, '$GESTURES_EXTENSION']"
  fi
fi

# Set HackNerdFont as the default font for the terminal
gsettings set org.gnome.desktop.interface monospace-font-name 'Hack Nerd Font 12'

# Set the default browser to Microsoft Edge
xdg-settings set default-web-browser microsoft-edge.desktop