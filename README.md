# Arch Linux + Hyprland на отдельном диске (Windows 11 на другом), GTX 1650 Super

Рассчитано на Hyprland 0.57+ (конфиг на Lua). GTX 1650 Super (Turing) работает с `nvidia-open-dkms`.

## 0. Перед установкой (в Windows)
1. Сделайте резервную копию важных данных.
2. Сохраните ключ восстановления BitLocker (или приостановите шифрование), отключите быстрый запуск.
3. Отключите Secure Boot в BIOS.

## 1. Сеть и разметка
```
ping -c 4 archlinux.org
timedatectl set-ntp true
lsblk -o NAME,SIZE,MODEL,FSTYPE   # найдите диск для Arch по размеру и модели
cfdisk /dev/sdX                   # диск Arch (для NVMe: /dev/nvme0n1)
```
На диске Arch (таблица GPT) создайте: EFI 1 ГиБ (тип EFI System) и корень на всё остальное (Linux filesystem).

> Нумерация «диск 1 / диск 2» может не совпадать с именами в Linux. Диск с Windows узнаётся по разделам `ntfs`: его не трогайте.
> `sdX1` и `sdX2` - разделы диска Arch (у NVMe: `nvme0n1p1`, `nvme0n1p2`).
```
mkfs.fat -F32 /dev/sdX1
mkfs.ext4 /dev/sdX2
mount /dev/sdX2 /mnt
mount --mkdir /dev/sdX1 /mnt/boot
```

## 2. Базовая система
```
pacstrap -K /mnt base base-devel linux linux-headers linux-firmware intel-ucode networkmanager nano sudo git
genfstab -U /mnt >> /mnt/etc/fstab
arch-chroot /mnt
```
Для процессора AMD вместо `intel-ucode` ставьте `amd-ucode`.

## 3. Настройка
```
ln -sf /usr/share/zoneinfo/Europe/Moscow /etc/localtime
hwclock --systohc
nano /etc/locale.gen        # раскомментируйте en_US.UTF-8 и ru_RU.UTF-8
locale-gen
echo "LANG=en_US.UTF-8" > /etc/locale.conf
printf 'KEYMAP=ru\nFONT=cyr-sun16\n' > /etc/vconsole.conf
echo archlinux > /etc/hostname
printf '127.0.0.1 localhost\n::1 localhost\n127.0.1.1 archlinux\n' > /etc/hosts
systemctl enable NetworkManager fstrim.timer
passwd
useradd -m -G wheel -s /bin/bash Lilo
passwd Lilo
EDITOR=nano visudo          # раскомментируйте %wheel ALL=(ALL:ALL) ALL
```
`dhcpcd` не нужен: вместе с NetworkManager они конфликтуют.

## 4. Загрузчик
```
pacman -S grub efibootmgr os-prober
echo "GRUB_DISABLE_OS_PROBER=false" >> /etc/default/grub
grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=Arch --recheck
# Если Arch не виден в boot-меню (F11):
grub-install --target=x86_64-efi --efi-directory=/boot --removable
grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=Arch --recheck
grub-mkconfig -o /boot/grub/grub.cfg
```

## 5. Пакеты и NVIDIA
Скопируйте `packages.txt` в систему (с флешки) и выполните:
```
pacman -Syu
pacman -S --needed - < <(grep -v '^#' packages.txt)
nano /etc/mkinitcpio.conf
#   MODULES=(nvidia nvidia_modeset nvidia_uvm nvidia_drm)
#   из HOOKS уберите kms
mkinitcpio -P
systemctl enable sddm nvidia-suspend nvidia-hibernate nvidia-resume
exit
umount -R /mnt
reboot
```

## 6. После первого входа
```
git clone https://aur.archlinux.org/yay.git && cd yay && makepkg -si && cd .. && rm -rf yay
yay -S bibata-cursor-theme-bin visual-studio-code-bin
rustup default stable
chsh -s /usr/bin/fish        # по желанию
```
В AUR в 2026 году были вредоносные пакеты: перед сборкой просматривайте PKGBUILD.

## 7. Конфиги
1. `cd dotfiles && ./install.sh`
2. Содержимое своей папки `Images` скопируйте в `~/Pictures` (то есть `/home/Lilo/Pictures`):
   `cp -r /путь/к/Images/. ~/Pictures/`. Должны получиться `~/Pictures/Wallpaper/` и `~/Pictures/Avatar/avatar.png`.
3. Обложки для плеера - в `~/Pictures/Covers`, музыку - в `~/Music`.
4. Тема SDDM из того же архива:
```
sudo cp -r sddm-astronaut-theme /usr/share/sddm/themes/
printf '[Theme]\nCurrent=sddm-astronaut-theme\nCursorTheme=Bibata-Modern-Ice\nCursorSize=24\n' | sudo tee /etc/sddm.conf
sudo mkdir -p /etc/sddm.conf.d
printf '[General]\nInputMethod=qtvirtualkeyboard\n' | sudo tee /etc/sddm.conf.d/virtualkbd.conf
```
5. Выйдите и войдите заново (сессия Hyprland).

Дополнительно:
- Firefox: `about:config` -> `toolkit.legacyUserProfileCustomizations.stylesheets = true`,
  затем `extras/firefox-userChrome.css` -> `<профиль>/chrome/userChrome.css`.
- VS Code: содержимое `extras/vscode-settings.json` добавьте в настройки (JSON).

## Живые обои и плеер
- `sevlive` взят из SeverianOS (GPL-3.0) и перенесён со Sway на Hyprland; исходники в `dotfiles/extras/sevlive`, `install.sh` их собирает.
  Персонаж двигается только на пустом рабочем столе; когда открыто окно, программа не рисует. Выключить: `SUPER+W`.
- Плеер: кнопка 󰐎 запускает `~/Music`, 󰋩 меняет обложку (ПКМ - выбрать файл).

## Горячие клавиши (SUPER +)
| Клавиша | Действие |
|---|---|
| Q / F / B | терминал / файлы / Firefox |
| R / E / X / A | приложения / питание / буфер / звук |
| D / N | быстрая панель / уведомления |
| W / Z | живые обои / плеер |
| C / M | закрыть окно / выйти из Hyprland |
| V, T / P / G | плавающее / псевдотайл / группа |
| O / Shift+F | полный экран / развернуть |
| S / Shift+S | скрытый стол / отправить туда |
| 1-6 / Shift+1-6 | рабочие столы |

Print - весь экран, Shift+Print - область.

## Что НЕ ставить и чем заменено
| Не ставить | Вместо этого | Почему |
|---|---|---|
| `rofi-wayland` | `rofi` | в rofi 2.0 Wayland встроен |
| `nvidia`, `nvidia-dkms` | `nvidia-open-dkms` | старых пакетов больше нет |
| `pulseaudio`, `pulseaudio-alsa` | `pipewire-pulse`, `pipewire-alsa` | конфликтуют с PipeWire |
| `mpvpaper` | `sevlive` + `hyprpaper` | видео-обои сильно грузят ПК |
| `swaybg` | `hyprpaper` | родной инструмент Hyprland |
| `polkit-gnome` | `hyprpolkitagent` | у вас запускались два агента сразу |
| `dhcpcd` | NetworkManager | дублируют друг друга |
| `bibata-cursor-theme` | `bibata-cursor-theme-bin` | не нужна долгая сборка |
| `brightnessctl` | - | на мониторе ПК не управляет яркостью |
| `lxappearance`, `kvantum` | `nwg-look` | лишние |
| `sddm-kcm` | - | модуль настроек KDE |
| `helvum` | `pavucontrol` | достаточно одного микшера |
| `vlc` | `mpv` | легче, один плеер |

## Если что-то не работает
- Ошибки конфига: `hyprctl configerrors`
- Панель: запустите `waybar` из терминала и прочитайте вывод
- NVIDIA: `cat /sys/module/nvidia_drm/parameters/modeset` должно вывести `Y`
- Если ПК не просыпается после сна, удалите в `hypridle.conf` последний блок `listener`
