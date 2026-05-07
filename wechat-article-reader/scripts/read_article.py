#!/usr/bin/env python3
"""
Read a WeChat Official Account article and extract clean text content.

Usage:
    python3 read_article.py <url> [--format text|markdown|json]

Requirements:
    - bs4 (beautifulsoup4)
    - lxml (optional, for faster parsing)
"""

import sys
import json
import argparse
import subprocess
import re
from pathlib import Path


def fetch_html(url: str) -> str:
    """Fetch WeChat article HTML using curl with WeChat-like UA."""
    result = subprocess.run(
        [
            "curl", "-s", "-L",
            "-H", "User-Agent: Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) "
                   "AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 "
                   "MicroMessenger/8.0.43(0x18002b2f) NetType/WIFI Language/zh_CN",
            "-H", "Accept: text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8",
            "-H", "Accept-Language: zh-CN,zh;q=0.9,en;q=0.8",
            url,
        ],
        capture_output=True,
        text=True,
        timeout=30,
    )
    if result.returncode != 0:
        raise RuntimeError(f"curl failed: {result.stderr}")
    return result.stdout


def extract_article(html: str) -> dict:
    """Extract title, author, account name, and content from WeChat article HTML."""
    from bs4 import BeautifulSoup

    soup = BeautifulSoup(html, "html.parser")

    # Title
    title_el = soup.find("h1", id="activity-name") or soup.find("h1", class_="rich_media_title")
    title = title_el.get_text(strip=True) if title_el else ""

    # Author
    author_el = (
        soup.find("span", class_="rich_media_meta_nickname")
        or soup.find("a", id="js_name")
        or soup.find("span", id="js_author_name")
    )
    author = author_el.get_text(strip=True) if author_el else ""

    # Account name (公众号名)
    account_el = soup.find("a", id="js_name")
    account = account_el.get_text(strip=True) if account_el else author

    # Publish date
    date_el = soup.find("em", id="publish_time") or soup.find("span", class_="rich_media_meta_primary")
    date = date_el.get_text(strip=True) if date_el else ""

    # Main content
    content_div = soup.find("div", id="js_content")
    if not content_div:
        # Fallback: try rich_media_content class
        content_div = soup.find("div", class_="rich_media_content")

    if not content_div:
        return {
            "title": title,
            "author": author,
            "account": account,
            "date": date,
            "content": "",
            "content_length": 0,
            "error": "Could not find article content div (js_content). The article may require verification or is behind a paywall.",
        }

    # Clean content
    # Remove script and style tags
    for tag in content_div.find_all(["script", "style"]):
        tag.decompose()

    text = content_div.get_text(separator="\n", strip=True)
    # Collapse multiple blank lines
    text = re.sub(r"\n{3,}", "\n\n", text)

    # Extract images
    images = []
    for img in content_div.find_all("img"):
        src = img.get("data-src") or img.get("src", "")
        if src and not src.startswith("data:"):
            images.append(src)

    return {
        "title": title,
        "author": author,
        "account": account,
        "date": date,
        "content": text,
        "content_length": len(text),
        "image_count": len(images),
        "images": images[:20],  # Cap at 20
    }


def to_markdown(article: dict) -> str:
    """Convert article dict to Markdown format."""
    lines = []
    lines.append(f"# {article['title']}")
    lines.append("")
    meta = []
    if article.get("author"):
        meta.append(f"作者：{article['author']}")
    if article.get("account"):
        meta.append(f"公众号：{article['account']}")
    if article.get("date"):
        meta.append(f"日期：{article['date']}")
    if meta:
        lines.append(" | ".join(meta))
        lines.append("")
    lines.append("---")
    lines.append("")
    lines.append(article["content"])

    # Append image URLs as references
    if article.get("images"):
        lines.append("")
        lines.append("---")
        lines.append("")
        lines.append("## 文中图片")
        for i, img in enumerate(article["images"], 1):
            lines.append(f"![图片{i}]({img})")

    return "\n".join(lines)


def main():
    parser = argparse.ArgumentParser(description="Read WeChat Official Account article")
    parser.add_argument("url", help="WeChat article URL (https://mp.weixin.qq.com/s/...)")
    parser.add_argument(
        "--format",
        choices=["text", "markdown", "json"],
        default="text",
        help="Output format (default: text)",
    )
    args = parser.parse_args()

    # Validate URL
    if "mp.weixin.qq.com" not in args.url:
        print("Error: URL must be a WeChat Official Account article (mp.weixin.qq.com)", file=sys.stderr)
        sys.exit(1)

    html = fetch_html(args.url)
    article = extract_article(html)

    if article.get("error") and not article["content"]:
        print(f"Error: {article['error']}", file=sys.stderr)
        sys.exit(1)

    if args.format == "json":
        print(json.dumps(article, ensure_ascii=False, indent=2))
    elif args.format == "markdown":
        print(to_markdown(article))
    else:
        # Plain text
        if article["title"]:
            print(f"标题: {article['title']}")
        if article["author"]:
            print(f"作者: {article['author']}")
        if article["account"]:
            print(f"公众号: {article['account']}")
        if article["date"]:
            print(f"日期: {article['date']}")
        print(f"字数: {article['content_length']}")
        if article.get("image_count"):
            print(f"图片数: {article['image_count']}")
        print("---")
        print(article["content"])


if __name__ == "__main__":
    main()
