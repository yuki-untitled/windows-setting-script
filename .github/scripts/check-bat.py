#!/usr/bin/env python3
# 仕様: README.md#-開発時の決まり
# .bat と DOWNLOADS.txt の文字コード・改行、および .bat の日英メッセージ定義を検査する。
# 使い方: python3 .github/scripts/check-bat.py [リポジトリのルート]  (問題があれば終了コード 1)
import pathlib
import re
import sys

root = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".")
errors = []


def err(path, msg):
    errors.append(f"{path.relative_to(root)}: {msg}")


def check_encoding(path):
    data = path.read_bytes()
    if data.startswith(b"\xef\xbb\xbf"):
        err(path, "BOM 付きになっている (BOM なしにする)")
    try:
        data.decode("utf-8")
    except UnicodeDecodeError as e:
        err(path, f"UTF-8 として読めない ({e})")
        return None
    if re.search(rb"(?<!\r)\n", data):
        err(path, "LF のみの改行がある (CRLF にする)")
    if re.search(rb"\r(?!\n)", data):
        err(path, "CR のみの改行がある (CRLF にする)")
    return data.decode("utf-8", errors="replace")


SET_RE = re.compile(r'^set "(M_\w+)=(.*)"$')
USE_RE = re.compile(r"[!%](M_\w+)[!%]|call :say (M_\w+)|\$env:(M_\w+)")


def check_messages(path, text):
    lines = text.replace("\r\n", "\n").split("\n")
    tables = {}
    current = None
    used = set()
    for no, line in enumerate(lines, 1):
        s = line.strip()
        if s in (":lang_ja", ":lang_en"):
            current = s[len(":lang_"):]
            tables[current] = {}
            continue
        if current is not None:
            if s.startswith("exit /b"):
                current = None
                continue
            m = SET_RE.match(s)
            if m:
                name, value = m.groups()
                if name in tables[current]:
                    err(path, f"{no}行: {name} が :lang_{current} で重複している")
                tables[current][name] = value
                bad = sorted(set(value) & set('!^"'))
                if bad:
                    err(path, f"{no}行: {name} に使えない文字 {' '.join(bad)} がある")
            elif s and not s.startswith("::"):
                err(path, f"{no}行: :lang_{current} の中にメッセージ定義以外の行がある")
            continue
        for m in USE_RE.finditer(line):
            name = m.group(1) or m.group(2) or m.group(3)
            if not name.endswith("_"):
                used.add(name)

    if set(tables) != {"ja", "en"}:
        err(path, ":lang_ja と :lang_en の両方が必要")
        return
    ja, en = set(tables["ja"]), set(tables["en"])
    for name in sorted(ja - en):
        err(path, f"{name} が :lang_en に無い")
    for name in sorted(en - ja):
        err(path, f"{name} が :lang_ja に無い")
    # M_NAME_* のように動的に参照する変数は、接頭辞で使用済みとみなす
    # 埋め込み PowerShell の 'M_NAME_' + ... も同じ扱いにする
    dynamic = {m.group(1) or m.group(2) for m in re.finditer(r"[!%](M_\w+_)%|'(M_\w+_)'", text)}
    for name in sorted(used - ja):
        err(path, f"{name} を使っているが定義されていない")
    for name in sorted(ja - used):
        if not any(name.startswith(p) for p in dynamic):
            err(path, f"{name} を定義しているが使っていない")


bats = sorted(p for p in root.rglob("*.bat") if ".git" not in p.parts)
if not bats:
    errors.append("検査対象の .bat が見つからない")
for path in bats:
    text = check_encoding(path)
    if text is not None:
        check_messages(path, text)
for path in sorted(root.rglob("DOWNLOADS.txt")):
    check_encoding(path)

for e in errors:
    print(f"[NG] {e}")
print(f"{len(bats)} files checked, {len(errors)} problem(s)")
sys.exit(1 if errors else 0)
