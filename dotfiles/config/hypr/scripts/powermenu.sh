#!/usr/bin/env bash
menu() { rofi -sync -dmenu -i -theme-str 'window {width: 320px;} inputbar {children: [prompt];}' "$@"; }
choice=$1
[[ $choice ]] || choice=$(printf '%s\n' Lock Suspend Logout Reboot Shutdown | menu -l 5 -p "$(uptime -p)") || exit 0
confirm() { [[ $(printf 'No\nYes\n' | menu -l 2 -p "$choice?") == Yes ]]; }
case $choice in
  Lock)     loginctl lock-session ;;
  Suspend)  systemctl suspend ;;
  Logout)   confirm && hyprctl dispatch 'hl.dsp.exit()' ;;
  Reboot)   confirm && systemctl reboot ;;
  Shutdown) confirm && systemctl poweroff ;;
esac
