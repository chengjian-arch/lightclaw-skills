---
name: file_reader
description: "读取和解析文本文件。当用户提到：读文件、读取txt、读取文本、看文件内容、打开文件、查看文档、解析json/yaml/csv、读代码文件时使用。支持：txt, md, json, yaml, csv, log, sql, py, js, html, css, xml等文本格式。"
metadata:
  {
    "lightclaw":
      {
        "emoji": "📄",
        "requires": {}
      }
  }
---
# File Reader - 文本文件读取技能

**触发词：读文件、读取txt、看文件、打开文件、查看内容、解析文件、读一下这个文件、文件内容是什么**

## 核心能力

快速读取各种文本文件，自动检测编码，智能处理大文件。

## 支持的文件类型

| 类别 | 扩展名 |
|------|--------|
| 纯文本 | `.txt`, `.md`, `.log`, `.ini`, `.toml`, `.cfg` |
| 数据文件 | `.json`, `.yaml`, `.yml`, `.csv`, `.tsv`, `.xml` |
| 代码文件 | `.py`, `.js`, `.ts`, `.html`, `.css`, `.sql`, `.sh` |
| 配置文件 | `.env`, `.gitignore`, `.dockerfile`, `Makefile` |

## 使用方法

### 1. 读取整个文件

```
直接告诉我文件路径，我会读取并展示内容。
```

### 2. 读取部分内容

```
使用 read_file 工具的 start_line 和 end_line 参数读取指定行。
```

### 3. 大文件处理

超过 500 行的文件，自动分段读取：

```bash
# 查看文件行数
wc -l "/path/to/file"

# 读取前 100 行
head -n 100 "/path/to/file"

# 读取后 100 行
tail -n 100 "/path/to/file"

# 搜索关键词
grep -n "关键词" "/path/to/file"
```

### 4. 编码检测

如果文件有乱码，先检测编码：

```bash
file -bi "/path/to/file"
# 或
iconv -f GBK -t UTF-8 "/path/to/file" > "/tmp/converted.txt"
```

## 快速示例

**用户：** "帮我读一下 /Users/demo/notes.txt"
**响应：** 使用 read_file 读取，返回内容摘要和关键段落。

**用户：** "这个 json 文件有什么字段"
**响应：** 读取文件，列出顶层 key 和结构。

**用户：** "日志文件最后 50 行是什么"
**响应：** 使用 tail -n 50 读取并总结。

## 注意事项

- PDF、Word、Excel 等二进制文件由 `pdf` 技能处理
- 图片文件由 `image-vision` 技能处理
- 大文件优先展示摘要，避免输出过长
