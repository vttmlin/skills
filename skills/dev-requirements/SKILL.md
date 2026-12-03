---
name: dev-requirements
description: dev-workflow 的需求阶段：用 grilling + domain-modeling 拷问到没有遗漏，拆分 sub-issue，为每个 sub-issue 生成 OpenSpec change，并为后续的 agent team 定好分工边界。Use when issue 已经确认要做，需要把需求定下来并产出 change。
---

# dev-requirements

先读 [../dev-workflow/references/conventions.md](../dev-workflow/references/conventions.md) 和 [../dev-workflow/references/organization.md](../dev-workflow/references/organization.md)。输入是 issue 上 `dev-issue` 留下的事实清单。本阶段由主代理 `dev-lead` 负责，不组建 agent team。

## 1. 拷问

1. 主代理调用 `grilling` 和 `domain-modeling` 这两个 skill，以事实清单为起点拷问用户。能从代码里查到答案的问题，派 `dev-scout` 去查，不问用户。
2. 逐项填写 [references/grill-checklist.md](references/grill-checklist.md)。
3. 术语和决定由主代理写成定稿，派 `dev-ops` 写进 `GLOSSARY.md` 和 `docs/adr/`。

完成条件：清单每一项都已填满，并且用户明确说了「没有遗漏」。派 `dev-ops` 把拷问纪要评论到 issue 上。

## 2. 拆分

1. 根据拷问纪要判断是否需要拆分。满足以下任一条件就拆：涉及多个独立能力、涉及多个模块、一句话说不清验收标准。都不满足的，走**快速通道**：只建一个 change。
2. 输出拆分方案，每个 sub-issue 写清：
   - 标题
   - 对应的 change id：一个 sub-issue 只对应一个 change，一个 change 之后由一个 agent team 负责
   - 依赖关系：改同一条 requirement 也算依赖
   - 模块所有权：不同 change 的 `writes` 不能相交，相交说明边界没划好
   - 难度预估：决定这个团队负责人用 `high` 还是 `xhigh`

完成条件：用户确认了拆分方案。之后派 `dev-ops` 按 `issue-tracker.md` 创建 sub-issue，并记录依赖关系。

## 3. 生成 change

1. 没有依赖关系的 change，并行派 `dev-ops` 执行 `/opsx:propose`，每个只写自己的 `openspec/changes/<id>/`；有依赖的按依赖顺序串行生成。brief 里附上拷问纪要和拆分方案中这个 change 的部分。
2. `tasks.md` 按 [references/tasks-format.md](references/tasks-format.md) 的格式写。
3. `design.md` 里要把以下几件事定死：跨 change 的接口签名，以及 `<owner-only-files>` 需要做的所有改动。这两项由主代理亲自审定，它们是团队之间唯一的约定。
4. 让同一个 `dev-ops` 对它的 change 运行 `openspec validate <id> --strict`，有错误就修到通过为止。

完成条件：所有 change 都通过校验，用户一次性审完全部 proposal。

## 出口

输出状态报告后，转交 `dev-implement`。
