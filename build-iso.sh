#!/bin/bash
set -e

echo "=========================================="
echo "   Budowanie obrazu: Veloce-Linux.iso"
echo "=========================================="

# 1. Instalacja archiso
sudo pacman -S --needed --noconfirm archiso

# 2. Kopiowanie czystego profilu Archa
rm -rf ./veloce-profile && cp -r /usr/share/archiso/configs/releng/ ./veloce-profile

# 3. Podmiana listy pakietów na pakiety Veloce Linux
cp ./packages.x86_64 ./veloce-profile/packages.x86_64

# 4. Ustawienie nazwy systemu Veloce Linux
mkdir -p ./veloce-profile/airootfs/etc
cp ./os-release ./veloce-profile/airootfs/etc/os-release

# 5. Dodanie komendy veloce-desktop do systemu
mkdir -p ./veloce-profile/airootfs/usr/local/bin
cp ./veloce-desktop ./veloce-profile/airootfs/usr/local/bin/veloce-desktop
chmod +x ./veloce-profile/airootfs/usr/local/bin/veloce-desktop

# 6. Włączenie menedżera logowania SDDM oraz internetu przy starcie systemu
mkdir -p ./veloce-profile/airootfs/etc/systemd/system/multi-user.target.wants
ln -sf /usr/lib/systemd/system/NetworkManager.service ./veloce-profile/airootfs/etc/systemd/system/multi-user.target.wants/NetworkManager.service
ln -sf /usr/lib/systemd/system/sddm.service ./veloce-profile/airootfs/etc/systemd/system/display-manager.service

# 7. Zmiana nazwy pliku wynikowego na veloce-linux
sed -i 's/iso_name="archlinux"/iso_name="veloce-linux"/' ./veloce-profile/profiledef.sh
sed -i 's/iso_label="ARCH_/iso_label="VELOCE_/' ./veloce-profile/profiledef.sh

# 8. Generowanie gotowego obrazu ISO
mkdir -p ./out
sudo mkarchiso -v -w /tmp/veloce-tmp -o ./out ./veloce-profile

echo "=========================================="
echo " GOTOWE! Twój obraz Veloce Linux znajduje się w:"
echo " $(pwd)/out/"
echo "=========================================="
