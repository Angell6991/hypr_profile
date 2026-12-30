#!/bin/bash

# Verificamos si hypridle está corriendo

if pgrep -x "hypridle" > /dev/null; then
    notify-send "󱚳  System security:" "automatic screen lock disabled"
    quickshell -p  ~/.config/hypr/quickshell/lock.qml &
    pkill -x hypridle

else
    notify-send "󱎚  System security:" "automatic screen lock activated"
    pkill -f "quickshell -p.*lock.qml"
    hypridle &

    # hyprctl reload &

fi
