#!/usr/bin/env bash
menu() { rofi -dmenu -i -theme-str 'window {width: 320px;} inputbar {children: [prompt];}' "$@"; }
choice=$1
[[ $choice ]] || choice=$(printf '%s\n' Lock Suspend Logout Reboot Shutdown | menu -p "$(uptime -p)") || exit 0
confirm() { [[ $(printf 'No\nYes\n' | menu -p "$choice?") == Yes ]]; }
case $choice in
  Lock)     loginctl lock-session ;;
  Suspend)  systemctl suspend ;;
  Logout)   confirm && hyprctl dispatch 'hl.dsp.exit()' ;;
  Reboot)   confirm && systemctl reboot ;;
  Shutdown) confirm && systemctl poweroff ;;
esac
