# 音频生成提示词：sfx_craft_wonder_chord_oneshot_main_v02

> **文档性质与防覆盖声明（致下游音频生成 Agent）**：本文件由 `audio-prompt-spec` 规范生成，是**只读输入提示词与制作规格文档**。**音频尚未生成**，文中目标音频路径均为计划输出路径。
> **严禁修改或覆盖本文件**：你在完成音频生成后输出交付报告或回执时，**绝对不要修改、追加或覆盖本提示词文件（`sfx_craft_wonder_chord_oneshot_main_v02_prompt.md`）**；请**新建一份独立的交付回执文件**（`D:\Code\project\windbreath_village\docs\audio_prompts\receipts\sfx_craft_wonder_chord_oneshot_main_v02_delivery_report.md`）记录实际生成的音频路径、参数校验结果与后期处理事项。
> **生成路线与音质优先级要求（非常重要）**：为获得更真实自然的音色质感与更好的整体音频效果，**请优先使用文字转音频（Text-to-Audio / 文字转音乐）功能生成原始高质量音频素材，并在后期通过 DAW、FFmpeg 或音频处理脚本对生成结果进行修改、调整、裁切、循环接缝处理与响度/格式标准化**（详见第 10 节“后期处理要求”）。**严禁**仅因文字转音频模型的裸输出难以一步保证精确时长、严格恒速或采样级无缝循环，就跳过文字转音频功能而直接改用纯代码合成（如 `numpy` 振荡器/加性合成从零捏造声音）替代正式交付。仅当当前环境确实不具备可用文字转音频能力或接口受限失败时，才可生成明确标注为“程序化临时占位音”的替代音频，并在独立交付回执中如实说明原因。

## 1. 资产元信息

### 基本信息

| 字段 | 内容 |
| --- | --- |
| 项目名称 | 风息村落物语 (Windbreath Village) |
| asset_id | `AUD_SFX_CRAFT_WONDER_02` |
| 主文件名 | `sfx_craft_wonder_chord_oneshot_main_v02` |
| 资产类型 | `sfx` |
| 用途 | 替代旧版合成奇观音效，用于耗材建成水车磨坊/灯笼茶寮/木桥/风铃花塔/温泉亭/望月亭时的成就和弦 |
| 优先级 | `P0` |
| 提示词版本 | `v02` |
| 目标生成模型及版本 | 待确认（提供模型无关通用中文/英文正向与负面提示词） |
| 当前状态 | 仅完成提示词文件，音频待生成 |

### 路径规则与交付路径

| 路径类别 | 路径值 | 状态 |
| --- | --- | --- |
| 1. 提示词 Markdown 完整保存路径 | `D:\Code\project\windbreath_village\docs\audio_prompts\sfx_craft_wonder_chord_oneshot_main_v02_prompt.md` | 已写入（只读输入，严禁覆盖） |
| 2. 原始高质量音频完整输出路径 | `D:\Code\project\windbreath_village\assets\audio\source\sfx_craft_wonder_chord_oneshot_main_v02.wav` | 计划输出（未生成） |
| 3. 游戏运行时音频输出路径 | `D:\Code\project\windbreath_village\assets\audio\sfx\sfx_craft_wonder_chord_oneshot_main_v02.ogg` | 计划输出（未生成） |
| 4. 可选分轨 / 短版本 / 参考音频 / 后期工程路径 | `无` | 无 |
| 5. 项目内相对路径 / 引擎资源导入路径 | `assets/audio/sfx/sfx_craft_wonder_chord_oneshot_main_v02.ogg`（`res://assets/audio/sfx/sfx_craft_wonder_chord_oneshot_main_v02.ogg`）（兼容映射现有代码键 `sfx_craft_wonder`，交付核验通过后自动由 `AudioManager.gd` 的 `SFX_ASSET_MAP` 启用） | 计划导入路径 |
| 6. 下游音频生成回执/交付报告路径（严禁覆盖第 1 项） | `D:\Code\project\windbreath_village\docs\audio_prompts\receipts\sfx_craft_wonder_chord_oneshot_main_v02_delivery_report.md` | 待音频生成 Agent 新建（禁止覆盖 `*_prompt.md`） |

## 2. 音乐音频需求介绍

- **使用场景**：玩家在风物工坊成功建造任意一座地标奇观
- **叙事背景**：温暖疗愈系手绘田园六边形小村（《风息村落物语》），与已入库的 `bgm_village_pastoral_loop_main_v02.ogg`（80s / 72 BPM / F 大调 / `-17.8 LUFS` / 质心 ~520 Hz）、`amb_village_brook_wind_loop_v02.ogg`（`-29.2 LUFS`）及 `amb_village_rain_breeze_loop_v02.ogg`（`-29.6 LUFS`）共同构建和谐统一的原声声景。
- **玩家正在做什么**：珍贵的木质地标在村落中心缓缓落成
- **需要传达的情绪**：丰润、温厚、充满成就感却不喧闹
- **音频承担的功能**：明显区别于普通地块落子与普通协同，标志村落标志性建筑落成
- **开始、结束与切换条件**：单次触发，自然与 F 大调 BGM 融合
- **对白与音效共存要求**：保持温暖室内乐质地，禁用夸张史诗铜管压过宁静画风

## 3. 生成风格

- **音乐类型与子类型**：Cozy Acoustic Chamber Landmark Sting（田园原木落座 + 竖琴弦乐温暖和弦）
- **情绪关键词**：温厚（Rich）、安心成就（Fulfilling）、古朴（Handcrafted）、明亮柔和（Luminous-Soft）
- **时代或文化背景**：手作木构建筑落成与东方田园室内乐
- **配器 / 音色构成**：沉稳温和的大木梁轻落垫音起头，紧接着展开温暖宽厚的 Fmaj9 原声竖琴滚奏与柔弱大提琴/木琴泛音叠加，并缀一两声遥远风铃轻光
- **节奏特点**：扎实起音后如晨光般舒缓绽放
- **旋律与和声特征**：Fmaj9 开放温柔和弦（F-C-G-A-E 的温暖竖琴滚奏）
- **混音质感与制作方向**：宽敞自然温暖木厅堂混响（RT60 约 1.2s），低频饱满干净
- **参考特征（仅作抽象特征说明）**：抽象特征参考：宁静山村木造茶寮落成时阳光洒满屋檐的温暖和声；严禁复刻或高度模仿任何受版权保护曲目或标志性商业游戏音效。

## 4. 可量化音乐参数

| 参数 | 规格 | 说明 |
| --- | --- | --- |
| BPM / BPM 范围 | `自由呼吸感` | 与资产类型匹配的节奏定位 |
| 拍号 | `4/4` | 乐句节奏基准 |
| 调性 / 调式 | `F Major（同 BGM_v02）` | 若涉及固定音高，统一对齐主配乐 `F Major` |
| 速度变化 | `自然轻微舒展` | — |
| 目标时长及允许误差 | `1.6–2.2 秒（允许误差 ±0.2 s）` | 指后期修整裁切后的最终交付标准 |

> **参数达标策略**：表中时长、响度、频谱及接缝指标均指**经过后期处理后的最终交付标准**。请先使用**文字转音频**功能生成高音质原始素材（必要时可生成多组候选择优），再在后期通过裁切、微调、EQ、过零淡入淡出、循环拼接与归一化达标，切勿因追求精确数值而弃用文字转音频功能。

## 5. 结构与情绪曲线

- `0–150 ms`：厚实温暖的榫卯木构安稳落座声。
- `150–900 ms`：丰润舒缓的 Fmaj9 原声竖琴滚奏与轻柔大提琴铺底。
- `900–2000 ms`：细微风铃暖光与室内乐自然余韵悠长消散。

## 6. 人声与歌词

- **人声策略**：纯拟音/器乐音效（无任何人声）
- **强制约束**：**不得出现人声、念白、合唱或含歌词的声音**。

## 7. 循环与交互音乐要求

- **播放模式**：带尾音单次播放（`tail`）
- **循环设计要求**：完整保留尾音残响，绝不硬切。
- **自适应与交互要求**：单一静态触发版本，无交互分层变体；可安全在 `AudioManager` 8 路 SFX 池内并发触发。

## 8. 完整生成提示词

### 中文完整正向提示词（可直接提交）

```text
一段温厚而充满田园成就感的风物地标落成音效（F 大调）：以一声稳重温润的大木榫落座声开场，随后如阳光洒满屋檐般展开宽厚柔和的原声竖琴 Fmaj9 滚奏和弦，底层由温暖的弱奏大提琴托起，末梢点缀一两声极轻的细铜/玻璃风铃微光，约 1.9 秒自然优雅衰减。纯原声室内乐质感，不得出现人声、念白、合唱或含歌词的声音。
```

### 英文版 generation_prompt（适用于英文优先或未指定模型）

```text
A rich, warm, fulfilling acoustic landmark-crafted sting in F major: begins with a gentle solid timber-joint settling thud, blooming immediately into a lush soft acoustic harp Fmaj9 rolled chord underpinned by warm mellow cello pad and topped with one subtle airy windchime shimmer, evoking a handcrafted wooden teahouse or watermill completing in golden sunlight, natural chamber hall decay fading cleanly over 1.9 seconds, no brass fanfare, no synth, no vocals, no spoken word, no choir, no lyrics.
```

## 9. 负面提示词与禁止事项

- **排除声音与元素与技术缺陷**：人声、合唱、史诗铜管军号、现代鼓组、重低音冲击波、电子合成垫、失真爆音、底噪。
- **冲突检查声明**：已核对第 8 节正/英文提示词与本节排除项、第 4 节量化参数及第 6 节无声乐约束完全一致，无内在矛盾。

## 10. 技术交付规格

| 规格项 | 源文件（Master） | 运行时文件（Runtime） |
| --- | --- | --- |
| 文件格式 | `WAV (PCM)` | `OGG Vorbis` |
| 采样率 | `48000 Hz` | `48000 Hz` |
| 位深 / 比特率 | `24-bit` | `160 kbps VBR` |
| 声道 | `Stereo` | `Stereo` |
| 响度与峰值规范 | Peak `<= -1.5 dBTP` | 同左（适配 `AudioManager` 总线） |
| 首尾静默与淡入淡出 | 前导静音 `< 3 ms`，尾部自然衰减并保留轻柔淡出 | 同左 |
| 循环点精度 | 单次触发零多余前导静音（< 3 ms），尾部自然衰减并做温和过零微淡出避免硬切 | 引擎内无缝播放验证 |

### 后期处理要求（优先使用文字转音频生成素材，再进行后期修改、调整、裁切）

> **混合制作要求（重要）**：请优先调用文字转音频/音乐模型产出真实自然的高品质原始素材（可生成略长片段或多抽样择优），再执行以下后期修改、调整与裁切流程，以同时满足极佳音质与游戏工程规格；**不得**因模型裸输出难以一步保证下列指标而跳过文字转音频、改用纯代码合成替代交付。

1. **选段、裁切与结构修整（Select & Trim）**：从文字转音频原始输出中筛选音色最自然、无杂音或伪影的片段；切除多余前导静音与尾部废音，精确裁切至第 4 节目标时长区间并做极微淡入淡出（避免咔哒爆音）。
2. **频段净化与微调（Modify & Adjust）**：用温和 EQ 切净不需要的低频轰鸣与刺耳高频毛刺；若全长 FFT 检出微弱 `50 Hz` 倍频神经网络声码器梳状谐波，实施超窄带陷波净化（参考 `v02` 环境音经验将 `comb%` 降至 `< 0.5%`）。
3. **接缝与衰减处理（Loop / Tail Engineering）**：完整保留自然物理/乐器衰减尾音并做 10ms 末梢零交叉柔淡，防止尾端阶跃爆音。
4. **母带标准化与运行时转码（Master & Runtime）**：导出为 `48000 Hz / 24-bit WAV` 源文件，使用 `ebur128` 实测响度与 True Peak 达标后转码为运行时 `.ogg`（切勿修改 `.gdignore` 隔离规则，确保 24-bit `.wav` 留于 `assets/audio/source/`）。

## 11. 交付物与变体

| 序号 | 交付物角色 | 目标文件名 | 目标路径 | 状态 |
| --- | --- | --- | --- | --- |
| 1 | 原始高质量母带 | `sfx_craft_wonder_chord_oneshot_main_v02.wav` | `D:\Code\project\windbreath_village\assets\audio\source\sfx_craft_wonder_chord_oneshot_main_v02.wav` | 待生成 |
| 2 | 游戏运行时文件 | `sfx_craft_wonder_chord_oneshot_main_v02.ogg` | `D:\Code\project\windbreath_village\assets\audio\sfx\sfx_craft_wonder_chord_oneshot_main_v02.ogg` | 待生成与转码 |
| 3 | 下游音频生成回执报告（独立新建） | `sfx_craft_wonder_chord_oneshot_main_v02_delivery_report.md` | `D:\Code\project\windbreath_village\docs\audio_prompts\receipts\sfx_craft_wonder_chord_oneshot_main_v02_delivery_report.md` | 待音频生成 Agent 新建（禁止覆盖提示词文件） |

## 12. 验收标准

### 自动检查

- [ ] 文件名严格为小写 ASCII 字母、数字与下划线，主文件名与提示词文档一致
- [ ] 源文件与运行时文件均存在、非空且未损坏
- [ ] 格式、采样率、位深、声道数符合第 10 节规格
- [ ] 实际时长在目标时长允许误差范围内
- [ ] 峰值电平未超标（无 0 dBFS 削波），响度符合第 10 节规范
- [ ] 无非预期前导/尾部长时间纯静音

### 人工听审

- [ ] 风格、音色质感与情绪符合《风息村落物语》治愈系手绘田园定位
- [ ] 与 `bgm_village_pastoral_loop_main_v02.ogg` 及 `v02` 环境音并轨播放时和谐融洽、无掩蔽与刺耳高频
- [ ] 优先采用文字转音频功能生成原始素材并经后期修整，整体音色自然度显著优于纯代码/振荡器合成（如确因环境限制降级为程序化占位音，已在独立回执中明确标注）
- [ ] 全程无 AI 伪影、金属谐振、收音机盲音底噪或尾端硬切咔哒声

## 13. 假设与待确认事项

- **项目缺失信息**：下游外部音频生成 Agent 具体使用的模型名称/版本尚未指定，因此本文提供通用中英文提示词。
- **采用的保守默认值**：统一采用 `48000 Hz / 24-bit WAV` 母带与 Godot `OGG Vorbis` 运行时；纯环境音/拟音默认无人声；固定音高音效统一对齐当前 BGM 的 `F Major` 调性。
- **目标模型能力限制与生成策略**：优先调用文字转音频/音乐模型生成高质感原始素材；若单次生成长度或精度受限（如 SFX 过长或环境音无法一步循环），须通过“生成略长素材或多抽样择优 + 后期修改、调整、裁切”解决，不得借此退回纯代码合成。
- **后期修改、调整与裁切依赖**：选段裁切、EQ 净化、50 Hz 谐波检查与窄带修平、Tail Wrap / 过零平滑、`ebur128` 响度归一与 OGG 转码须由后期工具/脚本完成并写入独立回执。
- **商用授权与许可确认**：交付前需确认所选生成模型账号套餐的商用授权条款与版权归属。
