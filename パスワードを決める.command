#!/bin/zsh
cd "$(dirname "$0")"
./setpw.sh
echo " このウインドウは閉じてかまいません。"
read -k1 -s
