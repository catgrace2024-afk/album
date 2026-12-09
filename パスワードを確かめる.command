#!/bin/zsh
cd "$(dirname "$0")"
./checkpw.sh
echo " このウインドウは閉じてかまいません。"
read -k1 -s
