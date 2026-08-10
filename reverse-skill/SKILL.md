---
name: reverse-skill
description: 逆向工程 / 安全研究 总控入口。覆盖二进制逆向(IDA/Ghidra/radare2)、APK/移动端逆向、.NET 逆向、JS 加密参数、恶意软件分析、渗透测试、攻击链编排、CTF 全栈、固件渗透、API/LLM 安全等 80+ 子方向。当用户提出逆向、反编译、脱壳、签名分析、抓包、漏洞利用、CTF、授权渗透、样本分析等任务时使用本技能,它会自动路由到对应子模块。仅在合法授权范围内使用。
---

# Reverse-Skill 总控入口

本技能是 `reverse-skill` 技能包的**唯一注册入口**。技能包本体(含 85 个子模块与路由总控)已安装在:

```
~/.workbuddy/reverse-skill-pkg/
```

## 使用方式(ACTION REQUIRED)

1. 读取并遵循包内路由总控:
   - `~/.workbuddy/reverse-skill-pkg/skills/SKILL.md`(即 `reverse-skill-router`,负责按任务分发到子技能)
2. 按总控指令执行:读 `MASTER-ROUTING.md` 或运行 `scripts/master-route.ps1 -Hint "..."` 确定 PRIMARY 子模块;落地 `work/<case>/scope.md`;`auth 未 granted` 禁止对目标 ACT;打开 PRIMARY 子模块的 `SKILL.md` 执行。
3. 子模块均位于 `~/.workbuddy/reverse-skill-pkg/` 内,通过相对路径引用(如 `skills/api-security/SKILL.md`、`../CTF-Sandbox-Orchestrator/...`),包本体结构未被改动,相对引用保持有效。

## 重要约束

- **授权优先**:所有逆向/渗透/漏洞利用动作必须先确认 scope 授权(`ops/scope-contract.md`)。仅用于 CTF、授权渗透测试、自有资产安全研究等合法场景。
- 本入口不重复包含子技能内容;所有方法论与脚本以 `~/.workbuddy/reverse-skill-pkg/` 内文件为准。
