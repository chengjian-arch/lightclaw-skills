#!/usr/bin/env python3
"""段落改写器输出提取工具。

从 paragraph-rewriter 技能生成的 JSON 输出中提取纯文本段落。
用法:
    echo '{"paragraphs":["第一段","第二段"]}' | python3 scripts/extract_paragraphs.py
    python3 scripts/extract_paragraphs.py output.json
    python3 scripts/extract_paragraphs.py -f input.json -o result.txt
    python3 scripts/extract_paragraphs.py -f input.json --join ""       # 段落间无空行
    python3 scripts/extract_paragraphs.py -f input.json --join "\n\n"   # 段落间双换行（默认）
"""

import argparse
import json
import sys


def extract(text: str, join: str = "\n\n") -> str:
    """从 JSON 文本中提取 paragraphs 数组，返回纯文本。

    Args:
        text: 包含 {"paragraphs": [...]} 的 JSON 字符串。
        join: 段落之间的连接符，默认双换行。

    Returns:
        纯文本，段落之间用 join 连接。
    """
    text = text.strip()
    # 去掉可能包裹的 markdown 代码块
    if text.startswith("```"):
        lines = text.split("\n")
        # 去首行（```json）和尾行（```）
        lines = [l for l in lines if not l.strip().startswith("```")]
        text = "\n".join(lines)

    data = json.loads(text)
    paragraphs = data["paragraphs"]
    return join.join(paragraphs)


def main():
    parser = argparse.ArgumentParser(description="从段落改写器 JSON 输出中提取纯文本")
    parser.add_argument("file", nargs="?", help="输入 JSON 文件路径（缺省则读 stdin）")
    parser.add_argument("-f", "--input-file", help="输入 JSON 文件路径")
    parser.add_argument("-o", "--output-file", help="输出文本文件路径（缺省则输出 stdout）")
    parser.add_argument("--join", default="\n\n", help="段落连接符（默认: 双换行）")
    args = parser.parse_args()

    # 读取输入
    src = args.input_file or args.file
    if src:
        with open(src, "r", encoding="utf-8") as f:
            raw = f.read()
    else:
        raw = sys.stdin.read()

    result = extract(raw, join=args.join)

    # 写输出
    if args.output_file:
        with open(args.output_file, "w", encoding="utf-8") as f:
            f.write(result)
    else:
        print(result)


if __name__ == "__main__":
    main()
