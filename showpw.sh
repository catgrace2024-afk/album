#!/bin/zsh
# 保存してあるパスワードを画面に出す（ここでしか見ない。人に送らないこと）
cd "$(dirname "$0")"

ALBUM="$1"
if [ -z "$ALBUM" ]; then
  echo ""
  echo " どちらのアルバムのパスワードを見ますか？"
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

INFO=$(python3 -c "
import json,sys
for a in json.load(open('albums.json')):
    if a['name']=='$ALBUM':
        print(a['repo']); print(a['title']); break
else:
    sys.exit(1)
") || { echo " そんなアルバムはありません: $ALBUM"; exit 1; }
REPO=$(echo "$INFO" | head -1)
TITLE=$(echo "$INFO" | tail -1)

if [ ! -f "$REPO/.password" ]; then
  echo ""
  echo " 「$TITLE」のパスワードは保存されていません。"
  echo " setpw.sh で決め直してください。"
  echo ""
  exit 1
fi

clear
echo ""
echo "============================================"
echo " 「$TITLE」のパスワード"
echo "============================================"
echo ""
echo " ※ スクリーンショットを撮らないでください。"
echo " ※ 人に送らないでください。"
echo ""
echo "    $(cat "$REPO/.password")"
echo ""
echo "--------------------------------------------"
echo " 控えたら、何かキーを押してください（画面を消します）"
read -k1 -s
clear
echo ""
echo " 画面を消しました。"
echo ""
