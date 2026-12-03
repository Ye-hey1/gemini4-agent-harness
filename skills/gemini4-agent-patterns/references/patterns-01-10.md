# Detailed Reference: 10 Gemini 4 Agent Design Patterns

Synthesized reference covering architecture flow, Gemini 4 model & thinking-level assignments, trade-offs, ADK workflow shapes, API guardrails, and starter prompts.

---

## 01 · Single Agent
- **Subtitle**: Start with one agent and a loop.
- **Flow**: `User request → Agent (ReAct: Thought → Action → Observation loop + Session state) ↔ Tools (MCP, SQL, REST, Files/PDF, Search) → Structured Response`. Add Neon planner on demand only when one prompt cannot hold the plan.
- **Team**:
  - Agent: `Gemini 4 Hydrogen (HIGH)` — everyday coding and agentic workflows.
  - Planner on demand: `Gemini 4 Neon (HIGH)` — multi-step planning when scope outgrows one prompt.
- **ADK Workflow**: Single agent + tools (`Cloud Run / Agent Platform`). **Cost grows with**: tool calls per answer.
- **Use for**: Support lookup, research synthesis, SQL Q&A, ReAct re-planning.
- **Gemini 4 Rule**: Return PDFs/images/audio/video inside `FunctionResponse` (not a new user turn). Use `response_schema`; `temperature`, `top_p`, `top_k` are ignored.
- **Starter Prompt**:
  > You are a single support agent on Gemini 4 Hydrogen. Tools: `get_order(id)`, `search_policy(query)`, `create_ticket(summary)`. Think, call one tool, read the result, repeat. Stop after 6 tool calls or as soon as you can answer. Never invent an order status: if a tool fails twice, say so and open a ticket. Answer as JSON with `answer`, `sources`, and `next_step`.

---

## 02 · Sequential
- **Subtitle**: A fixed pipeline, one agent per stage.
- **Flow**: `Raw input → 1. Extract (Hydrogen LOW) → [response_schema] → 2. Clean (Hydrogen LOW) → [response_schema] → 3. Enrich (Hydrogen MEDIUM) → [response_schema] → 4. Load (Hydrogen LOW) → Output + run report`. Fixed order in workflow code; no model routing.
- **ADK Workflow**: Graph workflow (`Cloud Run job or service`). **Cost grows with**: number of stages.
- **Use for**: Document ETL, invoice processing, transcribe→summarize→translate, fixed compliance checks.
- **Gemini 4 Rule**: Pass state between stages as `response_schema` JSON, never free text. Run bulk stages on Hydrogen `LOW` and reserve `MEDIUM` for the single stage that must reason.
- **Starter Prompt**:
  > Build a 4-stage sequential pipeline on Gemini 4 Hydrogen: extract, clean, enrich, load. For each stage give the input schema, output schema, thinking level, and one test case. Stages pass JSON only. If a record fails validation, stop and report the stage and record id. No stage may call a model to decide order.

---

## 03 · Parallel
- **Subtitle**: Fan out, then gather once.
- **Flow**: `Input → Deterministic fan-out in code → [Sub-agent 1..N (Hydrogen MEDIUM, each writes one key to session state)] → Gather + Synthesize (Neon HIGH, resolves conflicts) → Combined JSON`. Optional `Carbon HIGH` branch for one deep sub-task.
- **ADK Workflow**: Graph or dynamic workflow (`Cloud Run / Agent Platform`). **Cost grows with**: sub-agents per input.
- **Use for**: Multi-facet feedback analysis, parallel due diligence (legal/finance/market), vendor scoring, multi-source data pulls.
- **Gemini 4 Rule**: Inside one agent, parallel `functionCall` parts go in one model turn and all `FunctionResponse` parts return in one user turn with matching `id`, `name`, and order (else HTTP 400). Only the first `functionCall` carries `thought_signature`.
- **Starter Prompt**:
  > Run a parallel analysis of this input. Four Gemini 4 Hydrogen sub-agents on MEDIUM: sentiment, keywords, category, urgency. Each returns JSON with a value and an evidence quote. Then Gemini 4 Neon on HIGH merges them into one record, flags conflicts between agents, and states which one it trusted and why.

---

## 04 · Loop
- **Subtitle**: Repeat the sequence until the goal is met.
- **Flow**: `Task + target state → Step A (act, Hydrogen MEDIUM) → Step B (run checks, Hydrogen MEDIUM) → Exit condition met? (goal state or max iterations) → [no: loop back with attempt count in session state] / [yes: optional Exit Judge (Neon LOW or plain code)] → Final state + attempt log`.
- **ADK Workflow**: Dynamic workflow (`while` loop). **Cost grows with**: iterations until exit.
- **Use for**: Fix-until-green tests, queue draining, rule conformance loops, zero-error data cleanup.
- **Gemini 4 Rule**: Enforce the hard iteration cap in code, not only in the prompt. Set Hydrogen to `MEDIUM` on latency-sensitive tool turns. Remember reasoning tokens count toward `max_output_tokens`.
- **Starter Prompt**:
  > Loop on this repo. Step A edits code for the failing test. Step B runs `npm test` and returns pass/fail with the last 20 lines. Repeat until every test passes or after 5 attempts. Never delete, skip, or weaken a test. After attempt 5, stop and report what still fails and your best diagnosis.

---

## 05 · Review and Critique
- **Subtitle**: A second model checks it first.
- **Flow**: `Request → Generator (Hydrogen HIGH) → draft → Critic (Carbon HIGH or Neon XHIGH, read-only, runs Test runner + checks Policy docs) → [APPROVE] or [REVISE → loop back; after 2 rejections → escalate to human]`.
- **ADK Workflow**: Graph workflow with a revise edge. **Cost grows with**: revise rounds.
- **Use for**: Code + security audit, source-grounded summaries, brand/legal copy checks, production SQL review.
- **Gemini 4 Rule**: Run the critic on a **different model** than the generator to avoid shared blind spots. Let the critic read and run tests, never edit. `Carbon HIGH` is recommended for vulnerability discovery and multi-file engineering.
- **Starter Prompt**:
  > You are the critic on Gemini 4 Carbon (HIGH). Check the generator's code: run the tests, look for injection and leaked secrets, compare against the spec. Answer `APPROVE`, or `REVISE` with a numbered list of exact fixes (each with file and line). You may not edit code. Two `REVISE` rounds at most, then escalate to a human.

---

## 06 · Iterative Refinement
- **Subtitle**: Improve one draft, pass by pass.
- **Flow**: `Long/hard goal → Session state (draft vN) ↔ Writer (Carbon MEDIUM, rewrites draft) → Reviewer (Neon HIGH, scores + writes notes back to state) → Exit when score >= quality bar OR pass == max passes → Optional Formatter (Hydrogen LOW) → Polished draft + score history`.
- **ADK Workflow**: Dynamic workflow + session state. **Cost grows with**: passes × draft length.
- **Use for**: Large code changes, detailed project plans, long-form technical writing, architecture design docs with trade-offs.
- **Gemini 4 Rule**: Carbon foreground segments return up to 65,536 tokens streaming (32,768 non-streaming). Use `continuation_token` or `background=true` on `v1beta1` for long decodes up to 1,048,576 tokens. Never change model, `system_instruction`, or function declarations mid-decode (HTTP 400).
- **Starter Prompt**:
  > Refine the design doc in state. Gemini 4 Carbon (MEDIUM) rewrites it from Neon's notes. Gemini 4 Neon (HIGH) scores it 1–10 on correctness, completeness, and clarity with the 3 most important fixes. Stop at score >= 8 or after 4 passes. Keep a changelog of what each pass changed.

---

## 07 · Coordinator
- **Subtitle**: One model routes, specialists do the work.
- **Flow**: `Free-text input → Coordinator/Router (Neon LOW, classifies intent) → calls exactly one Specialist (Hydrogen MEDIUM owning its own tool, or Carbon HIGH for deep branch) → result returned (re-route once if misclassified)`.
- **ADK Workflow**: Collaborative coordination (ADK auto-creates delegation tools per sub-agent). **Cost grows with**: routing call + specialist.
- **Use for**: Customer support triage, IT helpdesk, sales ops routing, unified internal tool front door.
- **Gemini 4 Rule**: Routing is classification — put Neon on `LOW`, saving `HIGH` for specialists that plan multi-step work.
- **Starter Prompt**:
  > You are the coordinator on Gemini 4 Neon (LOW). Classify each message as `order_status`, `return`, `refund`, or `other`. Call exactly one specialist with the order id and user text. If the specialist says the intent was wrong, re-route once. For `other`, ask one clarifying question. Never answer policy questions yourself.

---

## 08 · Hierarchical Decomposition
- **Subtitle**: Break a big goal into layers.
- **Flow**: `Open-ended goal → Root (Neon XHIGH: goal + plan only) → Sub-coordinators/Leads (Neon HIGH or Carbon HIGH: branch + previous_interaction_id) → Leaf Workers (Hydrogen HIGH: one scoped step + its files) → results flow back up to Root synthesis`.
- **Guardrail**: Cap depth at **<= 3** and children per node at **<= 4**.
- **ADK Workflow**: Collaborative coordination, nested (`Cloud Run / GKE`). **Cost grows with**: levels × children.
- **Use for**: Full research projects, market reports, multi-service migration plans, deep due diligence.
- **Gemini 4 Rule**: Hand work down on one stored conversation: create Neon's turn with `store=True`, then call downstream agents with `previous_interaction_id` so context is not resent.
- **Starter Prompt**:
  > You are the root on Gemini 4 Neon (XHIGH). Turn the goal into a tree: 3 levels max, 4 children per node max. For each leaf give owner model, inputs, output format, and done check. Leads use Neon or Carbon; leaves use Hydrogen. Show the tree first and wait for my OK before any agent runs.

---

## 09 · Swarm
- **Subtitle**: Experts debate until they converge.
- **Flow**: `Ambiguous problem → Dispatcher (Neon LOW: picks starter & relays to user) → All-to-all expert mesh (e.g. Engineering on Carbon HIGH, Market & Finance on Hydrogen HIGH sharing findings, critiquing, handing off) → Pre-set exit condition (consensus / max rounds / time limit) → Agreed spec + written trade-offs`.
- **ADK Workflow**: Collaborative coordination (`Cloud Run / GKE`). **Cost grows with**: agents × rounds.
- **Use for**: Product design under competing constraints, incident post-mortems, strategy trade-offs, debate-heavy research.
- **Gemini 4 Rule**: Give every member the exact same long prefix first (`>= 4,096` tokens) so implicit prompt caching activates (95% discount on cached input).
- **Starter Prompt**:
  > Run a design swarm: market (Hydrogen), engineering (Carbon), finance (Hydrogen). Each posts a first proposal, then critiques the other two. 3 rounds max; stop early on consensus. Output: one spec, the 3 biggest trade-offs, and every still-disputed point with each agent's position.

---

## 10 · Human in the Loop (HITL)
- **Subtitle**: Pause for a person before it counts.
- **Flow**: `Sensitive job → Worker (Hydrogen MEDIUM, e.g. redact/prepare) → Reviewer brief (Neon HIGH: what changed + uncertainties + risks) → Checkpoint (human approve / edit / reject in review UI) → [reject: loop back with notes] / [approve: Release step (Hydrogen LOW)] → Released output + approval record`.
- **ADK Workflow**: Graph workflow + approval step (`Cloud Run + review UI`). **Cost grows with**: review wait time.
- **Use for**: High-value payments, sensitive document releases, anonymized health/PII datasets, subjective creative sign-off.
- **Gemini 4 Rule**: Persist state with `store=True` and resume post-approval via `previous_interaction_id` instead of restarting from scratch.
- **Starter Prompt**:
  > Anonymize this dataset. Gemini 4 Hydrogen (MEDIUM) masks every PHI field and logs each change. Gemini 4 Neon (HIGH) writes a one-page brief: what changed, fields unsure about, re-identification risks. Then STOP and wait. Release nothing until I write `APPROVE`.
