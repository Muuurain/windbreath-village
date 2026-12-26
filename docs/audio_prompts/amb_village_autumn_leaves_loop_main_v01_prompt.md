# 音频生成提示词：amb_village_autumn_leaves_loop_main_v01

> **文档性质与防覆盖声明（致下游音频生成 Agent）**：本文件由 `audio-prompt-spec` 规范生成，是**只读输入提示词与制作规格文档**。**音频尚未生成**，文中目标音频路径均为计划输出路径。
> **严禁修改或覆盖本文件**：你在完成音频生成后输出交付报告或回执时，**绝对不要修改、追加或覆盖本提示词文件（`amb_village_autumn_leaves_loop_main_v01_prompt.md`）**；请**新建一份独立的交付回执文件**（`D:\Code\project\windbreath_village\docs\audio_prompts\receipts\amb_village_autumn_leaves_loop_main_v01_delivery_report.md`）记录实际生成的音频路径、参数校验结果与后期处理事项。
> **生成路线与音质优先级要求（非常重要）**：为获得更真实自然的音色质感与更好的整体音频效果，**请优先使用文字转音频（Text-to-Audio / 文字转音乐）功能生成原始高质量音频素材，并在后期通过 DAW、FFmpeg 或音频处理脚本对生成结果进行修改、调整、裁切、循环接缝处理与响度/格式标准化**（详见第 10 节“后期处理要求”）。**严禁**仅因文字转音频模型的裸输出难以一步保证精确时长、严格恒速或采样级无缝循环，就跳过文字转音频功能而直接改用纯代码合成（如 `numpy` 振荡器/加性合成从零捏造声音）替代正式交付。仅当当前环境确实不具备可用文字转音频能力或接口受限失败时，才可生成明确标注为“程序化临时占位音”的替代音频，并在独立交付回执中如实说明原因。

## 1. 资产元信息

### 基本信息

| 字段 | 内容 |
| --- | --- |
| 项目名称 | 风息村落物语 (Windbreath Village) |
| asset_id | `AUD_AMB_AUTUMN_LEAVES_01` |
| 主文件名 | `amb_village_autumn_leaves_loop_main_v01` |
| 资产类型 | `amb` |
| 用途 | 秋季专属自然立体声环境音底床（与春/夏季 `amb_village_brook_wind_loop_v02` 交叉淡化轮换） |
| 优先级 | `P1` |
| 提示词版本 | `v01` |
| 目标生成模型及版本 | 待确认（提供模型无关通用中文/英文正向与负面提示词） |
| 当前状态 | 仅完成提示词文件，音频待生成 |

### 路径规则与交付路径

| 路径类别 | 路径值 | 状态 |
| --- | --- | --- |
| 1. 提示词 Markdown 完整保存路径 | `D:\Code\project\windbreath_village\docs\audio_prompts\amb_village_autumn_leaves_loop_main_v01_prompt.md` | 已写入（只读输入，严禁覆盖） |
| 2. 原始高质量音频完整输出路径 | `D:\Code\project\windbreath_village\assets\audio\source\amb_village_autumn_leaves_loop_main_v01.wav` | 计划输出（未生成） |
| 3. 游戏运行时音频输出路径 | `D:\Code\project\windbreath_village\assets\audio\bgm\amb_village_autumn_leaves_loop_main_v01.ogg` | 计划输出（未生成） |
| 4. 可选分轨 / 短版本 / 参考音频 / 后期工程路径 | `无` | 无 |
| 5. 项目内相对路径 / 引擎资源导入路径 | `assets/audio/bgm/amb_village_autumn_leaves_loop_main_v01.ogg`（`res://assets/audio/bgm/amb_village_autumn_leaves_loop_main_v01.ogg`）（对应季节键 `amb_autumn`，交付核验通过后由 `AudioManager.gd` 动态交叉淡化加载） | 计划导入路径 |
| 6. 下游音频生成回执/交付报告路径（严禁覆盖第 1 项） | `D:\Code\project\windbreath_village\docs\audio_prompts\receipts\amb_village_autumn_leaves_loop_main_v01_delivery_report.md` | 待音频生成 Agent 新建（禁止覆盖 `*_prompt.md`） |

## 2. 音乐音频需求介绍

- **使用场景**：切换至「秋枫」季节时的村庄常驻环境声景
- **叙事背景**：温暖疗愈系手绘田园六边形小村（《风息村落物语》），与已入库的 `bgm_village_pastoral_loop_main_v02.ogg`（80s / 72 BPM / F 大调 / `-17.8 LUFS` / 质心 ~520 Hz）、`amb_village_brook_wind_loop_v02.ogg`（`-29.2 LUFS`）及 `amb_village_rain_breeze_loop_v02.ogg`（`-29.6 LUFS`）共同构建和谐统一的原声声景。
- **玩家正在做什么**：玩家在金黄秋风落叶飘舞的村落里建造或赏景
- **需要传达的情绪**：干爽、金黄暖秋、宁静辽远、安适
- **音频承担的功能**：与 `BGM_v02` 和可选细雨轨共同构成四季可辨的声景伴侣
- **开始、结束与切换条件**：由 `AudioManager` 在季节切换时与溪流轨执行 1.5–2.0 s 等功率交叉淡化，无缝循环
- **对白与音效共存要求**：沿用 `v02` 环境音严格共存标准：集成响度 **`-29.0 ± 1.0 LUFS`**，低切净空避让吉他大提琴（`0–160 Hz <= 5%`、`160–350 Hz <= 25%`），绝不产生收音机电流嘶声或 `50 Hz` 网格谐波

## 3. 生成风格

- **音乐类型与子类型**：Clean High-Clarity Natural Autumn Breeze & Crisp Dry Leaves Foley（清透自然秋风与干爽落叶微响立体声拟音）
- **情绪关键词**：金秋（Golden-Autumn）、干爽（Crisp-Warm）、松弛（Relaxed）、通透（Airy）、安静谦让（Gentle Backing）
- **时代或文化背景**：东方山村枫林茶园秋日午后户外实录质感
- **配器 / 音色构成**：主力为轻柔舒缓的秋日微风穿过竹林与枫叶间并夹杂稀疏零星的干爽落叶轻擦地面声，底端可融极轻微远离的浅溪清流气息（约 20%）保持村落空间连续性，严禁大风呼啸、鸟鸦聒噪、蟋蟀刺鸣或任何低频风噪轰鸣
- **节奏特点**：自然随机无节拍分布，任意 10 秒分段能量波动 `<= 2.0 dB`
- **旋律与和声特征**：无固定音高（严禁任何超越局部频段中位数 `+12 dB` 的窄带啸叫或 `50 Hz` 倍频声码器谐波）
- **混音质感与制作方向**：真立体声宽广自然声场（相关系数 `0.25–0.72`），频谱质心目标 `700–1350 Hz`，`500–3500 Hz >= 60%`，`>4500 Hz <= 3.5%` 防沙刺电流感
- **参考特征（仅作抽象特征说明）**：抽象特征参考：晴朗秋日午后站在安静枫树林茶园旁听微风拂叶的温暖干净实地录音；严禁复刻或高度模仿任何受版权保护曲目或标志性商业游戏音效。

## 4. 可量化音乐参数

| 参数 | 规格 | 说明 |
| --- | --- | --- |
| BPM / BPM 范围 | `不适用（非节拍自然环境音床）` | 与资产类型匹配的节奏定位 |
| 拍号 | `不适用` | 非节拍类自然声景/单发拟音 |
| 调性 / 调式 | `不适用（无固定音高自然声景）` | 若涉及固定音高，统一对齐主配乐 `F Major` |
| 速度变化 | `不适用` | — |
| 目标时长及允许误差 | `60.000 秒（±0.1 s，与 `bgm_v02` 80s 错开循环周期）` | 指后期修整裁切后的最终交付标准 |

> **参数达标策略**：表中时长、响度、频谱及接缝指标均指**经过后期处理后的最终交付标准**。请先使用**文字转音频**功能生成高音质原始素材（必要时可生成多组候选择优），再在后期通过裁切、微调、EQ、过零淡入淡出、循环拼接与归一化达标，切勿因追求精确数值而弃用文字转音频功能。

## 5. 结构与情绪曲线

- `0–20 秒`：平稳展开清透干爽的枫林秋风与偶发柔软落叶微擦地面声，远景浅水气息极轻微铺衬。
- `20–40 秒`：自然微风呼吸流淌，零星干燥叶声点缀左右声场，`10s` 分段能量极差 `<= 2.0 dB`。
- `40–60 秒`：无缝延续前段声场密度，尾端多留 `2.0 s` 等功率回绕叠加至第 0 秒并做 `5 ms` 过零平滑。

## 6. 人声与歌词

- **人声策略**：纯自然环境音（无任何人声）
- **强制约束**：**不得出现人声、念白、合唱或含歌词的声音**。

## 7. 循环与交互音乐要求

- **播放模式**：无缝循环（`loop`）
- **循环设计要求**：2.0 秒等功率交叉淡化回绕至精确 `60.000 s` + 首尾 `5 ms` 过零平滑；头尾 `500 ms` RMS 差 `<= 1.0 dB`，`seam_jump <= 0.002`。
- **自适应与交互要求**：由 `AudioManager.gd` 在四季切换时与 `amb_village_brook_wind_loop_v02.ogg` 执行 1.5–2.0s 交叉淡化共存；独立于 BGM 80s 循环周期（本曲 60.000s）以避免听觉重拍耦合。

## 8. 完整生成提示词

### 中文完整正向提示词（可直接提交）

```text
一段极其清透自然、适合长期循环陪伴的治愈系山村秋日环境音底床（60 秒真立体声无缝循环）：阳光和煦的秋日午后，干爽温柔的微风缓缓拂过枫树林与竹梢，夹杂稀疏轻柔的干燥落叶轻擦石板地声，远方隐约伴有一丝清浅柔和的溪流空气感以维持村庄连续性。必须干净透亮无浑浊低频风吼（0–160 Hz 极少），高频温润柔和绝无收音机电流嘶声、虫鸣尖叫或 AI 50 Hz 网格啸叫，动态均匀稳定，总体极轻柔安静（-29 LUFS 目标），能完美衬托温暖原声室内乐。纯自然环境音，不得出现人声、念白、合唱或含歌词的声音。
```

### 英文版 generation_prompt（适用于英文优先或未指定模型）

```text
A pristine, airy, natural 60-second seamless stereo autumn village ambient soundbed: gentle dry sunlit autumn breeze softly rustling through maple and bamboo foliage with sparse delicate dry leaves brushing lightly across garden paths, and a very faint distant shallow brook whisper for continuity. Crisp and clear midrange around 700-1350 Hz with clean low-end high-pass (no wind rumble, no low boom under 350 Hz) and smooth softened highs (no harsh static hiss, no radio noise, no cicadas, no bird calls, no 50 Hz vocoder hum). Even steady dynamics suitable for quiet looping at -29 LUFS underneath gentle acoustic chamber music. Pure natural field-recording foley only, no vocals, no spoken word, no choir, no lyrics.
```

## 9. 负面提示词与禁止事项

- **排除声音与元素与技术缺陷**：人声、念白、合唱、音乐乐器、风铃、低频风吼轰鸣、麦克风扑风爆音、狂风呼啸、尖锐虫鸣蝉叫、鸟叫、收音机白噪电流声、50 Hz 网格声码器谐波、明显循环起伏、爆音削波。
- **冲突检查声明**：已核对第 8 节正/英文提示词与本节排除项、第 4 节量化参数及第 6 节无声乐约束完全一致，无内在矛盾。

## 10. 技术交付规格

| 规格项 | 源文件（Master） | 运行时文件（Runtime） |
| --- | --- | --- |
| 文件格式 | `WAV (PCM)` | `OGG Vorbis` |
| 采样率 | `48000 Hz` | `48000 Hz` |
| 位深 / 比特率 | `24-bit` | `160 kbps VBR` |
| 声道 | `Stereo` | `Stereo` |
| 响度与峰值规范 | Integrated **`-29.0 ± 1.0 LUFS`**，True Peak `<= -6.0 dBTP`，`LRA <= 3.0 LU` | 同左（适配 `AudioManager` 总线） |
| 首尾静默与淡入淡出 | 首尾零额外静默（`< 20 ms`） | 同左 |
| 循环点精度 | 2.0s 等功率尾音回绕 + 5ms 过零平滑，采样跳转 <= 0.002，头尾 500ms RMS 差 <= 1.0 dB | 引擎内无缝播放验证 |

### 后期处理要求（优先使用文字转音频生成素材，再进行后期修改、调整、裁切）

> **混合制作要求（重要）**：请优先调用文字转音频/音乐模型产出真实自然的高品质原始素材（可生成略长片段或多抽样择优），再执行以下后期修改、调整与裁切流程，以同时满足极佳音质与游戏工程规格；**不得**因模型裸输出难以一步保证下列指标而跳过文字转音频、改用纯代码合成替代交付。

1. **选段、裁切与结构修整（Select & Trim）**：从文字转音频原始输出中筛选音色最自然、无杂音或伪影的片段；切除多余前导静音与尾部废音，精确裁切至第 4 节目标时长区间并做极微淡入淡出（避免咔哒爆音）。
2. **频段净化与微调（Modify & Adjust）**：用温和 EQ 切净不需要的低频轰鸣与刺耳高频毛刺；若全长 FFT 检出微弱 `50 Hz` 倍频神经网络声码器梳状谐波，实施超窄带陷波净化（参考 `v02` 环境音经验将 `comb%` 降至 `< 0.5%`）。
3. **接缝与衰减处理（Loop / Tail Engineering）**：对 `amb` 执行 2.0s 等功率尾音回绕（Tail Wrap）与首尾 5ms 过零点平滑裁剪，确保头尾 `500 ms` RMS 差 `<= 1.0 dB`、`seam_jump <= 0.002`。
4. **母带标准化与运行时转码（Master & Runtime）**：导出为 `48000 Hz / 24-bit WAV` 源文件，使用 `ebur128` 实测响度与 True Peak 达标后转码为运行时 `.ogg`（切勿修改 `.gdignore` 隔离规则，确保 24-bit `.wav` 留于 `assets/audio/source/`）。

## 11. 交付物与变体

| 序号 | 交付物角色 | 目标文件名 | 目标路径 | 状态 |
| --- | --- | --- | --- | --- |
| 1 | 原始高质量母带 | `amb_village_autumn_leaves_loop_main_v01.wav` | `D:\Code\project\windbreath_village\assets\audio\source\amb_village_autumn_leaves_loop_main_v01.wav` | 待生成 |
| 2 | 游戏运行时文件 | `amb_village_autumn_leaves_loop_main_v01.ogg` | `D:\Code\project\windbreath_village\assets\audio\bgm\amb_village_autumn_leaves_loop_main_v01.ogg` | 待生成与转码 |
| 3 | 下游音频生成回执报告（独立新建） | `amb_village_autumn_leaves_loop_main_v01_delivery_report.md` | `D:\Code\project\windbreath_village\docs\audio_prompts\receipts\amb_village_autumn_leaves_loop_main_v01_delivery_report.md` | 待音频生成 Agent 新建（禁止覆盖提示词文件） |

## 12. 验收标准

### 自动检查

- [ ] 文件名严格为小写 ASCII 字母、数字与下划线，主文件名与提示词文档一致
- [ ] 源文件与运行时文件均存在、非空且未损坏
- [ ] 格式、采样率、位深、声道数符合第 10 节规格
- [ ] 实际时长在目标时长允许误差范围内
- [ ] 峰值电平未超标（无 0 dBFS 削波），响度符合第 10 节规范
- [ ] 无非预期前导/尾部长时间纯静音；`10s` 分段能量极差 `<= 2.0 dB`，`comb% < 0.5%`，头尾 `500ms` RMS 差 `<= 1.0 dB`

### 人工听审

- [ ] 风格、音色质感与情绪符合《风息村落物语》治愈系手绘田园定位
- [ ] 与 `bgm_village_pastoral_loop_main_v02.ogg` 及 `v02` 环境音并轨播放时和谐融洽、无掩蔽与刺耳高频
- [ ] 优先采用文字转音频功能生成原始素材并经后期修整，整体音色自然度显著优于纯代码/振荡器合成（如确因环境限制降级为程序化占位音，已在独立回执中明确标注）
- [ ] 全程无 AI 伪影、金属谐振、收音机盲音底噪或循环接缝跳变

## 13. 假设与待确认事项

- **项目缺失信息**：下游外部音频生成 Agent 具体使用的模型名称/版本尚未指定，因此本文提供通用中英文提示词。
- **采用的保守默认值**：统一采用 `48000 Hz / 24-bit WAV` 母带与 Godot `OGG Vorbis` 运行时；纯环境音/拟音默认无人声；固定音高音效统一对齐当前 BGM 的 `F Major` 调性。
- **目标模型能力限制与生成策略**：优先调用文字转音频/音乐模型生成高质感原始素材；若单次生成长度或精度受限（如 SFX 过长或环境音无法一步循环），须通过“生成略长素材或多抽样择优 + 后期修改、调整、裁切”解决，不得借此退回纯代码合成。
- **后期修改、调整与裁切依赖**：选段裁切、EQ 净化、50 Hz 谐波检查与窄带修平、Tail Wrap / 过零平滑、`ebur128` 响度归一与 OGG 转码须由后期工具/脚本完成并写入独立回执。
- **商用授权与许可确认**：交付前需确认所选生成模型账号套餐的商用授权条款与版权归属。
