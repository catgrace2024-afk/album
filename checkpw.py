#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""打ったパスワードが公開中のアルバムと合うかだけを確かめる。中身は表示しない。"""
import hashlib, hmac, json, sys, unicodedata, urllib.request

album = sys.argv[1] if len(sys.argv) > 1 else "album"
pw = sys.stdin.buffer.read().rstrip(b"\r\n")
if not pw:
    sys.exit(" 何も入力されていません。")

# まず打った文字そのものの問題を見る
try:
    t = pw.decode("utf-8")
except UnicodeDecodeError:
    t = None
if t is not None:
    notes = []
    if any(unicodedata.east_asian_width(c) in ("W", "F") for c in t):
        notes.append("全角の文字が混じっています（日本語入力を「英数」にしてください）")
    if any("぀" <= c <= "ヿ" or "一" <= c <= "鿿" for c in t):
        notes.append("日本語が混じっています")
    if t != t.strip():
        notes.append("前か後ろに空白が入っています")
    print(" 打った文字数: %d" % len(t))
    for n in notes:
        print(" ※ " + n)

url = "https://catgrace2024-afk.github.io/%s/meta.json" % album
try:
    live = json.load(urllib.request.urlopen(url, timeout=20))
except Exception as e:
    sys.exit(" 公開中のアルバムを読めませんでした: %s" % e)

dk = hashlib.pbkdf2_hmac("sha256", pw, bytes.fromhex(live["salt"]), live["iters"], dklen=64)
ok = hmac.new(dk[32:], b"photo-vault-verify", hashlib.sha256).hexdigest() == live["verify"]
print()
if ok:
    print(" ✓ 合っています。このパスワードでアルバムを開けます。")
    print("   （開けないなら、ブラウザ側が別のものを入れています）")
else:
    print(" ✗ 違います。このパスワードではアルバムを開けません。")
    print("   「パスワードを見る.command」で保存されているものを確認してください。")
