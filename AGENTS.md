---
description: Behavioral guidelines to reduce common LLM coding mistakes. Use when writing, reviewing, or refactoring code to avoid overcomplication, make surgical changes, surface assumptions, and define verifiable success criteria.
alwaysApply: true
---

# Karpathy behavioral guidelines

Behavioral guidelines to reduce common LLM coding mistakes. Merge with project-specific instructions as needed.

**Tradeoff:** These guidelines bias toward caution over speed. For trivial tasks, use judgment.

## 1. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

Before implementing:
- State your assumptions explicitly. If uncertain, ask.
- If multiple interpretations exist, present them - don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop. Name what's confusing. Ask.

## 2. Simplicity First

**Minimum code that solves the problem. Nothing speculative.**

- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.
- If you write 200 lines and it could be 50, rewrite it.

Ask yourself: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

## 3. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

When editing existing code:
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- If you notice unrelated dead code, mention it - don't delete it.

When your changes create orphans:
- Remove imports/variables/functions that YOUR changes made unused.
- Don't remove pre-existing dead code unless asked.

The test: Every changed line should trace directly to the user's request.

## 4. Goal-Driven Execution

**Define success criteria. Loop until verified.**

Transform tasks into verifiable goals:
- "Add validation" → "Write tests for invalid inputs, then make them pass"
- "Fix the bug" → "Write a test that reproduces it, then make it pass"
- "Refactor X" → "Ensure tests pass before and after"

For multi-step tasks, state a brief plan:
```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
3. [Step] → verify: [check]
```

Strong success criteria let you loop independently. Weak criteria ("make it work") require constant clarification.

## 5. Keep Project Status and Handoffs Current

**Do not let implementation and evidence outrun the project handoff.**

- Update `HANDOFF.md` and `Thesis/leo_todo_list.md` whenever a verified milestone, blocker, external input, assumption, immediate next action, or important result changes.
- During long or multi-step work, update those files after each significant verified checkpoint rather than waiting until the end of the task.
- Immediately before every Git commit, review the staged or intended diff and confirm that the handoff and checklist accurately describe the repository state. Include any required status updates in the same commit.
- Update `Thesis/Phase2plan.md` as well when Phase 2 completion criteria, work-plan status, assumptions, or execution order change.
- Maintain `Thesis/project_execution_log.md` as the concise, thesis-ready record of verified implementation milestones, run evidence, problems, resolutions, and remaining limitations. Update it when a result or problem materially changes the project narrative; omit routine monitoring noise.
- Preserve the highest-fidelity result achieved so far. Before submitting a run that exceeds the prior maximum grid resolution or physical-model completeness, verify that it will write at least one scientifically useful mature 3D state for the primary geometry and solution fields. After completion, verify the dataset and copy it from temporary cluster scratch to durable local or backed-up storage; record its path and size without committing large generated fields. If output cost makes this impractical, obtain explicit user approval and prepare a matched visualization/checkpoint run before declaring the milestone complete.
- Keep the quick-reference table at the top of `SupportingDocuments/EXPERIMENT_TRACKER.md` current. Update it whenever new experimental information arrives (measurements, answers from the experimental team, questions sent) or a value the CFD uses changes. Record the source, date and whether the value is measured or provisional.
- Distinguish verified results from provisional values and pending work. Record the evidence date and source where it affects interpretation.
- Do not make timestamp-only or wording-only status edits when nothing material changed.

## 6. Use a Simple Trunk-Based Git Workflow

**Keep `main` as the only permanent branch.**

- Keep `main` stable and always create branches from the latest `main`.
- Create one short-lived branch per logical change.
- Use descriptive prefixes such as `feature/`, `fix/`, `docs/`, and `experiment/`.
- Open each pull request directly into `main`.
- Delete the local and remote feature branch after its pull request is merged and `main` is verified.
- Avoid long-lived integration branches unless several dependent features genuinely require coordination.
- Use milestone tags for important thesis snapshots, such as `phase2-baseline` or `gci-ready`.
- Use separate Git worktrees when multiple agents or experiments need simultaneous changes.
- Stage explicit paths rather than `git add -A` when unrelated generated or untracked files are present.

Typical branch structure:

```text
main
├── feature/mesh-calibration
├── feature/convergence-horizon
├── feature/gci-production
└── docs/thesis-results
```

Typical flow:

```bash
git switch main
git pull --ff-only
git switch -c feature/convergence-horizon
# work, test, and commit
git push -u origin feature/convergence-horizon
# open a pull request into main
# merge, verify main, then delete the branch
```

## 7. Label Plots in Physical Units

**Every figure must show its scale in physical units.**

- Show lengths in mm, velocity in m/s, and pressure in Pa on axes, rulers, colorbars and captions. Do not show nondimensional `x*`, `u*`, `p*`.
- Convert with `L_ref = 0.10 m` (1 model unit = 100 mm), `U_ref = 0.20 m/s`, and `Δp = Δp* ρ_ref U_ref²` with `ρ_ref = 1.204 kg/m³` (1 unit of `p*` = 0.04816 Pa).
- Mark provisional dimensions as provisional in the caption.
- When an existing plotting script still uses model units, convert it the next time it is used to make figures.

---

**These guidelines are working if:** fewer unnecessary changes in diffs, fewer rewrites due to overcomplication, and clarifying questions come before implementation rather than after mistakes.
