#!/usr/bin/bash
set -Eeuo pipefail

dst=/dev/disk/by-id/usb-JMicron_Tech_DD56419883893-0:0
mnt=/mnt/codex-arch-ssd-20261130
log=/tmp/arch-ssd-migration-20261130-postflight.log
exec > >(tee -a "$log") 2>&1

finish() {
    result=$?
    trap - EXIT
    set +e
    if mountpoint -q "$mnt"; then
        umount -R "$mnt" || result=1
    fi
    if [[ $result -eq 0 ]]; then
        echo 'POSTFLIGHT SUCCESS'
    else
        echo "POSTFLIGHT FAILED: $result"
    fi
    exit "$result"
}
trap finish EXIT

[[ $EUID -eq 0 ]]
[[ $(readlink -f "$dst") == /dev/sda ]]
udevadm info --query=property --name="$dst" | grep -qx 'ID_SERIAL_SHORT=DD56419883893'
[[ -z $(lsblk -nr -o MOUNTPOINTS "$dst" | tr -d '[:space:]') ]]
[[ $(blkid -s LABEL -o value "${dst}-part3") == arch-root ]]

mkdir -p "$mnt"
mount "${dst}-part3" "$mnt"
mount "${dst}-part5" "$mnt/home"
mount "${dst}-part2" "$mnt/efi"
mount --rbind /dev "$mnt/dev"
mount --make-rslave "$mnt/dev"
mount -t proc proc "$mnt/proc"
mount --rbind /sys "$mnt/sys"
mount --make-rslave "$mnt/sys"
mount -t tmpfs tmpfs "$mnt/run"

chmod a-x "$mnt/etc/grub.d/31_efi_bootnext"
chroot "$mnt" /usr/bin/grub-mkconfig -o /boot/grub/grub.cfg
root_uuid=$(blkid -s UUID -o value "${dst}-part3")
grep -q "root=UUID=$root_uuid" "$mnt/boot/grub/grub.cfg"
if grep -q 'EFI BootNext' "$mnt/boot/grub/grub.cfg"; then
    echo 'Stale host EFI BootNext entries remain'
    exit 1
fi
[[ -s "$mnt/efi/EFI/BOOT/BOOTX64.EFI" ]]
echo 'Verified portable GRUB menu without host EFI BootNext entries'
sync
