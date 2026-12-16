# 城镇整合：归档与本地开发入口

本页保留 2026-10-24 城镇整合完成记录。后续开发以当前本地副本 `/home/x1-lite/Work/agy/games/shu` 为准；副本使用 Godot 4.7.2 stable 和 GDScript。

| 项目 | 入口 |
| --- | --- |
| 当前本地副本 | `/home/x1-lite/Work/agy/games/shu` |
| 新混合场景 | `scenes/demos/cultivation_engine_v05_town_hd2d.tscn` |
| 原 P1b 对照场景 | `scenes/demos/cultivation_engine_v04_town_walk.tscn` |
| Godot | 4.7.2 stable，Compatibility |

整合后，城镇能力与混合表现已接入《蜀》。现有 `EngineSession` 继续作为宿主；《承平》保留为独立只读参考，不导入另一套全局状态。后续短期分支、合并与部署历史不作为当前副本的操作指引。
