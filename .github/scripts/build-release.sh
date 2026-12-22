#!/usr/bin/env bash
# 仕様: README.md#配布用-zipgithub-releases
# 配布用 ZIP (ツールごと 6 個 + 全部入り 1 個) とリリースノートを作る。
#
# 使い方: build-release.sh <タグ (vX.Y.Z)> <出力フォルダ>
#   出力: <出力フォルダ>/*.zip と <出力フォルダ>/release-notes.md
#
# ZIP は git archive でタグの時点の保存内容から作るため、作業フォルダにある未管理ファイル
# (06 の外部バイナリなど) は入らず、.bat のバイト列 (CP932・CRLF) もそのまま入る。
set -euo pipefail

tag=${1:?タグ (vX.Y.Z) を指定してください}
out=${2:?出力フォルダを指定してください}

if [[ ! $tag =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "::error::タグは vX.Y.Z 形式にしてください: $tag"; exit 1
fi
if ! git rev-parse -q --verify "refs/tags/$tag^{commit}" > /dev/null; then
  echo "::error::タグ $tag がありません"; exit 1
fi

mkdir -p "$out"
mapfile -t tools < <(git ls-tree -d --name-only "$tag" | grep -E '^[0-9]{2}_')
[ "${#tools[@]}" -gt 0 ] || { echo "::error::ツールのフォルダが見つかりません"; exit 1; }

# --- ZIP ---
for t in "${tools[@]}"; do
  git archive --format=zip -o "$out/$t-$tag.zip" "$tag" "$t" LICENSE
  echo "作成: $out/$t-$tag.zip"
done
all="windows-setting-script-$tag"
git archive --format=zip --prefix="$all/" -o "$out/$all.zip" "$tag"
echo "作成: $out/$all.zip"

# --- リリースノート ---
# 各ツールの説明は、フォルダの README.md の 1 行目「# 名前 — 要約」の要約部分を使う
summary() { git show "$tag:$1/README.md" | head -1 | sed -E 's/^# *//; s/^.* — //'; }
# 前のリリース: このタグより前の履歴にある vX.Y.Z 形式のタグのうち、バージョンが最も新しいもの
prev=$(git tag --merged "$tag^" --sort=-v:refname 2> /dev/null | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | head -1 || true)

notes="$out/release-notes.md"
{
  echo "## 配布物"
  echo
  echo "| ZIP | 内容 |"
  echo "|:---|:---|"
  for t in "${tools[@]}"; do echo "| \`$t-$tag.zip\` | $(summary "$t") |"; done
  echo "| \`$all.zip\` | 全ツールの全部入り |"
  echo
  echo "## 使い方"
  echo
  echo "1. 使うツールの ZIP（またはまとめて全部入りの ZIP）をダウンロードします。"
  echo "2. **展開する前に**、ZIP ファイルを右クリックして「プロパティ」を開き、「セキュリティ: 許可する」にチェックを入れて「OK」を押します（しないと、実行時に「発行元を確認できません」という警告が出ます）。"
  echo "3. 展開して、フォルダ内の \`.bat\` を実行します。管理者権限が必要なツールは、右クリックして「管理者として実行」を選びます。詳しくは各フォルダの \`README.md\` を見てください。"
  echo
  echo "> \`06_edge-remover\` には、Edge のアンインストーラなどの外部バイナリは含まれていません。実行時に自動でダウンロードされます。オフラインの PC で使う場合は、ネットにつながる PC で \`Download Offline Files.bat\` を実行して準備してください。"
  echo
  if [ -n "$prev" ]; then
    echo "## 変更内容（$prev → $tag）"
    range="$prev..$tag"
  else
    echo "## 変更内容（初回リリース）"
    range="$tag"
  fi
  echo
  git log --no-merges --format='- %s (%h)' "$range"
} > "$notes"
echo "作成: $notes"
