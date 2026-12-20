# NixOS installer: pick a disk, it gets wiped and NixOS is installed, then the
# machine reboots. installer/iso.nix packages this as `nixos-installer`.
#
# What gets installed is written to /etc/installer by installer/iso.nix:
#   system         the finished NixOS system (store path)
#   disko-script   script that wipes, partitions, formats and mounts the disk
#
# The disk layouts in system/filesystems/disko-*.nix format /run/installer-target
# and read the LUKS passphrase from /tmp/disk-passphrase, so this script
# points that link at the chosen disk and writes the passphrase there.

SYSTEM=$(cat /etc/installer/system)
DISKO_SCRIPT=$(cat /etc/installer/disko-script)
TARGET_LINK=/run/installer-target
PASSPHRASE_FILE=/tmp/disk-passphrase
LOG=/tmp/installer.log
export DIALOGRC=/etc/installer/dialogrc

# Never leave the passphrase lying around.
trap 'rm -f "$PASSPHRASE_FILE"' EXIT

DISK=""

# Run dialog and print the choice on stdout.
dlg() {
  dialog --backtitle "NixOS installer" --colors "$@" 3>&1 1>&2 2>&3
}

pick_disk() {
  # The disk the installer was booted from is not offered.
  local boot_device boot_disk
  boot_device=$(findmnt -no SOURCE /iso || true)
  boot_disk=$(lsblk -npo PKNAME "$boot_device" 2>/dev/null || true)
  if [ -z "$boot_disk" ]; then
    boot_disk=$boot_device
  fi

  # -e 7,11 hides loop devices and CD drives.
  local items=() name size model
  while read -r name size model; do
    if [ "$name" != "$boot_disk" ]; then
      items+=("$name" "$size  $model")
    fi
  done < <(lsblk -dnp -e 7,11 -o NAME,SIZE,MODEL)

  if [ "${#items[@]}" -eq 0 ]; then
    dlg --title " No disks " --ok-label "Rescan" --msgbox "No disk to install to was found." 7 50
    return 1
  fi

  DISK=$(dlg --title " Select disk " --ok-label "Install" --no-cancel --menu \
    "The selected disk will be \Z1erased\Zn and NixOS installed on it." 16 80 8 "${items[@]}")
}

# Only for encrypted layouts (the disko script formats a LUKS volume).
ask_passphrase() {
  if ! grep -q luksFormat "$DISKO_SCRIPT"; then
    return 0
  fi

  local first second
  while true; do
    first=$(dlg --title " Disk encryption " --insecure --cancel-label "Back" --passwordbox \
      "LUKS2 passphrase:" 8 70) || return 1
    # Asked twice: a typo here makes the installed system impossible to unlock.
    second=$(dlg --title " Disk encryption " --insecure --cancel-label "Back" --passwordbox \
      "Repeat the passphrase:" 8 70) || return 1

    if [ -n "$first" ] && [ "$first" = "$second" ]; then
      break
    fi
    dlg --title " Disk encryption " --msgbox "Empty or not matching, try again." 6 50
  done

  (umask 077 && printf '%s' "$first" > "$PASSPHRASE_FILE")
}

install() {
  # Everything goes to the log. The progress box leaves out the "+ command"
  # trace lines that disko prints.
  (
    set -e
    echo "==> Partitioning and formatting $DISK"
    ln -sfn "$DISK" "$TARGET_LINK"
    "$DISKO_SCRIPT" --yes-wipe-all-disks

    echo
    echo "==> Installing NixOS"
    nixos-install --root /mnt --system "$SYSTEM" --no-root-passwd --no-channel-copy \
      --option substituters ""

    echo
    echo "==> Unmounting"
    umount -R /mnt
  ) 2>&1 | tee "$LOG" | grep --line-buffered -v '^+' |
    dlg --title " Installing NixOS to $DISK " --progressbox 30 110
  local status=${PIPESTATUS[0]}

  rm -f "$PASSPHRASE_FILE"
  return "$status"
}

# Pick a disk and install. On success reboot, on failure show the log and
# start over.
while true; do
  if pick_disk && ask_passphrase; then
    if install; then
      systemctl reboot
      exit 0
    fi
    dlg --title " Installation failed " --exit-label "Try again" --textbox "$LOG" 30 110
  fi
done
