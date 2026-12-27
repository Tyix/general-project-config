---
id: "002"
title: 完善通用配置并同步四个全局副本
status: done
priority: high
agent: Codex
created: 2026-12-27
updated: 2026-12-27
depends_on: ["001"]
---

## 目标与验收标准
- [x] 更新母版和说明，将项目规则、Claude 引用、任务模板放入 templates/。
- [x] 验证 PowerShell 同步脚本的只读检查、备份、校验和重复运行。
- [x] 备份并覆盖 Codex、ZCode、DeepSeek Harness、WorkBuddy 的全局偏好，校验四份文件。

## 上下文
- 用户已确认 001 的方案并授权直接覆盖。范围为本目录及四个已安装的全局偏好文件。
- 初始母版与四个副本一致，SHA256 为 6BD34C1D3ED9A8A6031C0E9A26DDE10C8EEBCB9C0B533029B9D417BD7BF2E396。

## 进展日志（只追加）
- 2026-12-27 (Codex) 已检查原件、目标路径与本机 PowerShell 版本。
- 2026-12-27 (Codex) 原件备份至 backups/original-20261227/。已迁移模板，更新母版，编写同步脚本。临时目录测试发现缺失目标被误判为并发修改，已修正空值比较。PowerShell 7 已通过创建、覆盖、回滚与重跑测试。Windows PowerShell 5.1 通过语法检查，本机执行策略限制脚本运行，使用已安装的 pwsh。

- 2026-12-27 (Codex) 已同步四份偏好并核对哈希，原全局文件备份于 backups/20261227-125547-692/。当前会话已出现新版全局偏好和缓存的旧项目模板，磁盘上的项目模板已迁入 templates/。

## 涉及文件
- 全局个人偏好.md、README-使用说明.md、sync.ps1、templates/ 下三个模板、backups/ 下两组备份和四份已安装的全局偏好。

## 验证记录
- PowerShell 7 临时环境通过只读检查、缺失文件创建、未安装目录跳过、备份、目标锁定时回滚、重复同步检查。README 本地链接、Claude 引用、任务字段检查通过。
- 正式执行后用 -Check 复核四份一致，待同步数量 0。独立比对四份新版和四份原件备份 SHA256 均通过。
- ZCode、DeepSeek Harness、WorkBuddy 的新会话加载行为未实测。

## 交接
- 当前进度：已交付，无阻塞。当前目录未使用 Git。
- 下一步：新开会话加载最新规则。后续更新母版后可按 README 使用 pwsh 同步。
