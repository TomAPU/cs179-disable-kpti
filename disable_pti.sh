#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    echo "Please run as root: sudo bash $0"
    exit 1
fi

if grep -qw 'nopti' /proc/cmdline; then
    echo "[+] nopti is already present in /proc/cmdline"
    echo "[+] PTI appears to already be disabled for the current boot. Exiting."
    exit 0
fi

GRUB_FILE="/etc/default/grub"
BACKUP_FILE="/etc/default/grub.bak.$(date +%Y%m%d_%H%M%S)"

cp "$GRUB_FILE" "$BACKUP_FILE"
echo "[+] Backup saved to $BACKUP_FILE"

add_param() {
    local key="$1"
    local param="$2"

    if grep -q "^${key}=" "$GRUB_FILE"; then
        if grep -Eq "^${key}=\"[^\"]*(^| )${param}( |$)[^\"]*\"" "$GRUB_FILE"; then
            echo "[+] ${param} already present in ${key}"
        else
            sed -i "s/^${key}=\"\([^\"]*\)\"/${key}=\"\1 ${param}\"/" "$GRUB_FILE"
            echo "[+] Added ${param} to ${key}"
        fi
    else
        echo "${key}=\"${param}\"" >> "$GRUB_FILE"
        echo "[+] Added new ${key} line"
    fi
}

add_param "GRUB_CMDLINE_LINUX" "nopti"

update-grub
echo "[+] GRUB updated"
echo "[+] Current relevant lines:"
grep '^GRUB_CMDLINE_LINUX' "$GRUB_FILE"

echo "[+] Rebooting now..."
reboot