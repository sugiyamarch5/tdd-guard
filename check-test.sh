#!/bin/bash
# tdd-guard: テストファイルが存在しない場合、実装ファイルの書き込みをブロックする

IFS= read -r input

# file_pathをgrepで抽出
file_path=$(echo "$input" | grep -o '"file_path": *"[^"]*"' | grep -o '"[^"]*"$' | tr -d '"')

if [ -z "$file_path" ]; then
  exit 0
fi

# テストファイル自体・設定ファイル・非コードファイルはスキップ
case "$file_path" in
  *.test.*|*.spec.*|*test_*|*_test.*) exit 0 ;;
  *.md|*.json|*.yml|*.yaml|*.txt|*.env*) exit 0 ;;
  */__tests__/*|*/test/*|*/tests/*) exit 0 ;;
esac

# 対象拡張子のみチェック（.ts .js .py .tsx .jsx）
case "$file_path" in
  *.ts|*.js|*.py|*.tsx|*.jsx) ;;
  *) exit 0 ;;
esac

# ファイル名・ディレクトリを取得
base=$(basename "$file_path")
dir=$(dirname "$file_path")
name="${base%.*}"
ext="${base##*.}"

# テストファイルの候補を探す
found=0
for candidate in \
  "${dir}/${name}.test.${ext}" \
  "${dir}/${name}.spec.${ext}" \
  "${dir}/__tests__/${base}" \
  "${dir}/../tests/${base}" \
  "${dir}/test_${base}" \
  "${dir}/${name}_test.${ext}"
do
  if [ -f "$candidate" ]; then
    found=1
    break
  fi
done

if [ "$found" -eq 0 ]; then
  echo "🚫 [tdd-guard] テストファイルが見つかりません: $file_path"
  echo "   先にテストを作成してください（例: ${name}.test.${ext}）"
  exit 2
fi

exit 0
