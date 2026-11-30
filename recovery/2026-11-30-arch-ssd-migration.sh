#!/usr/bin/bash
set -Eeuo pipefail

src=/dev/disk/by-id/nvme-SK_hynix_PC801_HFS001TEJ9X101N_AME5N003510405P44
dst=/dev/disk/by-id/usb-JMicron_Tech_DD56419883893-0:0
mnt=/mnt/codex-arch-ssd-20261130
recovery=/home/admin-al/ai/recovery
log=/tmp/arch-ssd-migration-20261130.log
status_file=/tmp/arch-ssd-migration-20261130.status

umask 022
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
[[ $(readlink -f "$src") == /dev/nvme0n1 ]] || { echo 'Source disk identity changed'; exit 1; }
[[ $(readlink -f "$dst") == /dev/sda ]] || { echo 'Target disk identity changed'; exit 1; }
[[ $(blockdev --getsize64 "$src") == 1024209543168 ]] || { echo 'Source size changed'; exit 1; }
[[ $(blockdev --getsize64 "$dst") == 512110190592 ]] || { echo 'Target size changed'; exit 1; }
udevadm info --query=property --name="$dst" | grep -qx 'ID_SERIAL_SHORT=DD56419883893'
[[ $(findmnt -n -o SOURCE /) == /dev/nvme0n1p3 ]] || { echo 'Unexpected root source'; exit 1; }
[[ $(findmnt -n -o SOURCE /home) == /dev/nvme0n1p5 ]] || { echo 'Unexpected home source'; exit 1; }
[[ -z $(lsblk -nr -o MOUNTPOINTS "$dst" | tr -d '[:space:]') ]] || { echo 'Target is mounted'; exit 1; }
[[ ! -e "$mnt" ]] || { echo "Mount path exists: $mnt"; exit 1; }

echo 'Verified source and target:'
lsblk -o NAME,PATH,MODEL,SERIAL,SIZE,TYPE,FSTYPE,MOUNTPOINTS /dev/nvme0n1 /dev/sda
sfdisk --dump "$dst" > "$recovery/2026-11-30-arch-ssd-target-before.sfdisk"
chmod 644 "$recovery/2026-11-30-arch-ssd-target-before.sfdisk"

if ! command -v mkfs.fat >/dev/null; then
    pacman -S --needed --noconfirm dosfstools
fi
command -v mkfs.fat

echo 'Partitioning confirmed target SSD'
sfdisk --wipe always --wipe-partitions always "$dst" <<'PARTITIONS'
label: gpt
unit: sectors

start=2048, size=2048, type=21686148-6449-6E6F-744E-656564454649, name="BIOS boot"
size=1048576, type=C12A7328-F81F-11D2-BA4B-00A0C93EC93B, name="EFI System"
size=251658240, type=0FC63DAF-8483-4772-8E79-3D69D8477DE4, name="Arch root"
size=67108864, type=0657FD6D-A4AB-43C4-84E5-0933C84B4F4F, name="Arch swap"
type=0FC63DAF-8483-4772-8E79-3D69D8477DE4, name="Arch home"
PARTITIONS
udevadm settle
for part in 1 2 3 4 5; do
    [[ -b "${dst}-part${part}" ]] || { echo "Missing partition $part"; exit 1; }
done

mkfs.fat -F 32 -n ARCH_EFI "${dst}-part2"
mkfs.ext4 -F -q -L arch-root "${dst}-part3"
mkswap -L arch-swap "${dst}-part4"
mkfs.ext4 -F -q -L arch-home "${dst}-part5"

mkdir -p "$mnt"
mount "${dst}-part3" "$mnt"
mkdir -p "$mnt/home" "$mnt/efi"
mount "${dst}-part5" "$mnt/home"
mount "${dst}-part2" "$mnt/efi"

sync_files() {
    echo 'Copying root filesystem'
    rsync -aAXHSx --numeric-ids --info=stats1 \
        --exclude='/dev/***' --exclude='/proc/***' --exclude='/sys/***' \
        --exclude='/run/***' --exclude='/tmp/***' --exclude='/mnt/***' \
        --exclude='/media/***' --exclude='/home/***' --exclude='/efi/***' \
        --exclude='/lost+found' --exclude='/var/lib/systemd/random-seed' \
        / "$mnt/"
    echo 'Copying home filesystem'
    rsync -aAXHSx --numeric-ids --info=stats1 \
        --exclude='/lost+found' /home/ "$mnt/home/"
}

sync_files
echo 'Second pass for files changed during first copy'
sync_files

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
