---
name: dev-test
description: dev-workflow 的测试阶段：把所有 change 合并到集成分支统一测试，并行审查，交回原 agent team 返工，然后发 PR、归档、清理。Use when 所有 change 都开发完成，需要做集成测试、验收和交付。
---

# dev-test

先读 [../dev-workflow/references/conventions.md](../dev-workflow/references/conventions.md) 和 [../dev-workflow/references/organization.md](../dev-workflow/references/organization.md)。本阶段由主代理 `dev-lead` 负责；返工交回各 change 原来的 agent team。

## 1. 集成

派 `dev-ops` 从主干拉出集成分支 `<n>-integration`，依次合并各 change 分支。遇到冲突时 dev-ops 中止合并并回报，主代理把冲突记为「拆分边界没划好」写进状态报告，然后按冲突文件的 `writes` 归属交给对应团队解决（见第 5 步）；两边都不归属的，派一个 opus 的 `dev-agent` 专门解决这次合并。

## 2. 验证

派 `dev-ops` 在集成分支上依次跑 `<test-all>`、`<build>` 和 `<extra-verify>`；已经配置了 `<quality-tools>` 的，也在这一步只对改动过的文件运行。

## 3. 并行审查

并行派 `dev-reviewer`，全部用全新上下文，prompt 见 [references/reviewer-briefs.md](references/reviewer-briefs.md)：

- 一个 cross-change reviewer
- 一个 code-quality reviewer
- spec reviewer：各团队在开发阶段已经做过。只有在团队回报之后 change 分支又有新提交（比如集成冲突修复）的 change，才再派一个

## 4. 合并判断

主代理按 `writes` 把第 2 步的失败和第 3 步的发现归到各自的 change，并标出哪些是共识、哪些互相冲突、哪些证据不足。证据不足的，派一个 `dev-scout` 只复核这几条，不要凭印象判断。

## 5. 返工

每一轮按 change 并行处理，交给该 change 原来的团队：

1. 满足「会话重用」条件时，用 `SendMessage` 唤回 `team-<id>`，按 [../dev-implement/references/team-brief.md](../dev-implement/references/team-brief.md) 的「唤回已有团队」写法只发问题清单；否则新派 `dev-team-lead`，用完整模板。
2. 团队在原来的组分支和 worktree 上修（团队内部同样优先重用原 dev-agent），合并回 change 分支，跑 change 级测试，回报。
3. 所有团队回报后，派 `dev-ops` 把各 change 分支重新合并进集成分支，重跑第 2 步；新派的 `dev-reviewer` 只复查问题清单里的项。

最多两轮，之后交给用户决定。

## 6. 手动验证

把所有 change 的 `manual-verify` 合并成一张清单，交给用户验证。

完成条件：构建和测试通过，审查没有未决的阻塞项，用户手动验证通过。

## 7. 交付

1. 派 `dev-ops` 用 `pr` skill 写 PR（`<n>-integration` → 主干），并关联父 issue 和所有 sub-issue，合并后自动关闭它们。PR 正文由主代理过目后再提交。
2. PR 合并后，派 `dev-ops` 按依赖顺序逐个执行 `/opsx:archive <id>`，然后执行 `<archive-extra>`。
3. 清理：派 `dev-ops` 删除这个 issue 的所有 worktree，删除已经合并的分支。此后各团队和 dev-agent 都不再重用。

## 出口

PR 已合并，所有 issue 已关闭，所有 change 已归档，worktree 已清空。输出最终状态报告。
