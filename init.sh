#!/bin/bash

echo "Starting install..."
pacman -S archlinux-keyring
lsblk
echo "Swap (Linux swap) - 32G, EFI (EFI System) - 800 MB, Root - 150G"

echo "Use cfdisk /dev/{drive_name}: "

echo "Before start step1.sh"