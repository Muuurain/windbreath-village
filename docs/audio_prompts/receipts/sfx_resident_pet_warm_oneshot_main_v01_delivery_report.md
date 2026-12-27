# 交付回执（Delivery Report）— `sfx_resident_pet_warm_oneshot_main_v01`

> **文件性质**：本文件是交付《风息村落物语》音频资产后的**独立结果回执与实测记录**，供审核 Agent 独立复核。
> 本文件**不是**音频生成规格；对应只读规格文档见 `docs/audio_prompts/sfx_resident_pet_warm_oneshot_main_v01_prompt.md`（下称“规格文档”）。
> 规格文档全程只读，未做任何修改、追加或覆盖；本回执的实测数据**未回填**到任何 `*_prompt.md`。

| 字段 | 内容 |
| --- | --- |
| 项目 | 风息村落物语（Windbreath Village），Godot 4.7.2（`Godot_v4.7.2-stable_mono_win64`，`--version` → `4.7.2.stable.mono.official.ed1daf0bf`） |
| asset_id | `AUD_SFX_RESIDENT_PET_01` |
| 资产类型 | SFX（单发 oneshot；运行时 `assets/audio/sfx/`） |
| 对应规格 | `docs/audio_prompts/sfx_resident_pet_warm_oneshot_main_v01_prompt.md`（只读；SHA256 见第五节） |
| 回执生成时间 | 2026-12-27（Asia/Shanghai） |
| 采用 TTA 素材 | `note_c5` — https://aka.doubaocdn.com/s/7RMI9hWKSB（`tta_raw/sfx_edge_match_water_oneshot_main_v02__note_c5.wav`；md5 `d173d84c1e8f7724918ed85c5a698656`；0.5990 s；44.1 kHz / 2ch / 16-bit pcm_s16le；127,288 B） |
| 生成工具 / 模型 | **`text_to_audio_plus`**（经 `execute_defer_tool` 调用，入参仅 1 个 `prompt` 文本字段；本批 16 个资产共登记 74 条候选，74/74 下载成功）。**模型名称 / 版本：不可考（未知）**——该工具仅返回音频短链 `https://aka.doubaocdn.com/s/<id>`，**未回传模型名称、版本号或模型 ID**，故不做任何臆测；规格文档第 1 节亦将目标生成模型标为“待确认”。 |
| TTA 候选数 | 本资产共生成 **6** 个候选（成功下载 6 个，全部 44.1 kHz / 16-bit / 立体声 PCM），**均未采用**；改用**复用** `sfx_edge_match_water_oneshot_main_v02` 候选池中的 1 条单音采样 `note_c5`（移调合成，见附录） |
| 母带状态 | 已生成并实测；硬指标自动核对见第二节（含偏差标注）；**人工听审待完成** |
| 运行时接入 | `AudioManager.gd` 已存在对本 OGG 文件名的引用（本轮未修改该文件）；旧版 OGG 保留未删 |

## 一、交付物清单

| # | 角色 | 文件路径（相对工程根） | 格式 / 参数 | 大小 | MD5 | 状态 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 母带源文件（本地隔离，不打包） | `assets/audio/source/sfx_resident_pet_warm_oneshot_main_v01.wav` | PCM `pcm_s24le` / 48000 Hz / Stereo / 24-bit / 0.335000 s（16,080 样点） | 96,582 B | `629e7afb8925d5167bb12b215736c2de` | 已生成 |
| 2 | 运行时音频（游戏加载） | `assets/audio/sfx/sfx_resident_pet_warm_oneshot_main_v01.ogg` | OGG Vorbis / 48000 Hz / Stereo / 128 kbps 流（`stream_rate=128000` bps；容器平均 `200597` bps，短文件页开销使表观码率偏高）/ 0.335000 s | 8,400 B | `f90c17b3a53129fc9a373e5633a0ad26` | 已生成并转码 |
| 3 | Godot 导入配置 | `assets/audio/sfx/sfx_resident_pet_warm_oneshot_main_v01.ogg.import` | `loop=false`；`bpm=0`、`beat_count=0`；`uid=uid://bvr1sd8fjl71`；导入产物 `res://.godot/imported/sfx_resident_pet_warm_oneshot_main_v01.ogg-cdb99ca6a278eeda6c59da958fa3e77f.oggvorbisstr` | 486 B | import 文件 MD5 `72bac2697afca6652ec19d9a0890e5ef` | 已生成（Godot 自动） |
| 4 | 本回执 | `docs/audio_prompts/receipts/sfx_resident_pet_warm_oneshot_main_v01_delivery_report.md` | Markdown | — | — | 已写入 |

> 母带 WAV 位于 `source/`（含 `.gdignore`），按规格与运行时隔离，不进入导出包体（核验见第五节）。

## 二、硬指标实测对照（自动检查）

测量对象为最终落盘母带 WAV；OGG 为同源转码后另测。测量口径见第七节（SFX 专用口径见 7.1）。

| # | 规格要求 | 实测值 | 判定 |
| --- | --- | --- | --- |
| 1 | 主命名符合 `[a-z0-9_]`：`sfx_resident_pet_warm_oneshot_main_v01` | 命名一致 | ✅ PASS |
| 2 | 母带 WAV：48000 Hz / 24-bit / Stereo | `pcm_s24le` / 48000 Hz / 24-bit / ch=2（Stereo）/ 16,080 样点 | ✅ PASS |
| 3 | 运行时 OGG：48000 Hz / Stereo / 128k VBR | Vorbis / 48000 Hz / ch=2 / `stream_rate=128000` bps（编码 `-b:a 128k`）/ dur 0.335000 s | ✅ PASS |
| 4 | 目标时长 `240–360 ms`（允许误差 ±40 ms） | **335.000 ms**（16,080 样点 @48 kHz = 0.335000 s） | ✅ PASS |
| 5 | True Peak：母带与运行时均 ≤ `−2.5 dBTP` | 母带 TP **−2.6 dBTP**（sample peak −2.65 dBFS）；OGG 解码 peak −2.56 dBFS / TP **−2.6 dBTP** | ✅ PASS |
| 6 | 前导静音 `< 3 ms` | 首个 ≥ −50 dB（相对峰值）样点 **0.71 ms**（≥ −60 dB：0.29 ms；首样本 −240.0 dBFS = 归零） | ✅ PASS |
| 7 | 尾部自然衰减 + 10 ms 末梢柔淡、末样本归零 | 末 10 ms RMS **−30.13 dBFS**；末样本 −240.0 dBFS；−40 dB（相对峰值）衰减点 330.7 ms（占时长 98.7%） | ✅ PASS |
| 8 | 调性：F Major（A4→C5 卡林巴两音） | A4 段 0.00–0.10 s 主峰 **440.0 Hz**（−16.5 dB 处 420 Hz 等伴随）；C5 段 0.12–0.20 s 主峰 **525.0 Hz**；尾段 0.24–0.32 s 以 512.5 / 525 Hz 为主 | ✅ PASS |
| 9 | 无声乐：不得出现人声、念白、合唱或含歌词的声音 | TTA prompt 全部显式包含 `no vocals / no spoken word / no choir / no lyrics`；成片能量集中于拟音/乐器频段，未见人声共振峰型结构；**自动检查无法证明“无任何残留”** | ☐ 人工听审项 |

### 2.1 频段与频谱明细（STFT，WIN=2048 Hann，50% hop，功率谱归一化）

| 指标 | 值 |
| --- | --- |
| 频谱质心 | **471.5 Hz** |
| 频段 `<70` Hz 能量占比 | 0.03% |
| 频段 `70–160` Hz 能量占比 | 0.00% |
| 频段 `160–350` Hz 能量占比 | 3.86% |
| 频段 `350–650` Hz 能量占比 | 95.68% |
| 频段 `650–1600` Hz 能量占比 | 0.44% |
| 频段 `1600–3500` Hz 能量占比 | 0.02% |
| 频段 `3500–4500` Hz 能量占比 | 0.00% |
| 频段 `4500–6000` Hz 能量占比 | 0.00% |
| 频段 `>6000` Hz 能量占比 | 0.00% |
| 立体声相关系数 corr | 0.958 |
| ebur128 集成响度 / LRA | −70.0 LUFS / 0.0 LU（短片段，见下方说明） |
| 无门限 400 ms 折算短时响度 `k_lufs_400ms_est` | −14.32 LUFS |
| OGG 解码后 ebur128（I / TP） | −70.0 LUFS / −2.6 dBTP |

> 说明：时长 < 0.4 s 的 SFX 在 `ffmpeg ebur128` 中无完整 400 ms 积分块，集成响度返回占位 `−70.0 LUFS`、LRA 返回 `0.0 LU`，**该数值无效**；因此另给出无门限 BS.1770 K 加权全段能量折算到 400 ms 的短时响度估计（`k_lufs_400ms_est`），仅作相对响度参考（规格仅对 `sfx_ui_click` 给出约 −18 ~ −15 LUFS 短时要求，其余 SFX 未设响度门限，以 Peak 为准）。

## 三、窄带 / 50 Hz 梳状谐波复检

SFX 规格第 10 节后期要求：`若全长 FFT 检出微弱 50 Hz 倍频神经网络声码器梳状谐波，实施超窄带陷波净化`。**SFX 验收清单未设 comb% 硬门限**；本节为如实复检记录。

测量口径（`audio_work/verify_sfx.py::comb_metric`）：全长 STFT（WIN=4096 Hann，HOP=2048）平均功率谱；对 100–6000 Hz 内全部 50 Hz 倍频点 `fq = 50·k, k=2..120`（共 119 点），取最近 bin 的功率相对 `fq ± 120 Hz` 邻域（剔除 `fq ± 3 bin`）中位底噪的 SNR = `10·log10(P / P_median)`；`SNR ≥ +6 dB` 记一处“命中”。

| 项目 | 值 |
| --- | --- |
| 50 Hz 倍频点命中数 | **14 / 119（11.76%）** |
| 最差格点 SNR | **+18.66 dB** @ 450.0 Hz |
| 处理决定 | **未施行 50 Hz 陷波**（理由见下） |

**STFT 主峰（相对最大峰，dB）**：515.6 Hz（0.0 dB）；445.3 Hz（−0.9 dB）；234.4 Hz（−14.7 dB）；281.2 Hz（−14.9 dB）；328.1 Hz（−20.4 dB）；773.4 Hz（−23.9 dB）

**解读**：本资产 comb 命中点与上列主峰/泛音峰对应——515.6 Hz（距 500 Hz 格点 15.6 Hz）、445.3 Hz（距 450 Hz 格点 −4.7 Hz）、234.4 Hz（距 250 Hz 格点 −15.6 Hz）、281.2 Hz（距 300 Hz 格点 −18.8 Hz）；它们是**有调音效的乐音泛音或木质共鸣峰恰好落在 50 Hz 栅格附近**，并非神经网络声码器的全谱 50 Hz 梳状线（后者会表现为 50/100/150/… 等间距、遍布 100–6000 Hz 的大面积命中）。因此未做陷波，以免切伤音色本体；若听审仍判定存在金属味/电流味，可针对个别频率再做高 Q 窄带陷波（需改母带并重测）。

**附属观察**：无 vocals 的自动判据不存在；素材均为拟音/乐器，不含语音合成输入，人工听审项见第八节。

## 四、后期处理链（可追溯）

生成路线：**TTA 原始素材 → 后期处理 → 母带 → 运行时 OGG**；全程无任何程序化合成替代 TTA（`edge_match` / `pet` 的拼接与移调基于 TTA 采样，见对应条目说明）。实现脚本：`audio_work/build_sfx.py`（函数 `build_*`）；检查脚本：`audio_work/verify_sfx.py`。

1. 取 TTA 单音木琴采样 `sfx_edge_match_water_oneshot_main_v02__note_c5.wav`（44.1 kHz / 16-bit / 立体声 / 0.599 s；实测基频 f0 = 710.6 Hz）→ 重采样 48 kHz；均值折叠单声道；−50 dB 裁起音。
2. 线性插值重采样移调：A4 = 440.0 / 710.6 倍率（约 −8.33 半音），截 0.245 s；C5 = 523.25 / 710.6 倍率（约 −5.29 半音），截 0.225 s。
3. 两音各自 1.0 ms 淡入 / 14 ms 淡出；A4 峰值 −5.0 dBFS、C5 峰值 −4.2 dBFS；等功率 pan：A4 于 −0.18 / t = 0.000 s，C5 于 +0.18 / t = 0.110 s。
4. 总缓冲 0.335 s（16,080 样点）双声道：0.5 ms cos 淡入 + 10 ms cos 淡出 → 峰值归一 −2.65 dBFS。
5. 写母带：`pcm_s24le` 48 kHz / 立体声 / 24-bit WAV（96,582 B）；转码 `libvorbis` 128 kbps OGG。

## 五、只读文档完整性核验（SHA256）与工程隔离 / 导入验证

### 5.1 规格文档 SHA256（开工前基线 vs 当前）

| 文件 | 基线 SHA256（开工前记录） | 当前 SHA256（本回执写入前复算） | 判定 |
| --- | --- | --- | --- |
| `docs/audio_prompts/sfx_resident_pet_warm_oneshot_main_v01_prompt.md` | `DDBF1739E3A6009AA869964868CEB33538E71B474AE652B2EA29C1DEA42075E6` | `DDBF1739E3A6009AA869964868CEB33538E71B474AE652B2EA29C1DEA42075E6` | ✅ 一致 |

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

## 七、复核方法（供审核 Agent 复算）

工具：`ffmpeg` / `ffprobe`（2025-02-26 git full build，路径 `D:\ffmpeg\...\bin\`），Python 3 + numpy（环境无 scipy / soundfile / librosa）。参考实现：`audio_work/verify_sfx.py`（输出 `audio_work/analysis/verify_sfx.json` 与 `verify_sfx_report.txt`）。

### 7.1 SFX 测量口径

1. **格式 / 时长 / 码率**：`ffprobe -show_entries format=duration,size,bit_rate -show_entries stream=codec_name,sample_rate,channels,bits_per_sample <file>`；MD5 为整文件字节 MD5。
2. **解码**：`ffmpeg -v error -i <file> -f f32le -`（保持原生采样率/声道）→ float64 数组（满量程 ±1）。
3. **响度 / 真峰值**：`ffmpeg -i <wav> -af ebur128=peak=true -f null -`，读 `Integrated loudness / I`、`LRA`、`True peak / Peak`（单位 dBFS ↔ dBTP 同义）；OGG 同法直接测压缩文件。
4. **前导静音**：单声道均值 `mono = mean(ch)`；`lead50 = argmax(|mono| > |peak_mono| · 10^(−50/20)) / sr`（ms）；`lead60` 同式 −60 dB；另报首样本 `20·log10|mono[0]|`（clamp 到 −240 dB）。
5. **尾部**：`tail10_rms = 20·log10(rms(mono[−0.01·sr:]))`；`last40 = 最后一个 |mono| > peak·10^(−40/20) 的样点时间`（ms）；末样本 dB。
6. **频段占比 / 质心 / 主峰**：STFT 窗长 2048 点 Hann、50% hop；各频段占比 = 频段内 FFT bin 功率和 / 全频段（0–24 kHz）功率和；质心 `Σf·P / ΣP`；`stft_peaks` 为平均功率谱局部极大（相对最大值 dB，f∈[60, 8000] Hz）。
7. **立体声相关系数**：`corr = Σ(Lc·Rc) / √(ΣLc²·ΣRc²)`（去均值后）。
8. **50 Hz 梳状复检**：见第三节口径（`comb_metric`）。
9. **短时响度折算**：`ffmpeg` K 加权（`highshelf=f=1681:g=4:t=q:w=0.707, highpass=f=38:p=2`）→ `mean(y²)·(len/sr)/0.4` → `−0.691 + 10·log10(E400)` LUFS（BS.1770 常数）。
10. **时长判定**：标称区间 `dl–dh ms`；若实测超出标称但落在 `±tol ms` 容差内，记为“⚠ 容差内”（规格第 4 节“目标时长及允许误差”）。

## 八、待人工听审 / 后续处理项

### 8.1 本资产已如实记录的偏差 / 局限
- **非单次 TTA 生成**：由 TTA 单音木琴采样（同 `edge_match` 资产下生成的 `__note_c5.wav`）经重采样移调拼出 A4→C5 两音（实测 440.0 / 525.0 Hz，C5 偏高 +0.33%）。
- **立体声几乎为单声道**：corr = 0.958；pan ±0.18 仅提供极窄声像差。若需更宽温暖空间，可后期加 M/S 或轻微延迟展宽（本版未做）。
- **尾音保留至末梢**：尾 10 ms RMS −30.13 dB（C5 尾韵未完全衰减到静音），配合 10 ms 淡出，结束时轻微“截尾”听感可能出现；若需更干净可再截 20 ms 或延长淡出。
- **梳状复检 comb 11.76%**（14/119，worst 18.66 dB @450 Hz 邻近 A4 440 Hz 基频），属乐音泛音，未做陷波。
- 峰值 −2.65 dBFS（TP −2.6 ≤ −2.5）；OGG 解码 TP −2.6 达标。时长 0.335000 s 在 240–360 ms（±40 ms）内。

### 8.2 待人工听审清单（未勾选 = 尚未由人耳确认）
- [ ] 听审 A4→C5（la–do）两音上行是否轻盈治愈、带“小动物/居民被轻抚”的暖意；C5 偏高 0.33% 是否可接受。
- [ ] 听审 0.958 声场宽度与末尾 C5 尾韵被 10 ms 淡出截断是否突兀。
- [ ] 无 vocals 确认：全程无任何人声、气声说话、念白、合唱或含歌词残留（自动指标不可证）。
- [ ] 与 `bgm_village_pastoral_loop_main_v02.ogg`、`amb_village_*_loop_main_v01.ogg` 并播：本 SFX 不被 BGM 掩盖、也不盖住 BGM 旋律；总音量适配 `AudioManager` 总线。
- [ ] 手机扬声器（小单元）与入耳耳机各听一遍：无削波、无尾端咔哒、无刺耳高频、无“塑料/电子感”。
- [ ] 若审核判定上述偏差不可接受：按对应条目重抽 TTA 候选或调整后期后整条重做，并重跑 `verify_sfx.py`、Godot `--import`、`tools\verify_project.ps1` 与本回执。
- [ ] 对外分发前确认生成素材与平台服务条款下的商用授权。

## 附录：TTA 生成素材来源（追溯用）

全部候选由 `text_to_audio_plus`（`execute_defer_tool`）生成，返回短链后以 `curl.exe --ssl-no-revoke -L --fail` 下载至 `audio_work/tta_raw/`；`md5` / 大小 / 时长由 `ffprobe` + `Get-FileHash` 实测。原始候选均为 44.1 kHz / 16-bit / 立体声 PCM（`pcm_s16le`）。

> **复用采样说明**：本资产采用的 `note_c5` 单音木琴来自 `sfx_edge_match_water_oneshot_main_v02` 候选池（原始文件 `sfx_edge_match_water_oneshot_main_v02__note_c5.wav`），经线性插值重采样移调拼出 A4→C5 两音；本资产自身生成的 6 个候选（en01 / cn01 / v1 / note_a4 / v2cn / v3）均未采用，列于下表供追溯。

| # | tag | 状态 | 短链 URL | 候选说明（生成备注） | 原始文件（`tta_raw/`） | 字节数 | 时长 (s) | MD5 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | `note_c5` | **采用** | https://aka.doubaocdn.com/s/7RMI9hWKSB | Single marimba note C5 523.25Hz | `sfx_edge_match_water_oneshot_main_v02__note_c5.wav` | 127,288 | 0.5990 | `d173d84c1e8f7724918ed85c5a698656` |
| 2 | `en01` | 备选（未用） | https://aka.doubaocdn.com/s/x9IJzYCMLs | EN original | `sfx_resident_pet_warm_oneshot_main_v01__en01.wav` | 70,978 | 0.2800 | `0119677805f7104b9d2d4da86224050b` |
| 3 | `cn01` | 备选（未用） | https://aka.doubaocdn.com/s/ajKtJatCD9 | CN original | `sfx_resident_pet_warm_oneshot_main_v01__cn01.wav` | 162,708 | 0.8000 | `03fd1c60f5186c5903cce86c59347345` |
| 4 | `v1` | 备选（未用） | https://aka.doubaocdn.com/s/sH0VY25C6y | Variant EN: explicit A4(440)->C5(523) kalimba, 0.3s | `sfx_resident_pet_warm_oneshot_main_v01__v1.wav` | 70,978 | 0.2800 | `abb77efdaee49bf4e45597332833dba9` |
| 5 | `note_a4` | 备选（未用） | https://aka.doubaocdn.com/s/xHr7I38sRZ | Single kalimba note A4 440Hz | `sfx_resident_pet_warm_oneshot_main_v01__note_a4.wav` | 152,736 | 0.7430 | `2fe5bfb19c1548aa42ef9679d7c14542` |
| 6 | `v2cn` | 备选（未用） | https://aka.doubaocdn.com/s/lptQwdVuwR | Round3 CN: kalimba A4(440)->C5(523), 0.3s | `sfx_resident_pet_warm_oneshot_main_v01__v2cn.wav` | 70,978 | 0.2800 | `4f1deeab3f9094efe06766bb6c279357` |
| 7 | `v3` | 备选（未用） | https://aka.doubaocdn.com/s/6A4EoFmfrK | Round4 EN: la-do A4->C5 kalimba | `sfx_resident_pet_warm_oneshot_main_v01__v3.wav` | 70,978 | 0.2800 | `d1cda57af5b911074dacbb9719067ce4` |

> 说明：每条 `prompt` 均显式约束 `no vocals / no spoken word / no choir / no lyrics`（中文提示词对应“不得出现人声、念白、合唱或含歌词的声音”）；TTA 生成结果是否完全无类人声残留无法由自动化指标证明，列入第八节人工听审项。
> 候选短链为豆包 CDN 临时访问链接（`aka.doubaocdn.com/s/<id>`），其可访问性取决于平台保留策略；成品已全部落盘于本地与工程目录，不依赖链接长期有效。

---

*本回执由交付 Agent 于 2026-12-27 生成；表中“实测值”均为对已落盘最终文件的复测结果（`audio_work/analysis/verify_sfx.json`、`verify_amb.json`、`amb_receipt_metrics.json`、`build_amb_log.txt`）。未实际执行的检查未在本文中声明为已完成。*
