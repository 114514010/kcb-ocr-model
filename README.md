# kcb-ocr-model — 课表单格 OCR 模型（公开发布）

方程联盟《课表》App（`org.wyx.kcb`）用的离线单格 OCR 小模型，CNN + CTC，int8 TFLite 动态量化，参数量 248,736，体积 0.29 MB，拿来替掉 12 MB 的 ML Kit。

## 当前版本：ctc-crease-31

真实课表扫描件 1 张切 35 格，设备端 TFLite 实跑：

| 版本 | 全对 | 单字错误率 CER |
|---|---|---|
| assets_ctc26 | 26/35 | — |
| **ctc-crease-31** | **31/35** | **0.037** |
| ctc-crease-31 + 裁首尾非汉字 | **32/35** | — |

## 一分钟取用

```sh
git clone https://github.com/114514010/kcb-ocr-model.git
cd kcb-ocr-model/ctc-crease-31
sh fetch.sh .          # 下载并校验 model.tflite
ls                     # model.tflite / charset.txt / model_meta.json / SHA256SUMS
```

把三个文件（`model.tflite`、`charset.txt`、`model_meta.json`）放进 App 的 `app/src/main/assets/` 即可。

## 文件

| 文件 | 大小 | sha256 |
|---|---|---|
| `model.tflite` | 299,056 B | `0a2987d54454a50126157ff1a2737936d8650c1567059d62dcbb27ce97a7bac4` |
| `charset.txt` | 1,251 B | `82ea49ef88847e78a13a170f0ec83f6d3ee2fe4baa1d769b123ce85afa3da0bb` |
| `model_meta.json` | 183 B | `8b4fe9c8d6f98e87d8f39d39834aae07b716dc64f92134790c96000bdc58fd4c` |

> `model.tflite` 是二进制，不进 git（避免历史不可删与 clone 臃肿），由 `fetch.sh` 拉取并**强制校验 sha256**，校验不过直接报错退出。

## 接口（与旧版一致，App 侧零改动）

- 输入 `[1, 32, 320, 1]` float32 灰度，白=1 黑=0
  `(299R+587G+114B)/1000` → 等比缩到高 32 → 左对齐补白到 320 → `/255`，禁止拉伸
- 输出 `[1, 80, 319]` logits，无 softmax，blank = index 0
- `T=80`，`charset_size=319`
- `charset.txt` 为 **319 行版**，必须与 `model.tflite` 成对使用

## 后处理（白捐 1 格，建议加）

解码出整格文字后，载掉首尾的非汉字：

```kotlin
private fun stripEdgeNonHan(s: String): String {
    fun isHan(c: Char) = c in '\u4e00'..'\u9fff'
    var i = 0; var j = s.length
    while (i < j && !isHan(s[i])) i++
    while (j > i && !isHan(s[j - 1])) j--
    return s.substring(i, j)
}
```

真值「音乐」曾被解码为「·音乐」，裁掉首字符后判对。

## 已知限制

评测集只有 1 张真实课表 35 格，统计意义有限。剩余 3 格错均为字贴格线被裁或源件缺字：

| 格 | 真值 | 预测 | 原因 |
|---|---|---|---|
| r4c1 | 地方文化常识 | 地方文化治 | 原扫描件左侧本就缺字 |
| r5c5 | 信息科技 | 信息科乐 | 笔划被格线裁切 |
| r7c5 | 班团队活动 | 团队活动 | 首字压格线 |

训练与实验记录在公开仓 `kcb-ocr` 的 `train/` 目录。
