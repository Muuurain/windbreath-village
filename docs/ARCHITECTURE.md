# 《风息村落物语》(Windbreath Village) 技术架构说明

## 1. 引擎与渲染选型
- **引擎**：Godot 4.7.2 Stable Mono（强类型 GDScript 2.0 构建，免 .NET AOT 与 NDK 交叉编译风险，稳定导出 Android APK）。
- **渲染后端**：`GL Compatibility`（OpenGL ES 3.0），配合 `import_etc2_astc=true` 优化移动端显存与续航。
- **分辨率与安全区**：逻辑竖屏 `720×1280`，`canvas_items` + `expand`，全面接入 `DisplayServer.get_display_safe_area()` 适配刘海屏与手势导航条。

## 2. 分层目录设计
- `src/autoload/`：`EventBus`（事件解耦）、`GameData`（12 地块 + 6 风物 + 6 居民 + 6 章节 + 6 明信片 + 4 氛围 + 4 四季）、`SaveManager`（局外收藏、章节断点与 3 槽位无尽禅意村落 JSON 持久化，含旧档无损迁移）、`AudioManager`（多轨无缝循环环境音 + `SFX_ASSET_MAP` 升级映射 + 池化音效）。
- `src/core/`：纯数据与逻辑层（`HexMath`、`EcosystemEngine` 预览/结算同源与 BFS 连通分量、`WishEngine` 山间来信、`VillageState`），完全不依赖渲染树，支持 `--headless` 下毫秒级单元测试。
- `src/world/`：`HexTileNode`（底层六边形纹理 + 动态水波/炊烟/温泉雾/水花/落子涟漪）、`VillagerManager`（BFS 沿石路/木桥/溪流寻路 + 点击气泡互动与冷却赠礼 + 视口跟随四季粒子）、`VillageWorld`（双指缩放、边界钳制、推荐金环、居民点击优先分发）。
- `src/ui/`：`TouchScrollContainer`、`HexEdgePreview`、`GameplayGuideModal`、`TutorialCoach`、`WishLetterModal`、`UiStyles`、`MainMenu`（含 3 槽画卷选择）、`ChapterSelectScreen`、`AlmanacScreen`、`GameHud`（含四季/来信/留影/专注计时）。
- `tools/` & `tests/`：离线美术处理脚本（`process_nano_assets.py`，含 Adaptive Icon 与 `.ico` 生成）、自动化验证与签名导出脚本（`verify_project.ps1`）、完整集成测试（`TestSuite.gd`）。`tools/generate_audio.py` 已标注 Deprecated。
