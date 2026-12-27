# Changelog

All notable changes to **Windbreath Village (风息村落物语)** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.0.1] - 2026-12-27

### Added
- **全量接入 16 个外部 Text-to-Audio 交付音频（零程序合成占位）**：
  - 10 个核心交互音效升级为 `v02` 温润实录感版本（樱桃木点击、木棋拾起、竹片旋转、苔草落子、水滴对齐、玻璃风铃和鸣、露珠气泡、门铃木笛迎宾、大木榫 F6/9 落成、绘本通关长笛收束）；
  - 4 个新增交互音效 `v01`（拇指琴轻互动、复古胶片快门留影、棉纸拆信、陶瓷风铃四季转场）；
  - 2 条 60 秒真立体声四季自然环境底床 `v01`（秋枫干爽微风 `-29.3 LUFS`、冬雪静谧松风 `-30.3 LUFS`，零 50 Hz 梳状谐波）。
- **独立质检与混音平衡校准 (`AudioManager.gd`)**：收录全部 16 份交付回执至 `docs/audio_prompts/receipts/`；新增 `SFX_GAIN_SCALE` 与 `SEASON_AMBIENT_GAIN` 精细平衡 `edge_match`、`resident_pet_warm`、`craft_wonder`、`camera_shutter_soft` 与 `tile_rotate` 相对响度与单声道外放余量。
- **回归测试覆盖**：`TestSuite.gd` 新增全部 16 条交付音轨的存在性、映射优先级与加载断言。

## [2.0.0] - 2026-12-27

### Added
- **卡池与美术全量扩充**：
  - 新增 2 类基础地块：**山坡果林 (`tile_orchard`)** 与 **曲溪荷湾 (`tile_lotus_stream`)**（基础地块 10 → 12）；
  - 新增 1 座风物奇观：**望月凉亭 (`wonder_pavilion`)**（奇观 5 → 6，兼计宜居风景宅与美化邻舍）；
  - 补齐 2 张专属手绘明信片：**《萤火茶寮》(pc_05)** 与 **《万象桃源》(pc_06)**，实现 **6 章节 × 6 专属明信片**一一对应；
  - 新增 **四季正交叠加系统**（春樱 / 夏荷 / 秋枫 / 冬雪），独立于昼夜光影叠加色偏、粒子形状与季节环境音钩子。
- **山间来信（村落心愿，`WishEngine.gd` / `WishLetterModal.gd`）**：无尽禅意模式与通关自由续玩下每铺 5 块温和触发一封居民手写信，达成后可收下资源回礼（零倒计时、无失败惩罚）。
- **无尽模式 3 槽位画卷存档**：支持新建/切换/二次确认清空 3 个独立村落，启动时无损自动迁移旧版 `windbreath_zen_village.json` 至槽位 0。
- **Android Adaptive Icon 与 Windows 图标**：新增 `432×432` 前景/背景/单色自适应图标与多尺寸 `windbreath.ico`，并在 `tools/verify_project.ps1` 增加 `-ExportAndroidRelease` 环境变量签名导出入口。

## [1.5.0] - 2026-12-27

### Added
- **居民真实图连通 BFS 寻路 (`VillagerManager.gd`)**：阿禾、柳姨、远风等步行居民严格沿连通石路及灯笼木桥拐弯漫步，霜羽沿水系巡游，告别穿地块直线飞移。
- **点击居民气泡对话与冷却惊喜掉落**：轻触地图上的村民/小动物可触发弹跳动画、头顶羊皮纸台词气泡（持续 3.6 s）及 20 s 温和冷却的小礼（稻穗/茶香/竹木/好心情）。
- **视口跟随粒子与轻动态氛围**：环境花瓣/落叶/雪花/萤火虫动态跟随相机可见区域回绕；新增 `assets/shaders/river_flow.gdshader`、溪流流动水丝、民居/茶寮炊烟、水车水花脉冲、温泉水雾与落子金色涟漪环。
- **「赏景」纯净伴侣模式升级**：新增「留影」无 UI 截图导出（`user://snapshots/`）与「专注」轻柔番茄钟（15 / 25 / 45 分钟）。

## [1.4.0] - 2026-12-27

### Added
- **16 份符合 `audio-prompt-spec` 的只读音频提示词规格文档 (`docs/audio_prompts/`)**：涵盖 10 个现有交互音效 `v02` 温润实录感升级、4 个新功能音效 `v01`（轻互动抚摸、留影快门、拆信宣纸、四季风铃转场），以及 2 条四季自然立体声环境底床 `v01`（秋枫干爽微风、冬雪静谧松风）。
- **最高收益空位柔和提示环 & 每张手牌独立旋转记忆**：切换查看其他手牌不再覆盖已转好的方向；未预览时以柔和脉动金环提示当前最高和煦收益空位。
- **局内暂停菜单补齐触控震动开关**（`PauseHapticsCheck`），与主菜单设置保持一致并即时持久化。
- **`AudioManager` 升级映射钩子**：内置 `SFX_ASSET_MAP` 与 `SEASON_AMBIENT_MAP`，支持外部文字转音频交付后无缝热切换，未交付前自动平滑回退现有 `.ogg`。

### Fixed
- **预览与实际结算和煦值 100% 同源对齐**：`EcosystemEngine.evaluate_placement_preview()` 改为通过同一套 `_evaluate_board_raw()` 模拟计算差值，消除预览加分与实际增量不一致的问题。
- **补齐温泉亭与木桥协同加分及白鹭 BFS 连通判定**：落实「温泉静谧 +6」「跨溪通途 +6」结算奖励；修正「水车磨坊」文案为带动相邻农田×2；「溪畔白鹭」改为真实 BFS 连通水系分量 ≥ 3 或拥有荷塘/木桥解锁。
- **地图相机平移边界钳制**：防止无限拖动丢失村庄视野。

### Changed
- 将 `tools/generate_audio.py` 顶部明确标注为 Legacy / Deprecated，禁止用程序合成覆盖正式音频。

## [1.3.0] - 2026-11-25

### Changed
- **全套自然立体声环境音重制与混音融合 (`v02`)**：
  - 切换常驻溪流微风轨至 `amb_village_brook_wind_loop_v02.ogg`（60 秒真立体声鹅卵石浅溪与远风竹叶，频谱质心约 `1073–1086 Hz`，`650–2600 Hz` 清泉水花占 `~57%`，`-28.9 LUFS`），彻底取代旧版程序粉噪导致的“收音机电流盲音”与低沉闷吼；
  - 切换可选细雨陪衬轨至 `amb_village_rain_breeze_loop_v02.ogg`（60 秒真立体声木檐竹叶细雨，质心约 `1092–1101 Hz`，`500–3500 Hz` 占 `~81%`，`-29.2 LUFS`），去除冲突钟琴脉冲；
  - 对两条 `v02` 环境音额外实施全长 `50 Hz` 倍频窄带净化与 `5 ms` 过零平滑，保证首尾无缝回绕与底噪洁净。
- **混音平衡与界面文案同步**：
  - 针对 `-29 LUFS` 轻柔环境底床校准 `AudioManager.gd` 增益比例（溪流 `amb_v * 0.68`、细雨 `amb_v * 0.62`），稳定保持在 `BGM_v02` 下方约 `10 dB` 的温暖护垫；
  - 清理淘汰的旧版 `amb_brook_loop`、`amb_rain_chime_loop` 与未用 `v01` 运行时资源，同步更新设置与指南中的「林间细雨白噪音」文案及 `tests/TestSuite.gd` 全音轨加载回归断言。

## [1.2.0] - 2026-11-25

### Changed
- **背景音乐音质升级至 `v02` (`bgm_village_pastoral_loop_main_v02.ogg`)**：
  - 切换 `AudioManager.gd` 主背景音轨至 80 秒（`72 BPM / 4/4 / F 大调`）原声室内乐 `v02` 版本，频谱质心由初版 `259 Hz` 提升至约 `520 Hz`（`500–2500 Hz` 原声主体占比 >40%），告别沉闷低频堆积与刺耳合成高频；
  - 对循环尾部施以 `5 ms` 过零平滑与 Tail-Wrap 无缝衔接，消除循环接缝响度断层与末点电平阶跃，整体集成响度稳定在 `-17.8 LUFS`。
- **工程包体与资产清理**：
  - 清理未使用的 `v01` 运行时音频残留（`bgm_village_pastoral_loop_main_v01.ogg*`）；
  - 新增 `assets/audio/source/.gdignore`，并在 `.gitignore` 与 `export_presets.cfg` 中排除 23 MB 级别原始 `.wav` 母带，保证 Git 仓库与多端安装包轻量整洁；
  - 收录完整音频生成规范及独立核验回执至 `docs/audio_prompts/`，并在 `tests/TestSuite.gd` 加入 `v02` 音轨及 `v01` 清理回归断言。

## [1.1.0] - 2026-11-25

### Added
- **5 步互动新手引导 (`src/ui/TutorialCoach.gd`)**：首次进入村落自动开启，根据玩家真实选牌旋转、预览空位、放置地块操作自动推进步骤，支持随时跳过或从指南/暂停界面重新开启。
- **4 分页图文玩法说明弹窗 (`src/ui/GameplayGuideModal.gd`)**：在主菜单、图鉴页、局内顶部「玩法」按钮与暂停弹窗均可随时打开，涵盖「核心操作」「协同加分（双六边形配对图解）」「风物居民」「模式图鉴」四大模块，内置 `TouchScrollContainer` 滑动与一键开启互动引导入口。
- **全手牌旋转边缘预览 (`src/ui/HexEdgePreview.gd`)**：提取共享微缩六边形边缘组件，所有手牌卡片在显示农田/建筑图标的同时实时渲染随旋转同步转动的蓝色溪流与米色石路接口。

### Changed
- 弹窗开启时自动屏蔽底层 `VillageWorld` 误触，并增强 `TouchScrollContainer` 跨 `CanvasLayer` 遮挡检测。
- 扩展 `tests/TestSuite.gd` 覆盖 `GameplayGuideModal`、`TutorialCoach`、`HexEdgePreview` 与 `tutorial_seen` 持久化。

## [1.0.0] - 2026-11-25

### Added
- **核心玩法闭环**：完成六边形田园拼接 × 生态微循环经营（溪流灌溉、水力驱动、宜居风景宅、道路与水路连通、1 步撤回、手牌微调与风物工坊建造）。
- **动态世界与居民系统**：6 位村民与动物伙伴（阿禾、柳姨、团子、霜羽、远风、绒雪）沿连通道路/水系实时漫游与冒泡产出。
- **双模式与长线收集**：包含 6 大主题章节箱庭、4 张全彩纪念明信片收集册、无尽禅意造景模式及「赏景」纯净模式。
- **四种昼夜光影与白噪音混音**：支持晨曦薄雾、午后暖阳、落日余晖、萤火夏夜切换；内置田园配乐、溪流声与细雨风铃声多轨混音。
- **Nanobanana 美术与离线音频流水线**：生成全套手绘风背景、图标、地标、道具、居民与明信片插画（39 张 PNG）以及 13 个 OGG 音乐音效。
- **移动端 UX 与自动化验证**：内置 `TouchScrollContainer` 解决触屏滚动被图标遮挡问题，包含 `tests/TestSuite.gd` 全自动单元测试与集成测试。
