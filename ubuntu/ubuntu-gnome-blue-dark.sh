#!/bin/bash
#
# Sets dark mode and the blue accent on Ubuntu Desktop (GNOME),
# or goes back to the Ubuntu defaults (light mode, orange accent).
#
# Where: Ubuntu 22.04 or later, in a terminal on the desktop itself, not over SSH.
#        Without GNOME (e.g. Ubuntu Server) it changes nothing.
#
# How:   bash ubuntu-gnome-blue-dark.sh set      dark mode + blue
#        bash ubuntu-gnome-blue-dark.sh unset    back to the Ubuntu defaults
#
# Don't use sudo: the settings are per user, so it would change root's instead.

source "$(dirname "$0")/../utils.sh"

if [[ "$1" != "set" && "$1" != "unset" ]]; then
    print_error "Usage: bash $0 set|unset"
    exit 1
fi

if ! command -v gnome-shell >/dev/null; then
    print_info "GNOME not installed. Skipping."
    exit 0
fi

S=org.gnome.desktop.interface

# accent-color only exists on Ubuntu 24.10+, so its error is ignored elsewhere.
if [[ "$1" == "set" ]]; then
    print_step "Setting dark mode and blue accent..."
    gsettings set $S color-scheme 'prefer-dark'
    gsettings set $S gtk-theme 'Yaru-blue-dark'
    gsettings set $S icon-theme 'Yaru-blue'
    gsettings set $S accent-color 'blue' 2>/dev/null || true
    print_ok "Dark mode and blue set."
else
    print_step "Restoring the Ubuntu defaults..."
    gsettings reset $S color-scheme
    gsettings reset $S gtk-theme
    gsettings reset $S icon-theme
    gsettings reset $S accent-color 2>/dev/null || true
    print_ok "Back to the Ubuntu defaults."
fi