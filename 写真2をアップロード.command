#!/bin/zsh
cd "$(dirname "$0")"
./update.sh album2
echo " このウインドウは閉じてかまいません。"
read -k1 -s
