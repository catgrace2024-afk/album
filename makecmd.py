#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""albums.json を見て、アルバムごとの「〜をアップロード.command」を作り直す。"""
import io, json, os, stat

HERE = os.path.dirname(os.path.abspath(__file__))
albums = json.load(io.open(os.path.join(HERE, "albums.json"), encoding="utf-8"))

# 前に作ったものを片付ける
for n in os.listdir(HERE):
    if n.endswith("をアップロード.command"):
        os.remove(os.path.join(HERE, n))

for a in albums:
    name = "%sをアップロード.command" % a["title"]
    path = os.path.join(HERE, name)
    io.open(path, "w", encoding="utf-8").write(
        '#!/bin/zsh\n'
        'cd "$(dirname "$0")"\n'
        './update.sh %s\n'
        'echo " このウインドウは閉じてかまいません。"\n'
        'read -k1 -s\n' % a["name"])
    os.chmod(path, os.stat(path).st_mode | stat.S_IXUSR | stat.S_IXGRP | stat.S_IXOTH)
    print("作成:", name, "→", a["title"], "(%s)" % a["name"])
