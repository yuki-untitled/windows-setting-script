#!/usr/bin/env bash
# 仕様: 06_edge-remover/README.md#upstream-への追従
# upstream (Remove-MS-Edge) の更新を検知し、取り込み判断用の Issue を立てる / 更新する。
#
# 環境変数:
#   GH_TOKEN      GitHub API / gh 用トークン (Actions では github.token)。ローカルでは省略可
#   DRY_RUN=1     Issue を操作せず、タイトルと本文を表示するだけにする
#   PIN_OVERRIDE  固定コミットの代わりに使うコミット (動作確認用)
set -euo pipefail

UPSTREAM="ShadowWhisperer/Remove-MS-Edge"
LABEL="upstream-update"
DIR="06_edge-remover"
PIN_FILES=("$DIR/Edge Remover.bat" "$DIR/Download Offline Files.bat" "$DIR/DOWNLOADS.txt")
HASH_FILES=("$DIR/Edge Remover.bat" "$DIR/README.md" "$DIR/DOWNLOADS.txt")
WATCH_RE='^(Batch|_Source)/'

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

api() {
  local auth=()
  if [ -n "${GH_TOKEN:-}" ]; then auth=(-H "Authorization: Bearer $GH_TOKEN"); fi
  curl -fsSL "${auth[@]}" -H "Accept: application/vnd.github+json" "https://api.github.com/repos/$UPSTREAM/$1"
}
# JSON ファイルを d として読み、Python 式を実行する (引数: ファイル, コード)。ランナーと手元の両方にある python3 を使う
json() { python3 -I -c "import json,sys; d=json.load(open(sys.argv[1], encoding='utf-8')); $2" "$1"; }

# --- 1. 4か所に書いた固定コミットと SHA256 がそろっているか ---
pins=$(grep -ahoE "Remove-MS-Edge/(tree/)?[0-9a-f]{40}" "${PIN_FILES[@]}" | grep -oE '[0-9a-f]{40}' | sort -u)
if [ "$(printf '%s\n' "$pins" | wc -l)" -ne 1 ]; then
  echo "::error::固定コミットがファイル間で一致していません: $(echo $pins)"; exit 1
fi
for f in "$DIR/README.md" "$DIR/README.en.md"; do
  if ! grep -q "${pins:0:8}" "$f"; then
    echo "::error::$f に固定コミット ${pins:0:8} が書かれていません"; exit 1
  fi
done

declare -A cur_hash
names=()
while IFS=: read -r name hash; do
  names+=("$name"); cur_hash[$name]=$hash
  for f in "${HASH_FILES[@]}"; do
    if ! grep -q "$hash" "$f"; then echo "::error::$f に $name の SHA256 がありません"; exit 1; fi
  done
done < <(grep -aoE '[A-Za-z0-9.]+\.(exe|dll):[0-9a-f]{64}' "$DIR/Download Offline Files.bat")
[ "${#names[@]}" -gt 0 ] || { echo "::error::Download Offline Files.bat からファイル定義を読めません"; exit 1; }

pin=${PIN_OVERRIDE:-$pins}
echo "固定コミット: $pin"

# --- 2. upstream main と比較 ---
api "commits/main" > "$tmp/head.json"
head=$(json "$tmp/head.json" 'print(d["sha"])')
echo "upstream main: $head"
if [ "$pin" = "$head" ]; then echo "最新です。"; exit 0; fi

body="$tmp/body.md"
if ! api "compare/$pin...$head" > "$tmp/compare.json" 2>/dev/null; then
  title="upstream Remove-MS-Edge: 固定コミット ${pin:0:8} が見つかりません"
  cat > "$body" <<EOF
固定コミット \`$pin\` と upstream の \`main\`（\`${head:0:8}\`）を比較できませんでした。
upstream のリポジトリが削除されたか、履歴が書き換えられた可能性があります。固定 URL からのダウンロードも失敗するおそれがあります。

- upstream: https://github.com/$UPSTREAM
- 手元に \`Download Offline Files.bat\` で取得したファイルがあれば、オフライン実行で引き続き使えます。
EOF
else
  changed=$(json "$tmp/compare.json" 'print("\n".join(f["filename"] for f in d.get("files", [])))' | grep -E "$WATCH_RE" || true)
  if [ -z "$changed" ]; then echo "Batch/ と _Source/ に変更はありません。"; exit 0; fi

  title="upstream Remove-MS-Edge に更新があります（${head:0:8}）"
  commits=$(json "$tmp/compare.json" 'print("\n".join("- [`%s`](%s) %s" % (c["sha"][:8], c["html_url"], c["commit"]["message"].splitlines()[0]) for c in d["commits"]))')

  rows=""
  for name in "${names[@]}"; do
    if curl -fsSL -o "$tmp/$name" "https://raw.githubusercontent.com/$UPSTREAM/$head/_Source/$name" 2>/dev/null; then
      new=$(sha256sum "$tmp/$name" | cut -d' ' -f1)
      if [ "$new" = "${cur_hash[$name]}" ]; then state="変更なし"; else state="**変更あり**"; fi
      rows+="| \`$name\` | \`$new\` | $state |"$'\n'
    else
      rows+="| \`$name\` | - | **見つからない（名前の変更・削除の可能性）** |"$'\n'
    fi
  done

  cat > "$body" <<EOF
固定コミット \`${pin:0:8}\` 以降に、upstream で \`Batch/\` または \`_Source/\` が更新されました。
自動では取り込んでいません。内容を確認して、取り込むかどうかを判断してください。

差分: https://github.com/$UPSTREAM/compare/$pin...$head

### 変更されたファイル
$(printf '%s\n' "$changed" | sed 's/^/- `/; s/$/`/')

### コミット
$commits

### upstream 最新版（\`${head:0:8}\`）のバイナリ
| ファイル | SHA256 | 今の固定値と比べて |
|:---|:---|:---|
$rows
### 取り込む場合の作業
- [ ] 差分を確認し、必要な変更を \`06_edge-remover/Edge Remover.bat\` に移植する
- [ ] 固定コミットを \`$head\` に、SHA256 を上の表の値に更新する（\`Edge Remover.bat\`・\`Download Offline Files.bat\`・\`DOWNLOADS.txt\`・\`README.md\`。固定コミットは \`README.en.md\` も）
- [ ] VM などで各モードの動作を確認する

取り込まない場合は、理由を書いてこの Issue を閉じてください（同じコミットでは再度 Issue を立てません）。

<sub>このIssueは .github/workflows/upstream-check.yml が自動で作成・更新しています。</sub>
EOF
fi

if [ "${DRY_RUN:-}" = "1" ]; then
  echo "===== [DRY_RUN] $title ====="; cat "$body"; exit 0
fi

# --- 3. Issue を作成 / 更新 (仕様: 重複防止) ---
gh label create "$LABEL" --color ededed --description "upstream Remove-MS-Edge の更新検知" 2>/dev/null || true
gh issue list --label "$LABEL" --state open --json number,title --limit 1 > "$tmp/open.json"
open_no=$(json "$tmp/open.json" 'print(d[0]["number"] if d else "")')
if [ -n "$open_no" ]; then
  open_title=$(json "$tmp/open.json" 'print(d[0]["title"])')
  if [ "$open_title" = "$title" ]; then echo "#$open_no で通知済みです。"; exit 0; fi
  gh issue edit "$open_no" --title "$title" --body-file "$body"
  gh issue comment "$open_no" --body "upstream の \`main\` が \`${head:0:8}\` に進んだため、本文を最新の内容に書き換えました。"
  echo "#$open_no を更新しました。"
  exit 0
fi

# 同じタイトルの Issue が閉じられていれば判断済み (仕様: upstream の更新検知の受入基準 6)。
# タイトルは更新なら upstream コミットごと、固定コミット不明なら固定コミットごとに決まるため、完全一致で判定する
gh issue list --label "$LABEL" --state closed --json number,title --limit 500 > "$tmp/closed.json"
closed_no=$(TITLE="$title" json "$tmp/closed.json" 'import os; m=[i["number"] for i in d if i["title"] == os.environ["TITLE"]]; print(m[0] if m else "")')
if [ -n "$closed_no" ]; then echo "同じタイトルの Issue は判断済みです (#$closed_no)。"; exit 0; fi

gh issue create --title "$title" --body-file "$body" --label "$LABEL"
