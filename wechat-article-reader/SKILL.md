---
name: wechat-article-reader
description: |
  Read WeChat Official Account (微信公众号) articles and extract clean text content.
  
  Use this skill whenever the user provides a WeChat article URL (mp.weixin.qq.com/s/...)
  or asks to read/analyze/fetch content from a WeChat article. Also triggers for
  requests like "帮我读下这篇微信文章", "抓取公众号文章", "提取微信文章内容".
  
  The skill can extract title, author, account name, publish date, full text content,
  and image URLs from any public WeChat article.
  
src: ~/.lightclaw/workspace/skills/wechat-article-reader
---

# WeChat Article Reader

Read and extract clean content from WeChat Official Account (微信公众号) articles.

## When to use

User provides a WeChat article URL (contains `mp.weixin.qq.com/s/`) and wants to:
- Read the full article content
- Extract title, author, date, and body text
- Get article metadata
- Analyze an article from a WeChat Official Account

## How it works

The skill uses a script that:
1. Fetches the article HTML with a WeChat-like mobile User-Agent
2. Parses the HTML with BeautifulSoup
3. Extracts structured content from the standard WeChat article layout
4. Returns clean text without ads, scripts, or navigation clutter

## Usage

Read the script and run it with the provided URL:

```bash
python3 ~/.lightclaw/workspace/skills/wechat-article-reader/scripts/read_article.py "<URL>" --format text
```

### Output formats

- `--format text` (default): Human-readable text with metadata header
- `--format markdown`: Markdown with title, metadata, and image links
- `--format json`: Full structured JSON for programmatic use

### Example

```bash
# Plain text output
python3 read_article.py "https://mp.weixin.qq.com/s/abc123"

# Markdown output (good for saving as .md)
python3 read_article.py "https://mp.weixin.qq.com/s/abc123" --format markdown > article.md

# JSON output (for analysis)
python3 read_article.py "https://mp.weixin.qq.com/s/abc123" --format json
```

## Output

The script extracts and returns:
- **title**: Article title
- **author**: Author name (if available)
- **account**: WeChat Official Account name
- **date**: Publish date (if available)
- **content**: Full article text, cleaned and formatted
- **content_length**: Character count
- **image_count**: Number of images in the article
- **images**: List of image URLs (up to 20)

## Error handling

If the script fails:
1. Check if the URL is correct and publicly accessible
2. The article may require verification (WeChat anti-bot triggered)
3. Try again after a few seconds — temporary blocks are common

## Requirements

- Python 3.8+
- `beautifulsoup4` package (`pip install beautifulsoup4`)
- `lxml` package (optional, improves parsing speed)

Install with:
```bash
pip install beautifulsoup4 lxml
```
