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
read -rp "Нжамите Enter: " unused
sudo pacman -Syy
pacstrap -i /mnt base base-devel linux linux-headers linux-firmware amd-ucode sudo git nano vim htop cmake make bluez bluez-utils networkmanager cargo gcc mpv hyprland kitty waybar wofi

read -rp "Нжамите Enter: " unused


genfstab -U /mnt >> /mnt/etc/fstab

arch-chroot /mnt
read -rp "Нжамите Enter: " unused

passwd 
read -rp "Нжамите Enter: " unused


echo "Input user name: "

read user_name
useradd -m -g users -G wheel,storage,video,audio -s /bin/bash $user_name
passwd $USER_NAME

sed -i.bak '/^# *%wheel.*ALL=(ALL:ALL).*ALL$/s/^# *//' /etc/sudoers

ln -sf /usr/share/zoneinfo/Europe/Samara /etc/localtime

hwclock --systohc


if grep -q '^#en_US.UTF-8 UTF-8' /etc/locale.gen; then
    sudo sed -i 's/^#en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen
    echo "Строка раскомментирована"
else
    echo "Строка уже раскомментирована или отсутствует"
fi

locale-gen
echo "LANG=en_US.UTF-8" >> /etc/locale.conf

pacman -S grub efibootmgr dosfstools mtools
grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=GRUB
grub-mkconfig -o /boot/grub/grub.cfg
systemctl enable bluetooth
systemctl enable NetworkManager
sudo reboot now