# LightClaw Skills 🚀

> 我的 LightClaw 技能库，包含 35+ 实用技能

## 📖 简介

这是我的个人 LightClaw 技能库，涵盖写作、图片处理、PDF操作、云服务、数据分析等多个领域。每个技能都经过实际使用验证，开箱即用。

## 🛠️ 技能列表

### ✍️ 写作与内容

| 技能 | 说明 |
|------|------|
| [wewrite](./wewrite) | 微信公众号写作发布全流程（选题→写作→排版→草稿箱） |
| [paragraph-rewriter](./paragraph-rewriter) | 文章段落改写，降低AI检测率 |
| [book2skill](./book2skill) | 将书籍蒸馏成可执行的技能 |
| [summarize](./summarize) | URL/文件内容摘要 |
| [wechat-article-reader](./wechat-article-reader) | 微信公众号文章抓取 |

### 🖼️ 图片与视觉

| 技能 | 说明 |
|------|------|
| [image-reader](./image-reader) | 图片理解与OCR文字提取 |
| [image-ocr](./image-ocr) | Tesseract OCR 文字识别 |
| [baoyu-compress-image](./baoyu-compress-image) | 图片压缩（WebP/PNG） |
| [baoyu-infographic](./baoyu-infographic) | 信息图生成（21种布局+20种风格） |

### 📄 文档处理

| 技能 | 说明 |
|------|------|
| [pdf](./pdf) | PDF处理全功能（读取/合并/分割/水印/表单填充/OCR） |
| [nano-pdf](./nano-pdf) | 自然语言编辑PDF |
| [ppt-to-video](./ppt-to-video) | PPT转演讲视频（带配音字幕） |

### ☁️ 云服务

| 技能 | 说明 |
|------|------|
| [cloudbase](./cloudbase) | 腾讯云开发全栈工具（小程序/Web/Agent） |
| [tencentcloud-infra](./tencentcloud-infra) | 腾讯云基础设施管理（CVM/Lighthouse/DNS/SSL） |
| [cvm-ai-doctor](./cvm-ai-doctor) | 服务器健康诊断 |

### 🔍 搜索与数据

| 技能 | 说明 |
|------|------|
| [agent-reach](./agent-reach) | 多平台搜索（Twitter/Reddit/YouTube/小红书/B站等14个平台） |
| [searxng](./searxng) | 本地SearXNG隐私搜索 |
| [openclaw-tavily-search](./openclaw-tavily-search) | Tavily AI搜索 |

### 🤖 AI与自动化

| 技能 | 说明 |
|------|------|
| [mmx-cli](./mmx-cli) | MiniMax AI平台CLI（文本/图片/视频/语音/音乐生成） |
| [darwin-skill](./darwin-skill) | 技能自动优化器（8维度评分+迭代优化） |
| [skill-creator](./skill-creator) | 创建、测试、优化技能 |
| [huashu-nuwa](./huashu-nuwa) | 人物思维蒸馏成技能（女娲造人） |
| [self-improving-agent](./self-improving-agent) | 自我改进Agent |

### 🔧 工具与系统

| 技能 | 说明 |
|------|------|
| [cron](./cron) | 定时任务管理 |
| [health-check](./health-check) | LightClaw安全自检与健康巡检 |
| [lightclaw-backup](./lightclaw-backup) | 备份与版本管理 |
| [mcporter](./mcporter) | MCP服务器工具调用 |
| [opencli](./opencli) | 浏览器自动化（79+平台支持） |
| [file-reader](./file-reader) | 文本文件读取解析 |
| [file-to-pubernet](./file-to-pubernet) | 文件转Pubernet格式 |

## 🚀 快速开始

### 安装技能

```bash
# 克隆仓库
git clone https://github.com/chengjian-arch/lightclaw-skills.git

# 复制到 LightClaw 技能目录
cp -r lightclaw-skills/* ~/.lightclaw/workspace/skills/
```

### 配置凭证

部分技能需要配置API凭证：

1. 复制示例配置文件：
```bash
cp skills/wewrite/config.example.yaml skills/wewrite/config.yaml
```

2. 填入你的凭证：
```yaml
wechat:
  appid: "YOUR_APPID"
  secret: "YOUR_APPSECRET"
```

### 使用技能

在 LightClaw 中直接说：

```
帮我写一篇公众号文章，主题是XXX
```

```
读取这张图片的内容
```

```
帮我压缩这个图片
```

## 📁 目录结构

```
skills/
├── README.md           # 本文件
├── .gitignore          # Git忽略配置
├── wewrite/            # 技能目录
│   ├── SKILL.md        # 技能定义（必需）
│   ├── toolkit/        # 工具脚本
│   ├── scripts/        # 可执行脚本
│   └── references/     # 参考资料
├── paragraph-rewriter/
├── image-reader/
└── ...
```

## 🔐 安全说明

- ✅ 所有敏感信息已通过 `.gitignore` 排除
- ✅ 配置文件使用示例模板，不含真实凭证
- ⚠️ 请勿将真实凭证提交到公开仓库

## 📝 技能开发

想创建自己的技能？查看 [skill-creator](./skill-creator) 技能，或参考任意技能的 `SKILL.md` 文件。

核心结构：

```markdown
# 技能名称

## 触发条件
用户说什么话/提供什么输入时触发

## 执行流程
1. 第一步
2. 第二步
3. 输出结果

## 输出格式
输出应该是什么样子
```

## 📜 许可证

本仓库中的技能来自多个开源项目和原创内容，具体许可证请查看各技能目录。

## 🙏 致谢

感谢以下开源项目：
- [LightClaw](https://github.com/lightclaw) - AI Agent 框架
- 各技能引用的开源库和工具

---

**作者**: [Chengjian](https://github.com/chengjian-arch)

**最后更新**: 2025-05-07
