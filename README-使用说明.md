# 通用项目配置 V2 · 使用说明

本目录保存个人偏好母版、项目模板和同步脚本。日常只需维护 [全局个人偏好.md](全局个人偏好.md)。新项目从 [templates](templates/) 取用模板，现有项目可按需合并。

## 1. 更新本机的全局偏好

在本目录打开终端。先查看差异，再按需执行同步。以下命令使用本机已验证的 PowerShell 7。

~~~powershell
# Check only
pwsh -NoProfile -File .\sync.ps1 -Check

# Back up, sync and verify
pwsh -NoProfile -File .\sync.ps1
~~~

- `-Check` 只读，逐个显示一致、待更新、待创建或跳过。确认四个目标都显示“一致”，再看待同步数量是否为 0。
- [sync.ps1](sync.ps1) 以当前用户目录下表中的四个标准路径为准。目标父目录缺失时跳过，父目录存在且文件缺失时创建。使用自定义目录的工具需单独核对。
- 同步以母版完整覆盖有差异的文件。若单独改过某份副本，先把要保留的内容合并回母版。内容一致时跳过写入和备份。
- 脚本先把所有待覆盖的原文件备份至 `backups/年月日-时分秒-毫秒/`，按工具名保存为 `*.md.bak`。校验备份后逐个替换并核对 SHA256。写入发生错误时会尝试回滚本轮改动，遇到并发编辑会提示人工核实。
- 恢复单个工具时，将对应备份复制回下表路径，恢复原文件名。若需统一回退，先用旧版偏好备份恢复母版，再执行同步。首次升级前的四份原件在 `backups/original-20261227/`。备份仅供本地恢复。
- 已有会话可能保留旧规则。同步后新开会话验证。Windows PowerShell 5.1 在本机受脚本执行策略限制，可直接使用上面的 `pwsh` 命令。

## 2. 新项目初始化

1. 将 [项目模板](templates/AGENTS.md) 复制到项目根目录，文件名为 `AGENTS.md`。替换所有 ❓，删除不适用的行，填入实际验证过的运行、检查和测试命令。
2. 如使用 Claude Code，同时复制 [CLAUDE.md](templates/CLAUDE.md) 到项目根目录。它通过 `@AGENTS.md` 引用同目录规则。已有项目保留原约定，按需合并引用。
3. 如需跨会话开发，将 [任务模板](templates/task-template.md) 复制到项目的 `tasks/task-template.md`。首次建档时另存为 `tasks/001-login.md` 这样的编号文件，填写实际编号、标题与日期。已有任务沿用原文件，按需补字段。
4. 项目资料较多时，可将需求、架构、重要决定放在 `docs/requirements.md`、`docs/architecture.md`、`docs/decisions.md`，并在项目规则里链接。小项目可直接写在项目规则和任务记录里。

## 3. 切换模型或接手任务

- 纯问答、只读审阅和简单的一次性小改动默认免建任务。多文件改动、新功能、复杂修复及跨会话工作按任务记录。
- 只选择编号文件。优先处理用户点名的任务。继续项目时先确认原执行者已结束，核对相关 `doing` 任务的交接、代码与工作区。没有可接续任务时，在授权范围内按优先级和编号选择依赖已完成的待办。
- `todo` 表示待办，开工前改为 `doing` 并填 `agent`。无法继续时改为 `blocked`，写清解除条件。恢复后改回 `doing`，验收全部通过后改为 `done`。依赖示例为 `depends_on: ["001"]`。
- 切换前追加日志，更新 `updated`、验证结果、剩余工作和具体下一步。已完成文件按需归档至 `tasks/archive/`，编号保持唯一。

## 4. 安装记录与验证（2026-12-27）

下表中的 `~` 表示当前 Windows 用户目录。全局偏好文件与 Context7 连接分别验证。

| 工具 | 全局偏好路径 | Context7 本机记录 |
| --- | --- | --- |
| Codex | `~/.codex/AGENTS.md` | 已配置，查询成功 |
| ZCode | `~/.zcode/AGENTS.md` | 已找到配置，连接待验证 |
| DeepSeek Harness | `~/.dsh/AGENTS.md` | 待验证 |
| WorkBuddy | `~/.workbuddy/rules/全局个人偏好.md` | 待验证 |

**验证规则加载**：在对应工具新开会话，问“纯审阅是否建任务？如何接续 doing？什么时候使用 blocked？”再询问当前项目特有的测试命令，分别核对全局和项目规则。DeepSeek Harness 若自定义了 `DSH_HOME`，核对实际路径。WorkBuddy 的规则目录仅存放应生效的文件。

**验证 Context7**：在 Codex 的 `/mcp` 或 ZCode 的 Settings → MCP 查看连接，随后要求工具实际查询一个已知版本的公开库并给出文档来源。查询时省略私有代码与密钥。

- 本机使用 HTTP 远程端点 `https://mcp.context7.com/mcp`。Codex 配置在 `~/.codex/config.toml` 的 `[mcp_servers.context7]`，ZCode 在 `~/.zcode/cli/config.json` 的 `mcp.servers`。
- 连接失败时检查端点、客户端字段与错误提示。限流时可按客户端支持的方式配置 API Key，优先引用环境变量。HTTP 请求头示例为 `Authorization: Bearer <API_KEY>`。使用前确认与项目依赖版本匹配，无法访问时查官方文档或本地类型定义。
- 本机通过 Magpie 管理模型路由与用量，可用其面板或 `magpie quota` 查询。带 `# magpie:` 注释的配置由 Magpie 管理，需要调整时使用其界面。

## 5. 其他工具

- Claude Code 的个人偏好可按需合并到 `~/.claude/CLAUDE.md`，本脚本只维护上表四项。[Claude Code 规则引用](https://code.claude.com/docs/en/memory)
- Gemini CLI 可在 `settings.json` 中将 `context.fileName` 设为 `["AGENTS.md", "GEMINI.md"]`，合并时保留其他已用文件名。[Gemini CLI 上下文配置](https://github.com/google-gemini/gemini-cli/blob/main/docs/cli/gemini-md.md)
- Cursor 可在 Settings → MCP 中添加 Context7，或将下方条目合并到 `~/.cursor/mcp.json`。各工具对项目规则文件的支持以实际版本和会话验证为准。

~~~json
{
  "mcpServers": {
    "context7": { "url": "https://mcp.context7.com/mcp" }
  }
}
~~~
