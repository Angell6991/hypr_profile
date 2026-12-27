#!/bin/bash

# hyprctl dispatch submap reset

sleep   1

killall quickshell  
killall dunst 

sleep   1

rm      -rf     ~/.config/hypr/
mkdir   -p      ~/.config/hypr/
cp      -r      hypr_01/* ~/.config/hypr

quickshell -p  ~/.config/hypr/quickshell/info.qml & 
quickshell -p  ~/.config/hypr/quickshell/workspaces.qml &

cp  starship_01.toml    ~/.config/starship.toml
cp  fuzzel_01.ini       ~/.config/fuzzel/fuzzel.ini
cp  dunstrc_01          ~/.config/dunst/dunstrc
cp  kitty_01.conf       ~/.config/kitty/kitty.conf
cp  btop_01.conf       ~/.config/btop/btop.conf
dunst &


hyprctl reload
hyprctl setcursor oreo_white_cursors 30 
# hyprpm  reload 

bash    -c  ~/.config/hypr/random_imagen.sh


