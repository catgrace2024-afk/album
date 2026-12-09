#!/bin/zsh
# 使い方: ./setpw.sh [アルバム名]   省略すると一覧から選ぶ
cd "$(dirname "$0")"

ALBUM="$1"
if [ -z "$ALBUM" ]; then
  echo ""
  echo " どちらのアルバムのパスワードを決めますか？"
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
import json,sys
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

echo ""
echo "============================================"
echo " 「$TITLE」のパスワードを決めます"
echo "============================================"
echo ""
echo " ※ 入力した文字は画面に出ません。そのまま打って Enter。"
echo " ※ このパスワードは Claude にも伝わりません。"
echo " ※ 12文字以上にしてください（短いと破られます）。"
echo " ※ 単語を3つつなぐのが楽で安全です。例： inaba-guitar-7823"
echo ""
echo -n " パスワード： "
read -s PW1
echo ""
echo -n " もう一度　： "
read -s PW2
echo ""
echo ""
if [ -z "$PW1" ]; then echo " 空っぽです。もう一度やり直してください。"; echo ""; exit 1; fi
if [ "$PW1" != "$PW2" ]; then echo " 2回が一致しませんでした。もう一度やり直してください。"; echo ""; exit 1; fi
if [ ${#PW1} -lt 12 ]; then
  echo " ${#PW1}文字では短すぎます。12文字以上にしてください。"
  echo ""
  echo " このアルバムは、暗号化されたファイルそのものは誰でも持ち帰れる場所に"
  echo " 置かれます。短いパスワードは、時間をかけて総当たりで破られます。"
  echo " 単語を3つつなぐだけで十分です。例： inaba-guitar-7823"
  echo ""
  exit 1
fi
mkdir -p "$REPO"
printf %s "$PW1" > "$REPO/.password"
chmod 600 "$REPO/.password"
echo " 「$TITLE」に保存しました（${#PW1}文字）。"
echo ""
