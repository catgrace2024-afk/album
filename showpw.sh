#!/bin/zsh
# 保存してあるパスワードを取り出す。既定はクリップボードへのコピー（画面に出さない）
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
  echo ""; echo " 「$TITLE」のパスワードは保存されていません。"; echo ""; exit 1
fi

echo ""
echo "============================================"
echo " 「$TITLE」のパスワード"
echo "============================================"
echo ""
echo "   1) クリップボードにコピーする（おすすめ・画面に出ません）"
echo "   2) 画面に表示する"
echo ""
echo -n " 番号： "
read M
echo ""

if [ "$M" = "2" ]; then
  clear
  echo ""
  echo " ※ スクリーンショットを撮らないでください。"
  echo ""
  echo "    $(cat "$REPO/.password")"
  echo ""
  echo " 打ち込むときは、日本語入力を切って（かな → 英数）ください。"
  echo " 日本語入力のままだと、見た目が似た全角文字になって通りません。"
  echo ""
  echo " 控えたら何かキーを押してください（画面を消します）"
  read -k1 -s
  clear
  echo ""; echo " 画面を消しました。"; echo ""
  exit 0
fi

printf %s "$(cat "$REPO/.password")" | pbcopy
echo " コピーしました。画面には出していません。"
echo ""
echo " このあと："
echo "   1. ブラウザで https://catgrace2024-afk.github.io/$ALBUM/ を開く"
echo "   2. パスワード欄をクリック"
echo "   3. command + V で貼り付けて「ひらく」"
echo ""
echo "--------------------------------------------"
echo " 終わったら何かキーを押してください（クリップボードを空にします）"
read -k1 -s
printf '' | pbcopy
echo ""
echo " クリップボードを空にしました。"
echo ""
