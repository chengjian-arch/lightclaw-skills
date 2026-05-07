#!/usr/bin/env bash
# file-to-pubernet: 本地文件上传到临时公网
# 用法: file-to-pubernet <文件路径> [--service=litterbox|transfer|fileio] [--copy]
set -euo pipefail

FILE=""
SERVICE="litterbox"
COPY=false
EXPIRE="72h"  # litterbox 默认过期时间

for arg in "$@"; do
    case "$arg" in
        --service=*) SERVICE="${arg#*=}" ;;
        --expire=*) EXPIRE="${arg#*=}" ;;
        --copy) COPY=true ;;
        --help|-h)
            echo "用法: file-to-pubernet <文件> [--service=litterbox|transfer|fileio] [--expire=1h|12h|24h|72h] [--copy]"
            echo ""
            echo "服务:"
            echo "  litterbox  - catbox临时版 (默认, 72h/1h/12h/24h可选)"
            echo "  transfer   - transfer.sh (14天, 10GB)"
            echo "  fileio     - file.io (一次性下载, 100GB)"
            exit 0
            ;;
        *) FILE="$arg" ;;
    esac
done

if [[ -z "$FILE" ]]; then
    echo "❌ 请指定文件路径"
    echo "用法: file-to-pubernet <文件> [--service=litterbox|transfer|fileio] [--copy]"
    exit 1
fi

if [[ ! -f "$FILE" ]]; then
    echo "❌ 文件不存在: $FILE"
    exit 1
fi

FILENAME=$(basename "$FILE")
FILESIZE=$(du -h "$FILE" | cut -f1)
URL=""

echo "📤 上传中: $FILENAME ($FILESIZE) → $SERVICE ..."

case "$SERVICE" in
    litterbox)
        # litterbox.catbox.moe — 支持国内直连，可选过期时间
        case "$EXPIRE" in
            1h|12h|24h|72h) ;;
            *) EXPIRE="72h"; echo "⚠️  不支持 $EXPIRE，默认 72h" ;;
        esac
        URL=$(curl -s \
            -F "reqtype=fileupload" \
            -F "fileToUpload=@$FILE" \
            -F "time=$EXPIRE" \
            https://litterbox.catbox.moe/resources/internals/api.php \
            --max-time 60 2>/dev/null)
        echo "⏰ 过期: $EXPIRE"
        ;;
    transfer)
        URL=$(curl -s --upload-file "$FILE" "https://transfer.sh/$FILENAME" --max-time 60 2>/dev/null)
        echo "⏰ 过期: 14天"
        ;;
    fileio)
        RESP=$(curl -s -F "file=@$FILE" https://file.io --max-time 60 2>/dev/null)
        URL=$(echo "$RESP" | jq -r '.link // empty' 2>/dev/null)
        if [[ -z "$URL" ]]; then
            echo "❌ file.io 上传失败: $RESP"
            exit 1
        fi
        echo "⚠️  过期: 一次下载后删除"
        ;;
    *)
        echo "❌ 未知服务: $SERVICE (可选: litterbox, transfer, fileio)"
        exit 1
        ;;
esac

if [[ -z "$URL" || "$URL" == *"error"* || "$URL" == *"Error"* ]]; then
    echo "❌ 上传失败（$SERVICE 无返回）"
    echo "💡 提示: 国内推荐 litterbox，海外可用 transfer / fileio"
    exit 1
fi

echo "✅ 上传成功！"
echo "📦 文件: $FILENAME ($FILESIZE)"
echo "🔗 链接: $URL"

if $COPY && command -v xclip &>/dev/null; then
    echo -n "$URL" | xclip -selection clipboard
    echo "📋 已复制到剪贴板"
fi
