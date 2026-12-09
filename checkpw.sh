#!/bin/zsh
# 打ったパスワードが合っているかだけを確かめる（画面には出ない）
cd "$(dirname "$0")"
ALBUM="$1"
if [ -z "$ALBUM" ]; then
  echo ""
  echo " どちらのアルバムですか？"
  echo ""
  python3 -c "
import json
for i,a in enumerate(json.load(open('albums.json')),1):
    print('   %d) %s   (%s)' % (i, a['title'], a['name']))
"
  echo ""
  echo -n " 番号： "
  read N
  ALBUM=$(python3 -c "
import json
a=json.load(open('albums.json'))
n='$N'
print(a[int(n)-1]['name'] if n.isdigit() and 1<=int(n)<=len(a) else '')
")
  if [ -z "$ALBUM" ]; then echo " 番号が違います。"; echo ""; exit 1; fi
fi
echo ""
echo "============================================"
echo " 打ったパスワードが合っているか確かめます"
echo "============================================"
echo ""
echo " ※ 入力した文字は画面に出ません。"
echo " ※ ブラウザに打つときと同じように打ってください。"
echo ""
echo -n " パスワード： "
read -s PW
echo ""
echo ""
printf %s "$PW" | python3 checkpw.py "$ALBUM"
echo ""
