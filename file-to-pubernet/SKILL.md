# file-to-pubernet

一键将本地文件上传到临时公网，生成可下载链接。

## 用途

- 在无法直接发送文件的环境（如 QQ 机器人）提供下载链接
- 快速分享临时文件给他人
- 跨设备文件传输

## 使用方式

```bash
# 默认用 litterbox（国内直连，推荐）
file-to-pubernet /path/to/file.mp4

# 指定过期时间（litterbox 支持）
file-to-pubernet /path/to/file.mp4 --expire=24h

# 指定服务
file-to-pubernet /path/to/file.mp4 --service=transfer  # 海外稳定
file-to-pubernet /path/to/file.mp4 --service=fileio   # 一次性分享

# 上传并复制链接到剪贴板
file-to-pubernet /path/to/file.mp4 --copy
```

## 支持的服务

| 服务 | 保留时间 | 最大文件 | 特点 |
|------|---------|---------|------|
| **litterbox** | 1h~72h 可选 | 200 MB | 国内 **直连可用**，推荐默认 |
| **transfer.sh** | 14 天 | 10 GB | 海外稳定，国内需代理 |
| **file.io** | 一次下载后删除 | 100 GB | 一次性分享，适合敏感文件 |

## 安装

```bash
# 安装依赖
apt install curl xclip -y  # xclip 可选

# 软链到 PATH
ln -s /root/.lightclaw/workspace/skills/file-to-pubernet/file-to-pubernet.sh /usr/local/bin/file-to-pubernet
```

## 示例

```bash
# 从本地上传生成下载链接
file-to-pubernet ~/Videos/demo.mp4 --expire=24h

# 输出示例：
# 📤 上传中: demo.mp4 (15M) → litterbox
# ⏰ 过期: 24h
# ✅ 上传成功！
# 📦 文件: demo.mp4 (15M)
# 🔗 链接: https://litter.catbox.moe/abc123.mp4
```

---

_创建日期: 2026-04-24_
