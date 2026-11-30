#!/usr/bin/bash
set -Eeuo pipefail

src=/dev/disk/by-id/nvme-SK_hynix_PC801_HFS001TEJ9X101N_AME5N003510405P44
dst=/dev/disk/by-id/usb-JMicron_Tech_DD56419883893-0:0
mnt=/mnt/codex-arch-ssd-20261130
log=/tmp/arch-ssd-migration-20261130-resume.log
status_file=/tmp/arch-ssd-migration-20261130.status

exec > >(tee -a "$log") 2>&1
finish() {
    result=$?
    trap - EXIT
    set +e
    if mountpoint -q "$mnt"; then
        umount -R "$mnt"
        if [[ $? -ne 0 ]]; then
            echo 'WARNING: target remains mounted; check before unplugging'
            result=1
        fi
    fi
    if [[ $result -eq 0 ]]; then
        echo 'SUCCESS: migration prepared; test boot on the other laptop'
        printf 'SUCCESS\n' > "$status_file"
    else
        echo "FAILED: exit $result; see $log"
        printf 'FAILED: %s\n' "$result" > "$status_file"
    fi
    chmod 644 "$status_file"
    exit "$result"
}
trap finish EXIT

[[ $EUID -eq 0 ]] || { echo 'Root privileges required'; exit 1; }
[[ $(readlink -f "$src") == /dev/nvme0n1 ]] || { echo 'Source disk changed'; exit 1; }
[[ $(readlink -f "$dst") == /dev/sda ]] || { echo 'Target disk changed'; exit 1; }
[[ $(blockdev --getsize64 "$src") == 1024209543168 ]] || { echo 'Source size changed'; exit 1; }
[[ $(blockdev --getsize64 "$dst") == 512110190592 ]] || { echo 'Target size changed'; exit 1; }
udevadm info --query=property --name="$dst" | grep -qx 'ID_SERIAL_SHORT=DD56419883893'
[[ -z $(lsblk -nr -o MOUNTPOINTS "$dst" | tr -d '[:space:]') ]] || { echo 'Target is already mounted'; exit 1; }
[[ -b "${dst}-part2" && -b "${dst}-part3" && -b "${dst}-part4" && -b "${dst}-part5" ]]
[[ $(blkid -s LABEL -o value "${dst}-part3") == arch-root ]]
[[ $(blkid -s LABEL -o value "${dst}-part5") == arch-home ]]
[[ $(blkid -s LABEL -o value "${dst}-part2") == ARCH_EFI ]]

mkdir -p "$mnt"
mount "${dst}-part3" "$mnt"
mount "${dst}-part5" "$mnt/home"
mount "${dst}-part2" "$mnt/efi"

echo 'Resyncing root after initial successful copy'
rsync -aAXHSx --numeric-ids --info=stats1 \
    --exclude='/dev/***' --exclude='/proc/***' --exclude='/sys/***' \
    --exclude='/run/***' --exclude='/tmp/***' --exclude='/mnt/***' \
    --exclude='/media/***' --exclude='/home/***' --exclude='/efi/***' \
    --exclude='/lost+found' --exclude='/var/lib/systemd/random-seed' \
    / "$mnt/"
echo 'Resyncing home; transient user cache is excluded'
rsync -aAXHSx --numeric-ids --info=stats1 \
    --exclude='/lost+found' --exclude='/admin-al/.cache/***' \
    /home/ "$mnt/home/"

root_uuid=$(blkid -s UUID -o value "${dst}-part3")
home_uuid=$(blkid -s UUID -o value "${dst}-part5")
efi_uuid=$(blkid -s UUID -o value "${dst}-part2")
swap_uuid=$(blkid -s UUID -o value "${dst}-part4")
[[ -n $root_uuid && -n $home_uuid && -n $efi_uuid && -n $swap_uuid ]]

cat > "$mnt/etc/fstab" <<EOF
# Arch clone on 512 GB SSD; generated 2026-11-30
UUID=$root_uuid / ext4 rw,relatime 0 1
UUID=$home_uuid /home ext4 rw,relatime 0 2
UUID=$efi_uuid /efi vfat rw,relatime,fmask=0022,dmask=0022 0 2
UUID=$swap_uuid none swap defaults 0 0
EOF
printf 'japonamat\n' > "$mnt/etc/hostname"
cat > "$mnt/etc/hosts" <<'HOSTS'
127.0.0.1 localhost
::1 localhost
127.0.1.1 japonamat.localdomain japonamat
HOSTS
sed -i 's/^HOOKS=(base systemd autodetect /HOOKS=(base systemd /' "$mnt/etc/mkinitcpio.conf"
grep -q '^HOOKS=(base systemd microcode ' "$mnt/etc/mkinitcpio.conf"
sed -i 's/^GRUB_DISABLE_OS_PROBER=.*/GRUB_DISABLE_OS_PROBER=true/' "$mnt/etc/default/grub"

mount --rbind /dev "$mnt/dev"
mount --make-rslave "$mnt/dev"
mount -t proc proc "$mnt/proc"
mount --rbind /sys "$mnt/sys"
mount --make-rslave "$mnt/sys"
mount -t tmpfs tmpfs "$mnt/run"

truncate -s 0 "$mnt/etc/machine-id"
chroot "$mnt" /usr/bin/systemd-machine-id-setup
find "$mnt/etc/ssh" -maxdepth 1 -name 'ssh_host_*' -type f -delete
chroot "$mnt" /usr/bin/ssh-keygen -A
chroot "$mnt" /usr/bin/mkinitcpio -P
chroot "$mnt" /usr/bin/grub-install --target=x86_64-efi --efi-directory=/efi --boot-directory=/boot --removable --no-nvram --recheck
chroot "$mnt" /usr/bin/grub-install --target=i386-pc --boot-directory=/boot --recheck "$dst"
chroot "$mnt" /usr/bin/grub-mkconfig -o /boot/grub/grub.cfg

[[ -s "$mnt/efi/EFI/BOOT/BOOTX64.EFI" ]]
[[ -s "$mnt/boot/vmlinuz-linux" ]]
[[ -s "$mnt/boot/initramfs-linux.img" ]]
[[ -s "$mnt/boot/grub/grub.cfg" ]]
grep -q "root=UUID=$root_uuid" "$mnt/boot/grub/grub.cfg"
[[ $(cat "$mnt/etc/hostname") == japonamat ]]
[[ $(cat "$mnt/etc/machine-id") != "$(cat /etc/machine-id)" ]]

echo 'Target disk layout:'
lsblk -f /dev/sda
df -h "$mnt" "$mnt/home" "$mnt/efi"
echo 'Verification passed: EFI, kernel, initramfs, GRUB, UUID, hostname, machine-id'
sync
