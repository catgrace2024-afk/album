#!/bin/zsh
cd "$(dirname "$0")"
./update.sh
echo " このウインドウは閉じてかまいません。"
read -k1 -s
