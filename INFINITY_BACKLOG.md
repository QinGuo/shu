# 《蜀》（蜀道侠客行 / shu）Infinity 自治待办

> 本文件供 `/home/x1-lite/infinity/runner.py` 机读调度。自治会话仅在 `/home/x1-lite/infinity/worktrees/shu`（`auto/infinity-*` 分支）中执行，重构建/语音/Godot 批量任务需经 `/home/x1-lite/.local/bin/agy-heavy-run` 包装。

## Auto-Eligible Queue (自治绿灯任务)

- [ ] `[P1][auto][qa]` **剧情图谱与任务/立绘资源引用完整性体检** — 运行 `python3 tools/audit_story_graph.py`，排查死链节点、缺失头像/语音键与异常分支条件并修复，补充单元测试或断言（`verify: python3 tools/audit_story_graph.py`）
- [ ] `[P2][auto][qa]` **itch.io 上架前 Preflight 自动化校验补强** — 核查 Web 打包产物压缩率、gzip 头配置、字体覆盖与移动端触控安全区，修复任何 Preflight 告警项（`verify: python3 tools/audit_story_graph.py`）
- [ ] `[P2][auto][heavy]` **多分辨率养成/战斗 UI 布局巡检修复** — 按 `godot-quest-and-ui-audit` 规范并通过 `/home/x1-lite/.local/bin/agy-heavy-run` 检查 16:9 / 桌面 / 移动横屏的越界与裁剪问题并修复（`verify: python3 tools/audit_story_graph.py`）

## Needs Human Taste (需人类拍板)

- [ ] `[P1][human]` **第二章剧情节奏与小红书/itch.io 首发素材定调** — 确认首发宣传视频/封面图风格以及是否开启第一批外部玩家试玩
- [ ] `[P2][human]` **当前工作区字体改动确认** — 审阅主仓中 4 个未提交 `.otf/.ttf` 字体文件是否合入 `main` 并重建 HD Web 包

## Completed / Blocked Log
