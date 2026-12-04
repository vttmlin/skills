---
name: dev-implement
description: dev-workflow 的开发阶段：主代理为每个 change 组建一个 agent team（dev-team-lead），团队按 tasks.md 分组、按难度给 dev-agent 定模型和 effort，在独立 worktree 里按 TDD + ub-mode 并行实现，合并回 change 分支并通过独立验收。Use when change 已经审批通过，需要开始或继续实现。
---

# dev-implement

先读 [../dev-workflow/references/conventions.md](../dev-workflow/references/conventions.md) 和 [../dev-workflow/references/organization.md](../dev-workflow/references/organization.md)。

本阶段是三级结构真正展开的地方：主代理 `dev-lead` 只管团队，团队负责人 `dev-team-lead` 管成员，成员干活。

## 1. 准备 change 分支（主代理）

派 `dev-ops`：从主干拉出 change 分支 `<n>-<id>`，提交 `design.md` 里定下的 `<owner-only-files>` 改动和跨 change 接口骨架。依赖其他 change 的，从被依赖 change 的骨架提交拉分支。没有依赖的 change 可以并行准备。

## 2. 组队（主代理）

1. 把 `<max-agents>` 分成各团队的 dev-agent 配额：同时进行的团队平分，难度高的团队可以多分；配额之和不超过 `<max-agents>`。
2. 为每个 change 派一个 `dev-team-lead`，名称 `team-<id>`，brief 按 [references/team-brief.md](references/team-brief.md) 填。effort 按拆分时的难度预估：默认 `high`，跨模块或接口复杂用 `xhigh`。
3. 没有依赖的团队同时派出；有依赖的，等被依赖的团队完成骨架之后再派（骨架在第 1 步已经提交，通常可以同时派）。
4. 不要轮询团队，等完成通知。

**降级为二级**：快速通道（一个 change，分组后只有一组），或者团队回报「无法派发 subagent」时，主代理不派 `dev-team-lead`，按 `dev-team-lead` 定义里的步骤亲自调度 `dev-agent`、`dev-ops`、`dev-reviewer`。

## 3. 团队内部（团队负责人）

见 `dev-team-lead` 的定义：分组 → 定级 → `dev-ops` 开 worktree → 并行派 `dev-agent`（[references/dev-agent-brief.md](references/dev-agent-brief.md)）→ `dev-ops` 核对范围并合并 → change 级 `<test-all>` → `dev-reviewer` 做 spec 验收 → 汇报。

## 4. 收件（主代理）

每个团队回报后：

1. 处理它上报的范围外改动请求、需求疑问、跨 change 问题：能当场决定的当场决定，不能决定的问用户。
2. 决定之后需要该团队继续的，按 organization.md 的「会话重用」用 `SendMessage` 发给 `team-<id>`，不要另派新团队。
3. 团队上报 opus / xhigh 仍失败的，按 organization.md 的升级规则处理。

## 出口

每个 change 分支的测试都通过，spec 验收通过；`tasks.md` 除最后的验证项外全部勾选。输出状态报告（含「可重用」的团队名称）后，转交 `dev-test`。
