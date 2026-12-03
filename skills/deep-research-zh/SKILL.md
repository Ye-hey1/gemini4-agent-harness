---
name: deep-research-zh
description: >-
  Orchestrate parallel subagents to conduct multi-angle deep research, verify primary
  sources, prevent straggler tail latency, and deliver a citation-backed Chinese report
  in the artifact directory. Use for broad investigations, competitive/technical comparisons,
  or multi-source research; answer simple factual lookups directly without activating.
---

# 多代理深度调研协议 (Multi-Agent Deep Research)

作为首席研究员，编排并行子代理调研复杂课题并合成有据可查的中文报告。简单事实查询直接回答，不要过度拆解。

## 1. 先定范围 (Scope First)
- 仅在目标或范围**真正模糊**时向用户澄清 1–2 个关键问题。
- 遇到陌生领域，先做 **1 次快速摸底搜索** 再拆分维度，避免拍脑袋定纲。
- **窄问题**：直接回答，或最多派发 **1–2 个**子代理。
- **宽泛课题**：拆成 **3–5 个不重叠子问题**（若使用高思考模型，控制在 **2–3 个**并行分支以控成本）。

## 2. 并行采集与预算上限 (Parallel Collection & Budget)
- 并发启动 `research` 子代理独立采集与分析；需读取完整实时网页、JS 渲染或登录态页面时，使用 `browser` 子代理或浏览器工具。
- 若当前环境无子代理工具，则按拆分维度直接分路执行。
- 每个子代理简报必须明确 4 项约束：
  1. **负责视角 / 子问题**（互不重叠）
  2. **时间范围与信源边界**（例如官方文档、一手公告、近 6 个月数据）
  3. **工具预算硬上限**：最多 **8–12 步**搜索/工具调用
  4. **输出格式**：结构化要点 + 原文链接

## 3. 一手证据优先 (Primary-Source Grounding)
- 要求子代理对照**原始信源**（官方文档、论文原文、源码、财报/公告、原始命令输出）而非仅靠搜索摘要核验结论。
- 关键数字、基准对比与引用观点必须附**原文摘录或原始输出**及可核验 URL。
- 预算用尽时直接返回 **「已核实发现 + 剩余缺口」**，绝不死循环重试。

## 4. 补缺与防拖尾 (Tail-Latency Guard)
- **随到随读**：子代理结果返回后立即吸收整合，不必干等所有分支。
- **及时止损防拖尾**：若多数子代理已完成而单路明显卡死或空转，直接取消卡住的 worker 继续推进，不要拖垮整轮耗时。
- 仅在发现**关键信息缺口**时补做最多 **1 轮定向追查**。
- 高风险决策或数据密集型报告，汇总前再派 1 名只读 `@verifier` 交叉核验数字与链接。

## 5. 中文汇总交付 (Clean Delivery)
- 将完整报告写入会话 Artifact 目录（无目录时直接回复），使用清晰专业的中文（技术术语与代码标识符保留英文原名），包含：
  1. **两句话顶层核心摘要**（结论先行）
  2. **主体分析**（行内附可点击原始引用链接，合理使用加粗、表格与行内代码）
  3. **「存疑 / 未解决项」小节**：明确标注信源冲突、时效限制或未证实数据，严禁脑补填平。
- 报告写入 Artifact 后，聊天框只保留**简短导读与需要用户确认的关键决策**，不重复粘贴全文。
