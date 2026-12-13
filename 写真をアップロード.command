#!/bin/zsh
cd "$(dirname "$0")"
./update.sh album
echo " このウインドウは閉じてかまいません。"
read -k1 -s
