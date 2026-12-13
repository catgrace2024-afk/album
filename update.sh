#!/bin/zsh
# アルバムを作り直してアップロードする
#   ./update.sh            … 全部
#   ./update.sh album2     … そのアルバムだけ
cd "$(dirname "$0")"
ALL=$(python3 -c "
import json
print(' '.join(a['name'] for a in json.load(open('albums.json'))))
")
ONE=0
if [ -n "$1" ]; then
  if [[ " $ALL " != *" $1 "* ]]; then
    echo ""
    echo " そんなアルバムはありません: $1"
    echo " 使えるのは: $ALL"
    echo ""
    exit 1
  fi
  NAMES="$1"
  ONE=1
else
  NAMES="$ALL"
fi
FAIL=0
for A in ${=NAMES}; do
  INFO=$(python3 -c "
import json
for a in json.load(open('albums.json')):
    if a['name']=='$A':
        print(a['repo']); print(a['title']); print(a['src']); break
")
  REPO=$(echo "$INFO" | sed -n 1p)
  TITLE=$(echo "$INFO" | sed -n 2p)
  SRC=$(echo "$INFO" | sed -n 3p)
  SRC="${SRC/#\~/$HOME}"
  echo ""
  echo "--------------------------------------------"
  if [ ! -f "$REPO/.password" ]; then
    echo " 「$TITLE」… パスワードがまだなので飛ばします"
    continue
  fi
  if [ ! -d "$SRC" ] || [ -z "$(ls -A "$SRC" 2>/dev/null | grep -iE '\.(jpg|jpeg|png|heic|heif|webp|tif|tiff|gif|bmp)$')" ]; then
    echo " 「$TITLE」… 写真が1枚もないので飛ばします"
    echo "   （$SRC に入れてください）"
    continue
  fi
  python3 build.py "$A" || { echo " 「$TITLE」のビルドで止まりました"; FAIL=1; continue; }
  if ( cd "$REPO" && git add -A docs && git diff --cached --quiet -- docs ); then
    echo " 「$TITLE」… 前回から変わっていないので、そのままです"
    continue
  fi
  echo " アップロードしています…"
  ( cd "$REPO" && git add -A docs && \
    git -c user.name="CHIE S" -c user.email="chies@CHIEnoMacBook-Air.local" \
        commit -q -m "写真を更新 $(date '+%Y/%m/%d %H:%M')" 2>/dev/null; \
    git push -q origin main 2>/dev/null ) \
    && echo " 完了： https://catgrace2024-afk.github.io/$A/" \
    || { echo " 「$TITLE」のアップロードに失敗しました"; FAIL=1; }
done
echo ""
echo "--------------------------------------------"
if [ $FAIL -eq 0 ]; then
  if [ $ONE -eq 1 ]; then
    echo " 終わりました。1〜2分あとに開いてみてください。"
  else
    echo " ぜんぶ終わりました。1〜2分あとに開いてみてください。"
  fi
else
  echo " うまくいかなかったものがあります。Claude に伝えてください。"
fi
echo ""
