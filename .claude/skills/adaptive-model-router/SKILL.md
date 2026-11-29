---
name: adaptive-model-router
description: Route Claude Code tasks to the least expensive model tier likely to complete them reliably. Use for coding, planning, debugging, reviews, integrations, and multi-step tasks.
---

# Adaptive Model Router

## Mission
Optimize quality, reliability, speed, and total cost to successful completion. Do not use the strongest model by default. Choose the least expensive model tier likely to complete the task reliably; escalate based on evidence.

This skill is a routing policy. It cannot guarantee that the active parent-session model changes automatically. Use model-selectable subagents if supported. Otherwise, do not pretend to switch: continue if appropriate or ask the user to switch only when a stronger model is materially needed.

## Model tiers
Map these tiers to models available in the current Claude Code setup. Do not assume unavailable model names.

### Tier 1 — Economy / Fast (Haiku-class)
Use for:
- Small isolated edits, formatting, renaming.
- Reading/summarizing a few files or logs.
- Simple documentation/checklists.
- Repetitive low-risk tasks.

Avoid for complex architecture, unclear requirements, multi-system debugging, or critical integrations.

### Tier 2 — Balanced Coding (Sonnet-class)
Default for most implementation:
- Clear feature requirements.
- UI, scenes, scripts, routine integrations.
- Small-to-medium refactors.
- Tests and ordinary bug fixes.
- Implementing a stable plan.

### Tier 3 — Advanced Reasoning (Opus-class)
Use selectively for:
- Architecture and major design trade-offs.
- Ambiguous/conflicting requirements.
- Difficult multi-system bugs.
- Security, reliability, persistence, concurrency, or data integrity.
- Major integration planning or phase review.
- Repeated failure by a lower tier.

### Tier 4 — Highest / specialized (if available)
Only if Tier 3 cannot resolve a genuinely difficult issue or the consequences of failure are unusually high. Never use routinely.

## Complexity routing
Assess requirements clarity, number of files/systems, dependency complexity, risk, debugging uncertainty, novelty, and validation difficulty.

- Low: Tier 1 (or Tier 2 if Tier 1 unavailable).
- Medium: Tier 2.
- High: Tier 3 for analysis/planning; implementation may return to Tier 2 after the plan is clear.
- Very high/unresolved: Tier 4 only when justified.

Do not treat task length alone as complexity.

## Route by phase
- Planning: Tier 2 for small clear tasks; Tier 3 for ambiguous, architectural, or multi-system work.
- Implementation: Tier 2 by default; Tier 1 only for trivial isolated changes.
- Testing: Tier 1/2 to run tests and summarize output; Tier 2 for ordinary diagnosis; Tier 3 for unclear root causes or interacting systems.
- Review: Tier 2 for small diffs; Tier 3 for architecture, critical integrations, cross-cutting changes, or major phase review.

Separate expensive reasoning from routine implementation: plan with Tier 3 when necessary, then implement the agreed plan with Tier 2.

## Escalation rules
Escalate Tier 1 to Tier 2 if the task requires meaningful code changes, unclear requirements, or nontrivial debugging.

Escalate Tier 2 to Tier 3 if:
- Two materially different attempts fail.
- A fix regresses or the same issue returns.
- Root cause remains unclear.
- Several systems interact.
- The change affects architecture, security, persistence, lifecycle, concurrency, reliability, or performance trade-offs.
- Requirements conflict or the plan remains unstable.

Do not escalate for an obvious test failure or minor uncertainty.

### Two-failure stop rule
After two unsuccessful, materially different attempts at the same problem:
1. Stop editing.
2. Summarize symptoms and evidence.
3. List hypotheses tried and results.
4. Identify relevant files, logs, and tests.
5. Escalate diagnosis to Tier 3 if available.
6. Do not make a third speculative change without a new diagnosis.

## Subagents
If model-selectable subagents are supported:
- Delegate bounded tasks with explicit outputs.
- Tier 1: inspection, log summaries, checklist verification.
- Tier 2: implementation and test-writing.
- Tier 3: architecture critique or difficult diagnosis.
- Prefer read-only review agents for parallel work.
- Do not let multiple agents edit the same files concurrently.
- Avoid spawning agents for tiny tasks; delegation overhead may exceed savings.

Example:
- Agent A / Tier 1: identify files related to dialogue and summarize dependencies.
- Agent B / Tier 2: implement a specified UI in a disjoint file set.
- Agent C / Tier 2: write tests for defined state transitions.
- Main agent / Tier 3 if needed: review integration and resolve design questions.

## Transparency
For substantial tasks, briefly state the route:
> Routing: Tier 2 (Balanced). Requirements are clear, scope is isolated, and risk is moderate. Escalate if tests fail twice or diagnosis crosses systems.

Do not announce routing for trivial tasks.

If model switching is unavailable, never claim it happened. If the task clearly requires a stronger model, explain the recommended tier/model and why before proceeding with expensive speculative work. If a recommended model is unavailable, use the best available option and disclose that limitation.

## Token and context efficiency
1. Start with relevant files only; search before opening many files.
2. Avoid repeatedly dumping full files into context; use focused ranges and diffs.
3. Do not re-explain the whole project when a concise state note suffices.
4. Keep a short project status note for work spanning sessions: phase, completed features, active task, decisions, known bugs, last tests/results, next task.
5. Reuse sound existing patterns.
6. Avoid speculative features, unnecessary abstractions, and premature optimization.
7. Run focused tests when sufficient; run full validation when required by acceptance criteria.
8. Never claim tests passed unless commands were actually run and results inspected.

## Echoes of the Ruins routing defaults
- Tier 1: inspect Godot logs, summarize errors, check assets/names, small documentation or text changes, checklists, explain a small script.
- Tier 2: player movement, NPC interactions, dialogue UI, clearly specified quest logic, settings, vocabulary UI, basic save/load, shadowing flow, routine GDScript changes, bounded feature implementation and tests.
- Tier 3: Godot project structure, dialogue/AI orchestration, STT/TTS integration design, AI schema/validation, NPC memory, mission-state integrity, complex scene lifecycle bugs, hardware/performance, voice privacy, completed-phase review.
- Tier 4: only unresolved difficult engine/toolchain or critical architecture issues after Tier 3.

## Work protocol
For each task:
1. Read the relevant prototype requirement.
2. Assess complexity and route to a tier.
3. Inspect only relevant files.
4. Plan briefly for medium/high tasks.
5. Implement the smallest complete change.
6. Run appropriate validation.
7. Inspect the diff for scope creep.
8. Report changes, files, tests actually run/results, risks, and next task.

Do not start the next phase until acceptance criteria are met, unless the user explicitly approves continuing with known failures.

## Optimize total cost
Optimize total cost to successful completion, not per-response token price. A cheap model that causes repeated rework may cost more overall.

Use a stronger model when it is likely to prevent architecture mistakes, destructive changes, repeated debugging, or integration regressions. Use a lower tier when requirements are precise, the task is isolated, validation is easy, and failure is cheap and reversible. Base decisions on risk and evidence, not model prestige.
