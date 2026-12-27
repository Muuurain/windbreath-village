# 交付回执（Delivery Report）— `amb_village_autumn_leaves_loop_main_v01`

> **文件性质**：本文件是交付《风息村落物语》音频资产后的**独立结果回执与实测记录**，供审核 Agent 独立复核。
> 本文件**不是**音频生成规格；对应只读规格文档见 `docs/audio_prompts/amb_village_autumn_leaves_loop_main_v01_prompt.md`（下称“规格文档”）。
> 规格文档全程只读，未做任何修改、追加或覆盖；本回执的实测数据**未回填**到任何 `*_prompt.md`。

| 字段 | 内容 |
| --- | --- |
| 项目 | 风息村落物语（Windbreath Village），Godot 4.7.2（`Godot_v4.7.2-stable_mono_win64`，`--version` → `4.7.2.stable.mono.official.ed1daf0bf`） |
| asset_id | `AUD_AMB_AUTUMN_LEAVES_01` |
| 资产类型 | AMB（环境循环；运行时 `assets/audio/bgm/`，`loop=true`） |
| 对应规格 | `docs/audio_prompts/amb_village_autumn_leaves_loop_main_v01_prompt.md`（只读；SHA256 见第五节） |
| 回执生成时间 | 2026-12-27（Asia/Shanghai） |
| 采用 TTA 素材 | `en01` — https://aka.doubaocdn.com/s/lYEBhd0z1r（`tta_raw/amb_village_autumn_leaves_loop_main_v01__en01.wav`；md5 `742b7284f6d342d20842d26d39517424`；59.4000 s；44.1 kHz / 2ch / 16-bit pcm_s16le；10,499,700 B） |
| 生成工具 / 模型 | **`text_to_audio_plus`**（经 `execute_defer_tool` 调用，入参仅 1 个 `prompt` 文本字段；本批 16 个资产共登记 74 条候选，74/74 下载成功）。**模型名称 / 版本：不可考（未知）**——该工具仅返回音频短链 `https://aka.doubaocdn.com/s/<id>`，**未回传模型名称、版本号或模型 ID**，故不做任何臆测；规格文档第 1 节亦将目标生成模型标为“待确认”。 |
| TTA 候选数 | 本资产共生成 **7** 个候选（成功下载 7 个，全部 44.1 kHz / 16-bit / 立体声 PCM），采用其中 **1** 个；完整候选清单见附录 |
| 资产名称（中文） | 秋日村落落叶沙沙环境循环（v01） |
| 母带状态 | 已生成并实测；硬指标自动核对见第二节；**人工听审待完成** |
| 运行时接入 | `AudioManager.gd` 的 `SEASON_AMBIENT_MAP` 已存在本 OGG 文件名引用（本轮未修改该文件）；旧环境音保留未删 |

## 一、交付物清单

| # | 角色 | 文件路径（相对工程根） | 格式 / 参数 | 大小 | MD5 | 状态 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 母带源文件（本地隔离，不打包） | `assets/audio/source/amb_village_autumn_leaves_loop_main_v01.wav` | PCM `pcm_s24le` / 48000 Hz / 立体声 / 24-bit / 60.000 s（2,880,000 样点） | 17,280,102 B | `4ee944836bc1bcea28de4d7ff72bdf25` | 已生成 |
| 2 | 运行时音频（游戏加载） | `assets/audio/bgm/amb_village_autumn_leaves_loop_main_v01.ogg` | OGG Vorbis / 48000 Hz / 立体声 / 160 kbps VBR（`stream_rate=160000` bps；容器平均 `95571` bps）/ 60.000 s | 716,787 B | `d064a043b7f6bc557fb3ff746e690391` | 已生成并转码 |
| 3 | Godot 导入配置 | `assets/audio/bgm/amb_village_autumn_leaves_loop_main_v01.ogg.import` | `loop=true`；`loop_offset=0`、`bpm=0`、`beat_count=0`、`bar_beats=4`；`uid=uid://cebucjtwtuheb`；导入产物 `res://.godot/imported/amb_village_autumn_leaves_loop_main_v01.ogg-0b52abaa11c7eb386712e333b85850b3.oggvorbisstr` | 489 B | import 文件 MD5 `f07741e14b55d0d2545abc22b3dc21cf` | 已生成并二次导入 |
| 4 | 本回执 | `docs/audio_prompts/receipts/amb_village_autumn_leaves_loop_main_v01_delivery_report.md` | Markdown | — | — | 已写入 |

> 母带 WAV 位于 `source/`（含 `.gdignore`），按规格与运行时隔离，不进入导出包体（核验见第五节）。

## 二、硬指标实测对照（自动检查）

测量对象为最终落盘母带 WAV；同源 160 kbps OGG 另测一列。STFT 为主口径（WIN=4096 Hann，HOP=2048），口径见第七节。

| # | 规格要求 | 母带 WAV 实测 | OGG 解码实测 | 判定 |
| --- | --- | --- | --- | --- |
| 1 | 命名 `amb_village_autumn_leaves_loop_main_v01` 符合 `[a-z0-9_]` | 一致 | 一致 | ✅ PASS |
| 2 | WAV 48000 Hz / 24-bit / Stereo；OGG 48000 Hz / Stereo / 160 kbps VBR | `pcm_s24le` / 48000 Hz / 24-bit / 2ch | `vorbis` / 48000 Hz / 2ch / stream 160000 bps | ✅ PASS |
| 3 | 时长 `60.000 s ± 0.1 s` | **60.000000 s**（2,880,000 样点） | 60.000000 s（2,880,000 样点） | ✅ PASS |
| 4 | True Peak ≤ `−6.0 dBTP` | **−6.8 dBTP**（sample peak −6.90 dBFS） | **−7.1 dBTP**（sample peak −7.14 dBFS） | ✅ PASS |
| 5 | 集成响度 `−29.0 ± 1.0 LUFS` | **−29.0 LUFS** | −29.3 LUFS（Δ −0.3 LU，有损编码漂移） | ✅ PASS |
| 6 | 响度范围 `LRA ≤ 3.0 LU` | **0.9 LU** | 0.9 LU | ✅ PASS |
| 7 | 立体声相关系数 `0.25–0.72` | **0.3207** | 0.3073 | ✅ PASS |
| 8 | 每 10 s 分段 RMS 极差 `≤ 2.0 dB` | **0.19 dB** | 0.17 dB | ✅ PASS |
| 9 | `0–160 Hz ≤ 5%` | **0.003%** | 0.003% | ✅ PASS |
| 10 | `160–350 Hz ≤ 25%` | **1.795%** | 1.933% | ✅ PASS |
| 11 | `500–3500 Hz ≥ 60%` | **94.708%** | 94.376% | ✅ PASS |
| 12 | `> 4500 Hz ≤ 3.5%` | **0.002%** | 0.002% | ✅ PASS |
| 13 | 频谱质心 `700–1350 Hz` | **1299.5 Hz** | 1277.7 Hz | ✅ PASS（余量 50.5 Hz） |
| 14 | 梳状谐波 `comb% < 0.5%`（STFT 口径，50 Hz 倍频 119 点） | **0.00%**（0/119；worst +2.96 dB @1350 Hz） | 0.00%（worst +2.98 dB） | ✅ PASS |
| 15 | 窄带峰 SNR `≤ +12.0 dB`（STFT 口径） | **+3.80 dB** @ 4078.1 Hz | +3.80 dB @ 4078.1 Hz | ✅ PASS |
| 16 | 头尾 500 ms RMS 差 `≤ 1.0 dB` | head −34.80 / tail −34.32 → **Δ 0.48 dB** | 0.44 dB | ✅ PASS |
| 17 | 循环接缝 `seam_jump ≤ 0.002` | **0.000000**（mono）；chmax 0.000000 | 0.000081（mono）；chmax 0.000375 | ✅ PASS |
| 18 | 无超过 20 ms 头尾纯静音（阈值 1e-3） | 头 0.54 ms / 尾 0.54 ms | 头 0.54 ms / 尾 0.21 ms | ✅ PASS |
| 19 | 无 vocals | TTA prompt 显式 `no vocals / no spoken word / no choir / no lyrics`；纯自然声景；自动指标不可证 | 同左 | ☐ 人工听审项 |
| 20 | 母带隔离于 `source/`（`.gdignore`）且不进包 | 见第五节 | — | ✅ PASS |

### 2.1 频段能量明细（STFT WIN=4096 Hann，HOP=2048，平均功率谱，占全频段 0–24 kHz 能量比）

| 频段 | 母带 WAV | OGG 解码 | 规格门限 |
| --- | --- | --- | --- |
| `0–70 Hz` | 0.000% | 0.000% | — |
| `70–160 Hz` | 0.003% | 0.003% | — |
| **`<160 Hz`** | **0.003%** | 0.003% | ≤ 5% ✅ |
| **`160–350 Hz`** | **1.795%** | 1.933% | ≤ 25% ✅ |
| `350–500 Hz` | 3.297% | 3.498% | — |
| `500–2500 Hz` | 88.039% | 88.024% | —（合并门限 500–3500 见下） |
| `2500–3500 Hz` | 6.669% | 6.352% | — |
| **`500–3500 Hz`**（autumn 指标；winter 为附加参考） | **94.708%** | 94.376% | autumn ≥ 60% ✅；winter 无此门限（参考） |
| `3500–4000 Hz` | 0.173% | 0.166% | — |
| `4000–4500 Hz` | 0.022% | 0.021% | — |
| **`>4000 Hz`** | **0.024%** | 0.023% | —（用 >4500 ≤ 3.5%） |
| **`>4500 Hz`** | **0.002%** | 0.002% | ≤ 3.5% ✅ |
| `>6000 Hz` | 0.000% | 0.000% | — |
| **频谱质心（STFT）** | **1299.5 Hz** | 1277.7 Hz | 700–1350 Hz ✅（余量 50.5 Hz） |

其他实测（母带）：sample peak −6.90 dBFS，RMS −34.60 dBFS；每 10 s 分段 RMS（dBFS）：−34.51 / −34.62 / −34.56 / −34.67 / −34.51 / −34.70（极差 0.19 dB）；每 1 s 分段 RMS 极差 3.30 dB（仅参考）。
OGG 解码：RMS −34.94 dBFS；每 10 s 分段 RMS：−34.87 / −34.94 / −34.90 / −35.01 / −34.86 / −35.03（极差 0.17 dB）。

### 2.2 相对 TTA 原始素材的变化（简述）
- TTA 原始素材 `__en01.wav`（59.3997 s，44.1 kHz/16-bit/立体声，md5 `742b7284f6d342d20842d26d39517424`）存在 25 Hz 网格神经网络声码器梳状谐波与较强低频，经：裁去自带首尾淡入淡出 → 零相位 FFT EQ（18 锚点，削 160 Hz 以下、滚降 3.5 kHz 以上、微抬 650–1200 Hz）→ **25 Hz 网格超窄带梳状修复（238 条线）** → M/S 微调整 → WSOLA 延展 → Tail Wrap → 慢速包络 → −29.0 LUFS 归一 → 前瞻限幅 得到当前母带。最终：质心 1299.5 Hz（规格 700–1350）、500–3500 Hz 94.71%（≥60%）、<160 Hz 0.003%（≤5%）、comb 0.0%（<0.5%）。

## 三、反“电流 / 盲音”FFT 复检与 25 Hz 梳状谐波修复记录

### 3.1 背景：TTA 原始素材自带 25 Hz 网格梳状谐波（本轮新发现）

对两条 raw TTA 环境素材做全长单次 FFT 逐 bin 扫描时发现：背景噪声上叠有**集中在 `k × 25 Hz` 严格格点上的窄带线**（75–6000 Hz，k=3..240 共 238 条）——不仅含偶数 25 倍频（50 Hz 倍频），还含奇数倍频（如 425 / 625 / 1175 / 5750 Hz）。逐线剖析（`audio_work/analysis/line_profile.txt`、`line_coherence.txt`、`grille_detect.txt`）：每条线是**随机调幅的窄带过程**（55 s 单正弦相干拟合 0.0%，1 s 窗幅度 std 17–21%），Welch 2 s 谱线峰 +14~+18 dB、±1 Hz 处仍有 +8~+12 dB → **不能用稳态正弦相减，必须做窄带滤波替换**。这是**推断为** TTA 声码器（神经网络上采样/解码）的栅格状伪影，非录音环境本底。

**修复前（原始素材，48 kHz 解码后）实测**：

| 对象 | 25 Hz 格点线统计（238 条） |
| --- | --- |
| TTA raw `__en01.wav`（修复前） | 中位 excess **+5.72 dB**、P90 +10.76、max **+15.25 dB**、≥3 dB 线条数 **183/238**、±0.8 Hz 带内能量占总能量 **20.79%**；top：600.0 Hz(+15.2)、850.0 Hz(+15.1)、500.0 Hz(+14.9) |

### 3.2 修复方案（`build_amb.py::comb_repair`，零相位纯频谱重写）

- 作用位置：裁切 → 零相位 FFT EQ 之后、Mid/Side 与 WSOLA 之前（避免周期性陷波产生约 40 ms 的梳状回声染色）。
- 目标线：`fq = 25·k`，75–6000 Hz，k=3..240 共 **238 条**；FFT 长度 `nfft = 4,194,304`。
- 逐线处理：以该线两侧 `fq ± [3, 12] Hz` 频带的中位功率 / ln2 估计局部底噪**均值功率** `mean_p`；在核心带 `[fq − 1.75, fq + 1.75] Hz` 用同底噪水平的复高斯噪声 `Z` 替换；过渡带 `1.75 < |f − fq| ≤ 2.5 Hz` 用余弦权重 `w = 0.5·(1 + cos(π(d − core)/(half − core)))` 做幅度保持交叉淡化：`X' = w·Z + √(1 − w²)·X`。
- 立体声相关保持：双声道共享分量 `Z_shared` 与独立分量 `Z_ind` 按 `rho` 混合（`√rho·Z_shared + √(1 − rho)·Z_ind`），autumn `rho = 0.32`、winter `rho = 0.40`；随机种子 `seed = 20261227`。

### 3.3 修复前后 25 Hz 格点线统计（同一复测函数 `grid_line_stats`，MONO 全长单次 FFT）

| 阶段 | 中位 excess | P90 | max | ≥3 dB 线数 | 线能量占比 | top-3 |
| --- | --- | --- | --- | --- | --- | --- |
| 裁切后（trim 后） | 5.72 dB | 10.76 dB | 15.25 dB | 183/238 | 20.79% | 600.0 Hz(+15.2 dB)、850.0 Hz(+15.1 dB)、500.0 Hz(+14.9 dB) |
| FFT EQ 后（修复前） | 5.81 dB | 10.80 dB | 16.01 dB | 184/238 | 23.41% | 200.0 Hz(+16.0 dB)、600.0 Hz(+15.4 dB)、850.0 Hz(+15.1 dB) |
| 梳状修复后（M/S 前） | 0.01 dB | 1.37 dB | 4.24 dB | 1/238 | 4.40% | 225.0 Hz(+4.2 dB)、5925.0 Hz(+2.7 dB)、200.0 Hz(+2.5 dB) |
| **终版母带 WAV**（含 WSOLA / Tail Wrap / 包络 / 限幅后） | 1.42 dB | 2.94 dB | 5.02 dB | 22/238 | 5.89% | 4350.0 Hz(+5.0 dB)、475.0 Hz(+4.6 dB)、125.0 Hz(+4.6 dB) |
| **终版 OGG 解码** | 1.43 dB | 2.95 dB | 4.96 dB | 22/238 | 5.91% | 4350.0 Hz(+5.0 dB)、475.0 Hz(+4.6 dB)、325.0 Hz(+4.5 dB) |

解读（如实说明，不夸大）：
- **修复本身的效果**：在修复作用点（post-EQ 信号），中位 excess 由 +5.81 → +0.01 dB（autumn）/+5.36 → +0.20 dB（winter），≥3 dB 线条数 184 → 1 / 181 → 2，线能量占比 23.41% → 4.40% / 21.93% → 4.58%。
- **终版母带复测**：经过后续 WSOLA 时域延展、2 s Tail Wrap、慢包络与前瞻限幅后，238 条格点线的中位 excess 回升到 +1.42 dB（autumn）/+1.63 dB（winter）、max +5.02 / +4.86 dB、≥3 dB 线 22 / 25 条、线能量占比 5.89% / 6.40%。线能量占比与“238 条 ×1.6 Hz 带宽 ÷ 50–6000 Hz ≈ 6.4%”的带宽占比相当，即**残余能量与该带宽应占的纯噪声份额一致（没有可辨识的额外线功率）**；中位 +1.4~+1.6 dB 系该统计量（216-bin 带宽和 ÷ 邻域单 bin 中位数）对指数分布噪声的固有偏置，并非残余梳状线。
- **听审仍需确认**：上述结论基于功率统计，最终“无电流味/无金属音”的判断仍以人耳听审为准（第八节）。

### 3.4 窄带峰复检（STFT 平均谱口径，与 v02 回执 §七.7 一致）

口径：全长 STFT（WIN=4096 Hann，HOP=2048）平均功率谱；100–6000 Hz；每个候选峰以局部 ±120 Hz 邻域（剔除峰位 i−4…i+3 共 8 bin，与 `verify_amb.py::narrow_max` 完全一致）中位数作底噪；`SNR = 10·log10(P / P_median)`；硬门限 `≤ +12.0 dB`。

| 项目 | 母带 WAV | OGG 解码 |
| --- | --- | --- |
| 最高窄带峰 SNR | **+3.80 dB** @ 4078.1 Hz | +3.80 dB @ 4078.1 Hz |
| 阈值 / 判定 | ≤ +12.0 dB → ✅ PASS | ≤ +12.0 dB → ✅ PASS |
| 50 Hz 倍频 119 点命中（≥ +6 dB） | **0/119 = 0.00%**（worst +2.96 dB @1350.0 Hz） | 0/119 = 0.00%（worst +2.98 dB） |

**STFT 平均谱最强 8 个窄带峰（母带）**：

| 排名 | 频率 (Hz) | SNR (dB) |
| --- | --- | --- |
| 1 | 4078.1 | +3.80 |
| 2 | 4816.4 | +2.99 |
| 3 | 1347.7 | +2.88 |
| 4 | 714.8 | +2.74 |
| 5 | 4582.0 | +2.50 |
| 6 | 4359.4 | +2.44 |
| 7 | 4945.3 | +2.28 |
| 8 | 5085.9 | +2.25 |

**50 Hz 倍频 / 固定音高复检表（STFT 平均谱，SNR dB；母带 / OGG）**：

| 复检频点 (Hz) | 母带 SNR (dB) | OGG SNR (dB) | 备注 |
| --- | --- | --- | --- |
| 329.6 | +0.28 | +0.33 | 无固定音高杂峰 |
| 600.0 | −2.16 | −2.19 | 无固定音高杂峰 |
| 850.0 | −1.60 | −1.61 | 无固定音高杂峰 |
| 1350.0 | +2.88 | +2.95 | 无固定音高杂峰 |
| 1450.0 | −1.55 | −1.44 | 无固定音高杂峰 |
| 1550.0 | +0.70 | +0.70 | 无固定音高杂峰 |
| 1650.0 | −0.07 | −0.13 | 无固定音高杂峰 |
| 1750.0 | +1.01 | +0.97 | 无固定音高杂峰 |
| 1850.0 | −0.06 | −0.07 | 无固定音高杂峰 |
| 1900.0 | −0.69 | −0.55 | 无固定音高杂峰 |
| 2050.0 | −0.83 | −0.66 | 无固定音高杂峰 |
| 2350.0 | −0.18 | −0.35 | 无固定音高杂峰 |
| 2500.0 | +0.99 | +0.97 | 无固定音高杂峰 |
| 2950.0 | +0.95 | +0.93 | 无固定音高杂峰 |

**50 Hz / 格点重点频率（STFT 平均谱）**：

| 频率 (Hz) | 母带 SNR (dB) | OGG SNR (dB) | 判定 |
| --- | --- | --- | --- |
| 100 | −21.06 | −19.71 | 均 ≤ +12 dB ✅ |
| 200 | −5.64 | −5.65 | 均 ≤ +12 dB ✅ |
| 400 | +0.02 | +0.03 | 均 ≤ +12 dB ✅ |
| 500 | −0.84 | −0.82 | 均 ≤ +12 dB ✅ |
| 600 | −2.16 | −2.19 | 均 ≤ +12 dB ✅ |
| 850 | −1.60 | −1.61 | 均 ≤ +12 dB ✅ |
| 1175 | −0.66 | −0.67 | 均 ≤ +12 dB ✅ |
| 3650 | +1.20 | +1.13 | 均 ≤ +12 dB ✅ |
| 4950 | +2.68 | +2.70 | 均 ≤ +12 dB ✅ |

### 3.5 口径差异说明：全长单次 FFT 逐 bin 与 STFT 平均谱（如实标注）

同一文件按“全长单次 Hann FFT 逐 bin + ±120 Hz 中位数底噪”口径（`verify_amb.py` 的 `fft` 字段）测得：

| 指标（全长单 FFT 口径） | 母带 WAV | OGG 解码 |
| --- | --- | --- |
| narrow_max（逐 bin 最大 SNR） | +14.56 dB @ 5032.3 Hz | +14.25 dB @ 5032.3 Hz |
| comb_full（50 Hz 倍频 119 点，≥6 dB） | 8/119 = 6.72%（worst +8.09 dB @4200.0 Hz） | 7/119 = 5.88%（worst +7.30 dB @4200.0 Hz） |
| 频谱质心（全长 FFT） | 1285.8 Hz | 1264.0 Hz |

**为什么两个口径结论不同、以 STFT 平均谱为主口径**：
1. **单 bin 指数分布统计**：60 s / 48 kHz 全长单 FFT 的 bin 间距仅 0.0167 Hz，385k 个 bin 中相邻 bin 功率服从指数分布；以 ±120 Hz（约 14,400 个 bin）的中位数为底噪时，单个 bin 功率相对中位数的最大值期望约 `+12 ~ +13 dB`（数学期望，纯噪声即会达到），因此全长单 FFT 的 `narrow_max` 13.5–16.2 dB **不可能低于 +12 dB**，不是真实窄带线。
2. **高频纯噪声极值**：本轨全长单 FFT `narrow_max` 落在 5032.3 Hz（5 kHz 附近高频纯噪声区），与任何 25/50 Hz 格点无关；同一文件在 STFT 平均谱口径下（最强窄带峰为 4078.1 Hz，+3.80 dB，见 3.4）5 kHz 附近并无显著窄带峰，说明该 +14.56 dB 是单 bin 指数分布极值的偶发结果，而非真实窄带线。
3. **STFT 平均谱口径**：4096 点窗（23.4 Hz 分辨率）对 1166 帧功率谱取平均，单 bin 自由度大幅提高，窄带稳态线（若存在）会在平均谱上保持、而指数起伏被平均掉 → 这正是旧 v02 回执 §七.7 定义的口径，也是规格“comb% < 0.5%”的判定基础。按该口径本轨 0/119 命中、narrow_max +3.8 dB，**达标**。
4. **4078 Hz 宽隆起说明**：STFT 口径 narrow_max 位于 4078.1 Hz（+3.8 dB 母带 / +3.8 dB OGG）——经 `inspect_4078.py` 核验，该处为约 4070–4080 Hz 的宽隆起（Welch 2 s 与 STFT 均仅 +1~+3 dB，raw 原始素材此处本就有轻微隆起），**不是窄带线**（无单频/格点特征），远低于 +12 dB。
5. 因此本回执以 **STFT 平均谱口径** 作为窄带/梳状硬判据（≥ 0.5% comb 门限的依据），同时完整保留全长单 FFT 口径数据以证透明，不将单 FFT 口径的统计性数值当作“实测缺陷”，也不隐瞒其存在。

### 3.6 20 ms 盲音 / 电流听感复检

- 头尾 1e-3 阈值静音：母带头 0.54 ms / 尾 0.54 ms；OGG 头 0.54 ms / 尾 0.21 ms（均 < 20 ms）。
- 全长无数字静音段（无 clamp-to-zero / 断流）；FFT 全谱无 > +12 dB 窄带峰（左列口径），无啸叫/风铃/固定音高杂峰。
- 主观听感（电流味、收音机雪花、哗哗声）待人工听审确认。

## 四、后期处理链（可追溯，按实际执行顺序）

实现脚本：`audio_work/build_amb.py`（`build(CFG[k])`），逐行日志 `audio_work/analysis/build_amb_log.txt`；辅助分析：`tone_scan.py`、`tone_quant.py`、`grille_detect.py`、`line_coherence.py`、`line_profile.py`、`inspect_4078.py`、`search_trim.py`（trim 起点搜索）、`verify_amb.py`、`amb_receipt_metrics.py`。

0. **原素材**：TTA 生成 `tta_raw/amb_village_autumn_leaves_loop_main_v01__en01.wav`（44100 Hz / 16-bit / 2ch，59.4000 s，10,499,700 B，md5 `742b7284f6d342d20842d26d39517424`）→ ffmpeg 解码并重采样到 48 kHz 双声道 f32（2,851,187 样点，59.3997 s）。
1. **裁 TTA 自带淡入淡出（去前/后段）**：保留区间 [2.0s, 57.1497s] -> 2647187 samples (55.1497s), rms=-38.16 dBFS；autumn trim=(2.00 s, 2.25 s)；winter trim_start=2.74 s 由 `search_trim.py` 搜索确定
2. **零相位 FFT EQ（`apply_response`）**：nfft=4,194,304，锚点（Hz → dB，对数频率线性插值）：`[[20, -90], [80, -55], [120, -30], [160, -12], [220, 0], [500, 0], [650, 1], [900, 1.5], [1200, 1], [1600, 0], [2500, -1.5], [3000, -3.5], [3500, -11], [4000, -22], [4500, -30], [5200, -50], [8000, -75], [16000, -90]]`；高斯 notch：`[]`；EQ 后 RMS = -41.33 dBFS
3. **25 Hz 网格超窄带梳状修复（`comb_repair`）**：lines=238, rms after repair=-42.23（详见 §3.2–3.3）
4. **Mid/Side 去相关微调**：M=(L+R)/2、S=(L−R)/2，`S' = 0.86·S` 后重建 L/R；side_gain=0.86: corr=0.3086
5. **WSOLA 时域延展（保音高，至 62.000 s / 2,976,000 样点）**：Hann 窗 N=2048、hop=512（75% 重叠）、相似度搜索 ±256 样点（粗搜步长 4）；frames=5813, ratio=1.12421, elapsed=3.4s
6. **2.0 s 等功率 Tail Wrap 成环**：以 `x[:2,880,000]`（60.000 s）为底，前 96,000 样点（2.0 s）与末尾 `x[2,880,000:2,976,000]` 以 `sin/cos(0…π/2)` 等功率交叉淡化；2880000 samples (60.0000s)
7. **慢速包络电平 第 1 遍（`slow_env(alpha=0.9, sm=3)`）**：1 s 窗 RMS 相对中位电平的偏差按 −α 生成增益并做环形 3 点平滑；增益范围 -1.38..3.48 dB
8. **慢速包络电平 第 2 遍（`slow_env(alpha=0.7, sm=3)`）**：增益范围 -0.37..0.96 dB, 1s-rms spread(before pass2) 4.04 dB
9. **ebur128 集成响度迭代归一**：iter0: I=-34.7 TP=-8.1 LRA=1.0 → gain +5.70 dB；iter1: I=-29.0 TP=-2.4 LRA=1.0 → gain +0.00 dB
10. **零延迟前瞻瞬态限幅（自写 `limit_peaks`，attack 1 ms 前瞻 min 滤波 + Hann 平滑，release 40 ms 指数）**：round0 ceiling=-7.00dBFS: clusters=5, samples attenuation>0.1dB=10181 (0.3535%), max reduction=4.54 dB
11. **限幅后响度微调（迭代至 I/TP 同时达标）**：iter0: I=-29.1 TP=-6.9 LRA=0.9 → gain +0.10 dB；iter1: I=-29.0 TP=-6.8 LRA=0.9 → gain +0.00 dB
12. **终版自检（保存前）**：I=-29.0 TP=-6.8 LRA=0.9 peak=-6.90
13. **母带落盘与转码（f32le → ffmpeg `pcm_s24le` 48 kHz 立体声 24-bit WAV；再 `ffmpeg -i master.wav -map_metadata -1 -ar 48000 -c:a libvorbis -b:a 160k <ogg>`）**：saved master amb_village_autumn_leaves_loop_main_v01.wav (17280102 B), ogg amb_village_autumn_leaves_loop_main_v01.ogg (716787 B)
14. **Godot 导入**：`.ogg.import` 由 headless `--import` 生成（默认 `loop=false`）→ 手改 `loop=true`、`loop_offset=0` → 第二次 `--import` reimport 2 steps、exit 0（`godot_import2_out.log`）。

## 五、只读文档完整性核验（SHA256）与工程隔离 / 导入验证

### 5.1 规格文档 SHA256（开工前基线 vs 当前）

| 文件 | 基线 SHA256（开工前记录） | 当前 SHA256（本回执写入前复算） | 判定 |
| --- | --- | --- | --- |
| `docs/audio_prompts/amb_village_autumn_leaves_loop_main_v01_prompt.md` | `8D2BB459BB8DB6E792B0E2911169DCDE52E3A7356240FBDB28C08E73AB988F82` | `8D2BB459BB8DB6E792B0E2911169DCDE52E3A7356240FBDB28C08E73AB988F82` | ✅ 一致 |

- 全目录 `docs/audio_prompts/*_prompt.md` 共 **22** 份：**22/22** 与开工前基线逐字节一致（0 处不匹配，SHA256 全部一致）。
- 既有 **5** 份旧回执（`amb_village_brook_wind_loop_v01/v02`、`amb_village_rain_breeze_loop_v01/v02`、`bgm_village_pastoral_loop_main_v02`）：**5/5** 与开工前 SHA256 一致（未被覆盖或改写）。
- 基线文件：`audio_work/prompt_docs_sha256_before.txt`（22 份 prompt）与 `audio_work/receipts_sha256_before.txt`（5 份旧 receipt），均在本次交付开工前生成。

### 5.2 工程隔离与 Godot 导入核验

| 核验点 | 结果 |
| --- | --- |
| `assets/audio/source/.gdignore` | 存在（空文件），Godot 不导入 `source/`，母带 WAV 不进包体 |
| `.gitignore` | 含 `assets/audio/source/`（母带不纳入版本控制） |
| `export_presets.cfg`（Android 与 WindowsDesktop 两预设） | 两者 `exclude_filter` 均含 `assets/audio/source/*` |
| `source/*.wav.import` 残留 | 0（`assets/audio/source/` 内 22 个 WAV + `.gdignore`，无任何 `.import`） |
| `git ls-files assets/audio/source` | 空（母带未被 git 跟踪） |
| git 工作区 | HEAD `bb28b84`；`git status --short` 除本批 16 份新增回执 `docs/audio_prompts/receipts/*_delivery_report.md`（`??`）外，仅 **16 个新增 OGG + 16 个 Godot 自动生成的 `.ogg.import`**（全部 `??` untracked）；**无任何 tracked 文件被修改**（tracked-modify 条目数 = 0，`git diff` 为空） |
| Godot 4.7.2 headless `--import` | 第 1 次：新 OGG 全部导入完成（日志 `godot_import.log`：`reimport … (16 steps)` `[ DONE ]`；注：该次用 console exe 启动后进程未自行退出，导入落盘后手动结束；stderr 仅一条无害的 `EditorSettings not instantiated yet … export/android/shutdown_adb_on_exit`）。第 2 次：两个环境音 `.ogg.import` 的 `loop` 由 `false` 改为 `true` 后以 GUI exe 运行 `--import` → **exit 0**，`reimport … (2 steps): amb_village_autumn… / amb_village_winter…`（`godot_import2_out.log`）。第 3 次：`sfx_resource_pop_drop_oneshot_main_v02` 重制（峰值下调 0.35 dB 使运行时 TP ≤ −4.0）后再跑 `--import` → **exit 0**，`reimport … (1 steps): sfx_resource_pop_drop_oneshot_main_v02.ogg`（`godot_import3_out.log`）。 |
| 工程回归测试 | `tools\verify_project.ps1` 全篇 **178 条 `[PASS]`、0 条 `[FAIL]`**（185 行输出），末尾 `ALL TESTS PASSED (0 failures)` 与 `=== All Verification Steps Completed Cleanly ===`，exit 0；日志 `audio_work/analysis/verify_project_final.log`。测试含 `[PASS] Updated v02 pastoral BGM OGG exists`、`[PASS] AudioManager resolves sfx_ui_click via fallback or v02`、`[PASS] AudioManager loads active v02 BGM stream` 等音频断言 |

## 六、未改动声明（避免误判）

- **未改动任何 `*_prompt.md`**：22 份规格文档 SHA256 与开工前基线 100% 一致（见 5.1）。
- **未改动任何 GDScript / 工程代码**（含 `AudioManager.gd`）：`git status --short` 无任何 tracked 文件改动；`AudioManager.gd` 中原本已存在对 16 个新 OGG 文件名的引用（`SFX_ASSET_MAP` 14 条、`SEASON_AMBIENT_MAP` 的 autumn/winter 两条），本轮未改该文件。
- **未删除、未覆盖任何既有音频**：`source/` 全部旧母带、`sfx/`/`bgm/` 全部旧 OGG 与旧 `.import` 均保留；既有 5 份旧回执 SHA256 未变。
- **仅新增**：本资产母带 WAV（`assets/audio/source/`）、运行时 OGG（`assets/audio/sfx|bgm/`）、Godot 自动生成的 `.ogg.import`、以及本回执 `docs/audio_prompts/receipts/<base>_delivery_report.md`。
- Godot 在导入时会自动更新被 git 忽略的 `.godot/imported/**` 与 `uid_cache.bin`；`assets/audio/source/` 因 `.gdignore` 不被 Godot 导入。
- **两个环境音 `.ogg.import` 的 `loop` 字段**：Godot 对 `.ogg` 的导入默认 `loop=false`；本轮将其手改为 `loop=true` 后重新 `--import`（exit 0，日志 `godot_import2_out.log`）。运行时 `AudioManager.gd` 另有 `stream.loop = true` 的显式设置，两者一致。

## 七、复核方法（供审核 Agent 复算）

工具：`ffmpeg` / `ffprobe`（2025-02-26 git full build，`D:\ffmpeg\...\bin\`）+ Python 3 + numpy（无 scipy / soundfile / librosa）。参考实现：`audio_work/verify_amb.py`（输出 `verify_amb.json`、`verify_amb_report.txt`）、`audio_work/amb_receipt_metrics.py`（输出 `amb_receipt_metrics.json`）、`audio_work/build_amb.py`（`grid_line_stats` / `comb_repair`）。

1. **格式 / 时长 / 码率**：`ffprobe -show_entries format=duration,size,bit_rate -show_entries stream=codec_name,sample_rate,channels,bits_per_sample <file>`；MD5 为整文件字节 MD5。
2. **响度 / 真峰值**：`ffmpeg -i <file> -af ebur128=peak=true -f null -`，读取终值 `I:`、`LRA:`、`True peak / Peak:`。
3. **频段占比 / 质心（STFT 主口径）**：48 kHz 浮点解码 ±1；两声道均值 mono；STFT 窗长 4096 点 Hann、HOP=2048（50%）；平均功率谱 `mean(|FFT|²)`；各频段占比 = 频段 bin 功率和 / 全频段功率和；质心 `Σf·P/ΣP`。
4. **立体声相关系数**：左右去均值归一化互相关 `Σ(Lc·Rc)/√(ΣLc²·ΣRc²)`。
5. **循环接缝**：首、尾各 500 ms RMS，差 `|20·log10(head/tail)|`；`seam_jump = |mono[-1] − mono[0]|`（满量程归一化；另报 chmax = 两声道首尾跳变最大值）。
6. **头尾静音**：峰值阈值 `1e-3`，统计首/尾连续未超阈值样本数（ms）。
7. **窄带峰 / 50 Hz 复检（主口径，同 v02 回执 §七.7；`verify_amb.py` 的 `stft.narrow_max` / `stft.comb_stft`）**：全长 STFT（WIN=4096 Hann，HOP=2048）平均功率谱；100–6000 Hz；局部 ±120 Hz 邻域中位数底噪（`narrow_max` 剔除峰位 i−4…i+3 共 8 bin；50 Hz 倍频点 `comb_scan` 剔除 i−3…i+3 共 7 bin）；`SNR = 10·log10(P/P_median)`；`narrow_max` 阈值 `≤ +12.0 dB`；50 Hz 倍频 119 点（k=2..120）同法，`≥ +6 dB` 记命中，`comb% = 命中/119`，门限 `< 0.5%`。本回执 §3.4 的峰值表与固定频点表沿用 `narrow_max` 的 ±4 bin 剔除口径（与本表 narrow_max 一致）。
8. **25 Hz 格点线统计（`grid_line_stats`）**：mono 全长单次 Hann FFT；对 `k=3..240`（75–6000 Hz，238 条）取 `[fq−0.8, fq+0.8] Hz` 带内功率和 ÷（带宽 bin 数 × 邻域中位功率）换算 dB；线能量占比 = 238 条线带内功率和 / 50–6000 Hz 总功率。
9. **全长单 FFT 逐 bin 扫描（附测口径）**：全长单次 Hann FFT 逐 bin 相对 ±120 Hz 中位底噪的最大 SNR（`fft.narrow_max`）与 50 Hz 倍频命中（`fft.comb_full`）；其统计偏差见 §3.5。
10. **每 10 s 分段 RMS**：60 s 切成 6 段 mono RMS（dBFS），极差 = max − min。

## 八、待人工听审 / 后续处理项

### 8.1 已如实记录的说明项（非自动指标缺陷，但需知情）
- **窄带口径差异**：STFT 平均谱口径 narrow_max +3.80 dB、comb 0.0%（达标）；全长单 FFT 逐 bin 口径 narrow_max +14.56 dB、comb_full 6.72% —— 后者由单 bin 指数分布极值统计与低频 EQ 斜率造成（§3.5），非真实窄带线。
- **4078 Hz 宽隆起**：STFT narrow_max 位于 4078.1 Hz（+3.8 dB），系原始素材本就存在的 4070–4080 Hz 微隆起（宽峰，非窄带线），远低于 +12 dB 且不在 50 Hz/25 Hz 格点。
- **25 Hz 格点残余**：修复作用点中位 excess +0.01 dB，但经 WSOLA/包络/限幅后终版复测中位 +1.42 dB、max +5.02 dB、线能量占比 5.89%（≈带宽占比 6.4%，与纯噪声期望一致）；仍列为听审项。
- **autumn 质心余量**：STFT 质心 1299.5 Hz 在 700–1350 Hz 内但距上界仅 50.5 Hz（OGG 1277.7 Hz）；EQ anchors 已将 2.5–3.5 kHz 再压低以留余量（[2500,−1.5]、[3000,−3.5]、[3500,−11]）。
- **autumn 限幅**：为使 −29.0 LUFS 下 TP ≤ −6.0，前瞻限幅 ceiling −7.0 dBFS 触发 5 簇、衰减 >0.1 dB 的样点 10,181（0.3535%）、最大衰减 4.54 dB，仅作用于稀疏落叶脆响瞬态。
- **OGG 有损编码**：OGG 解码后 ebur128（I −29.3 LUFS / TP −7.1 dBTP / LRA 0.9）相对母带有 0.3 LU 响度漂移与约 0.3 dB 峰值上扬；均为达标范围内。
- **模型名不可考**：`text_to_audio_plus` 未回传模型名/版本；本回执如实记为未知，未臆测。
- **生成素材链接为平台临时短链**：长期可达性依赖平台策略；成品已本地落盘。

### 8.2 待人工听审清单（未勾选 = 尚未由人耳确认）
- [ ] 闭眼试听 ≥2 分钟（或至少 2 个完整循环）：确认无“电流声 / 收音机雪花声 / 漏电嘶声 / 金属谐振 / 哨音”，无神经网络声码器残留纹理。
- [ ] 听感是否符合规格描述：「干爽清浅的秋日落叶沙沙 + 轻风穿林，稳态 60 s 无缝循环」。
- [ ] 循环接缝听审：在首尾衔接点（0 s / 60 s）反复连播 3 次，无跳变、无咔哒、无能量塌陷或突增（客观 seam_jump = 0.000000，头尾差 0.48 dB，已达标但仍需人耳复核）。
- [ ] 与 `bgm_village_pastoral_loop_main_v02.ogg` 及 `amb_village_brook_wind_loop_v02.ogg`、`amb_village_rain_breeze_loop_v02.ogg` 并播：BGM 主旋律不被遮盖，季节切换两轨之间交叉淡化 2–3 s 自然无突兀。
- [ ] 手机扬声器 + 入耳耳机各听 60 秒以上：低频不轰、高频不刺、无疲惫感。
- [ ] 无 vocals 确认：纯自然声景，无任何人声/吟唱/念白/合成“哦/啊”类声码器残响。
- [ ] 授权确认：生成素材与平台服务条款下的对外分发 / 商业手游使用授权。
- [ ] 审核通过后如需调整：修改 `build_amb.py` 的 CFG → 重跑 build → verify_amb → Godot `--import` → `verify_project.ps1` → 重写本回执（保持 `*_prompt.md` 只读）。

## 附录：TTA 生成素材来源（追溯用）

全部候选由 `text_to_audio_plus`（`execute_defer_tool`）生成，返回短链后以 `curl.exe --ssl-no-revoke -L --fail` 下载至 `audio_work/tta_raw/`；`md5` / 大小 / 时长由 `ffprobe` + `Get-FileHash` 实测。原始候选均为 44.1 kHz / 16-bit / 立体声 PCM（`pcm_s16le`）。

| # | tag | 状态 | 短链 URL | 候选说明（生成备注） | 原始文件（`tta_raw/`） | 字节数 | 时长 (s) | MD5 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | `en01` | **采用** | https://aka.doubaocdn.com/s/lYEBhd0z1r | EN original | `amb_village_autumn_leaves_loop_main_v01__en01.wav` | 10,499,700 | 59.4000 | `742b7284f6d342d20842d26d39517424` |
| 2 | `cn01` | 备选（未用） | https://aka.doubaocdn.com/s/xUaIyi3wUk | CN original | `amb_village_autumn_leaves_loop_main_v01__cn01.wav` | 10,605,588 | 60.0000 | `4b14e313fee255f573950d766c4efea0` |
| 3 | `v1` | 备选（未用） | https://aka.doubaocdn.com/s/9qUruwKanY | Variant EN: midrange-centered 500-3500Hz, steady, no swell | `amb_village_autumn_leaves_loop_main_v01__v1.wav` | 10,450,548 | 59.1210 | `5a1d5f4297e217b51e60192b16807ecb` |
| 4 | `v1cn` | 备选（未用） | https://aka.doubaocdn.com/s/vKk4h5bOrz | Variant CN: 500-3500Hz midrange, HPF 160, rolloff 4.5k, steady | `amb_village_autumn_leaves_loop_main_v01__v1cn.wav` | 10,524,416 | 59.5400 | `acc9dc2ee2946aa3c5f8bb458afabf7c` |
| 5 | `v2` | 备选（未用） | https://aka.doubaocdn.com/s/MzZP5axpHa | Variant EN close-up field recording: 600-3000Hz, no low rumble, no hiss >4.5k, steady | `amb_village_autumn_leaves_loop_main_v01__v2.wav` | 10,586,960 | 59.8940 | `3e1eff09cdcf65d29c0e86694a8c456e` |
| 6 | `v3` | 备选（未用） | https://aka.doubaocdn.com/s/6fhHVNijCp | Round3 EN simple natural field rec, 60s steady | `amb_village_autumn_leaves_loop_main_v01__v3.wav` | 10,398,592 | 58.8270 | `ab807aaef7f15e44f0be6fed46c72898` |
| 7 | `v3cn` | 备选（未用） | https://aka.doubaocdn.com/s/ySFNUARPX0 | Round3 CN simple natural field rec, 60s steady | `amb_village_autumn_leaves_loop_main_v01__v3cn.wav` | 10,535,972 | 59.6050 | `59479d155f4418932799e12656270f53` |

> 说明：每条 `prompt` 均显式约束 `no vocals / no spoken word / no choir / no lyrics`（中文提示词对应“不得出现人声、念白、合唱或含歌词的声音”）；TTA 生成结果是否完全无类人声残留无法由自动化指标证明，列入第八节人工听审项。
> 候选短链为豆包 CDN 临时访问链接（`aka.doubaocdn.com/s/<id>`），其可访问性取决于平台保留策略；成品已全部落盘于本地与工程目录，不依赖链接长期有效。

---

*本回执由交付 Agent 于 2026-12-27 生成；表中“实测值”均为对已落盘最终文件的复测结果（`audio_work/analysis/verify_sfx.json`、`verify_amb.json`、`amb_receipt_metrics.json`、`build_amb_log.txt`）。未实际执行的检查未在本文中声明为已完成。*
