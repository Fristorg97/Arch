#!/bin/bash

lsblk
echo "Input swap name: "

read name_swap
mkswap /dev/$name_swap


lsblk
echo "Input root name: "

read name_root
mkfs.btrfs -L root /dev/$name_root

lsblk
echo "Input EFI name: "

read name_efi
mkfs.fat -F32 /dev/$name_efi


mount /dev/$name_root /mnt
mkdir /mnt/boot
mount /dev/$name_efi /mnt/boot
swapon /dev/$name_swap

sudo pacman -S reflector
sudo cp /etc/pacman.d/mirrorlist /etc/pacman.d/mirrorlist.bak
sudo reflector --latest 20 --protocol https --sort rate --save /etc/pacman.d/mirrorlist
sudo pacman -Syy
pacstrap -i /mnt base base-devel linux linux-headers linux-firmware amd-ucode sudo git nano vim htop cmake make bluez bluez-utils networkmanager cargo gcc mpv hyprland kitty waybar wofi

genfstab -U /mnt >> /mnt/etc/fstab

arch-chroot /mnt

passwd 


echo "Input user name: "

read user_name
useradd -m -g users -G wheel,storage,video,audio -s /bin/bash $user_name
passwd $USER_NAME

sed -i.bak '/^# *%wheel.*ALL=(ALL:ALL).*ALL$/s/^# *//' /etc/sudoers