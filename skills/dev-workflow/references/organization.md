# dev-workflow 组织架构

四个阶段 skill 和 `agents/` 下的所有 agent 都按本文件分工。原则沿用 [conventions.md](conventions.md) 的「并行写，排队建，合并验」，再加四条：

1. **管理者不动手**：主代理和团队负责人只拆任务、派活、验收、决策，不写代码、不改文件、不跑构建和测试。
2. **每一层只管直接下属**：只决定直接下属用哪个 agent、什么模型、多少 effort。下属怎么派活由下属决定。
3. **按难度派活**：不按文件数量派。单文件也可能很难，十个文件也可能只是机械替换。
4. **下属都是新人**：每次派活都附完整任务说明，不要转述「上面说过的」结论。

## 三级结构

```
第一级  主代理 dev-lead（主会话）
          │  用户只和它对话：拷问、拆分、拍板、交付
          ├─ dev-ops       杂事：git / gh / openspec 操作、写文档、跑检查
          ├─ dev-scout     只读调研
          ├─ dev-reviewer  跨 change 审查、代码质量审查
          └─ dev-team-lead × N   ← 第二级：agent team，一个 change 一个团队
                │  只管理：分组、定模型和 effort、合并、组织验收、向上汇报
                ├─ dev-agent × k   ← 第三级：在独立 worktree 里按 TDD 实现
                ├─ dev-ops         开 worktree、合并组分支、跑 change 级测试
                └─ dev-reviewer    本 change 的 spec 验收
```

「主 agent 和 agent teams 各自配置一个代理」：第一级的代理是 `dev-lead`，每个 agent team 的代理是 `dev-team-lead`。两者各自在 frontmatter 里写死自己的模型、effort 和可派发的下属；第三级成员不能再派活。

## 角色

| agent | 级别 | 默认模型 / effort | 工具 | 负责 | 能派给 |
|---|---|---|---|---|---|
| `dev-lead` | 1 | fable / xhigh | Agent、SendMessage、Read、Grep、Glob、Skill | 与用户对话、拷问、拆分、给团队分配 change 和配额、集成判断、交付 | dev-team-lead、dev-ops、dev-scout、dev-reviewer |
| `dev-team-lead` | 2 | opus / high | Agent、SendMessage、Read、Grep、Glob | 一个 change 从骨架到 change 分支测试通过、spec 验收通过 | dev-agent、dev-ops、dev-reviewer |
| `dev-agent` | 3 | sonnet / medium | Read、Edit、Write、Grep、Glob、Bash、Skill | 一个任务组：TDD + ub-mode 实现并提交 | 不能派活 |
| `dev-reviewer` | 3 | sonnet / medium | Read、Grep、Glob、Bash（只读命令） | 独立验收和审查，只记录不修改 | 不能派活 |
| `dev-scout` | 3 | sonnet / low | Read、Grep、Glob、Bash（只读命令） | 调研事实，附出处 | 不能派活 |
| `dev-ops` | 3 | opus / medium | Read、Edit、Write、Grep、Glob、Bash、Skill | git 分支 / worktree / 合并、gh、openspec、写文档、跑构建和测试 | 不能派活 |

`dev-lead` 作为主会话时，`Agent(...)` 括号里的类型限制会生效。`dev-team-lead` 作为 subagent 时括号限制不生效，只靠提示词约束「只派三种成员」；`dev-reviewer` 在 change 验收时顺带检查团队有没有越界。

## 投入成本：谁定谁的模型和 effort

派活时用 Agent 工具的 `model` 和 `effort` 参数覆盖下属的默认值。

| 派活方 | 决定 | 不管 |
|---|---|---|
| `dev-lead` | 每个团队负责人用 `high` 还是 `xhigh`；每个团队的 dev-agent 配额 | 团队内部派谁、用什么模型 |
| `dev-team-lead` | 每个任务组派 `dev-agent` 时用哪个模型、哪个 effort | dev-agent 内部怎么做 |

`dev-team-lead` 给任务组定级：

| 任务组难度 | 例子 | model / effort |
|---|---|---|
| 机械 | 批量重命名、按模板补字段、改 import、生成样板测试 | haiku / low（需要少量理解时 medium） |
| 常规 | 单文件改动 | sonnet / low |
| 常规 | 多文件功能、普通重构 | sonnet / medium |
| 偏难 | 复杂多文件修改、中等规模重构 | sonnet / high |
| 难 | 核心算法、并发、协议、跨模块接口实现 | opus / high |
| 疑难 | 上一档已失败，或明显超出常规 | opus / xhigh |

项目可以在 `docs/agents/dev-workflow.md` 的「模型」一节改这张表的默认值（比如没有 fable 时把 dev-lead 换成 opus）。不使用 `max`。

## 嵌套深度与降级

三级结构需要 subagent 能再派 subagent：主会话 → dev-team-lead（第 1 层）→ dev-agent（第 2 层）。

- `dev-install` 在项目 `.claude/settings.json` 的 `env` 里写入 `CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH=2`，作为深度上限兜底；成员的 `tools` 里没有 `Agent`，才是真正的边界。
- **降级为二级**：以下任一情况，`dev-lead` 不派 dev-team-lead，按 dev-team-lead 的步骤亲自调度第三级成员，模型和 effort 仍按上表：
  - 派出的 dev-team-lead 回报「无法派发 subagent」（环境禁用了嵌套，比如深度设成了 1，或者云端会话不认这个变量）；
  - 快速通道：只有一个 change，并且任务分组后只有一组。

## 会话重用

已经派出的 agent 在同一个主会话里仍然可以寻址：用 `SendMessage` 发给它，它带着原来的上下文继续干活，不用重新读 change、重新开 worktree。**能重用就重用，新派一个是例外。**

派发时用固定名称，方便之后寻址：

| 对象 | 名称 |
|---|---|
| change 的团队负责人 | `team-<id>` |
| 任务组的 dev-agent | `<id>-g<k>` |
| 其他成员 | 不需要重用，不必命名 |

同时满足下面几条才重用，否则新派：

1. **同一件事**：同一个 change（团队负责人），或同一个任务组、同一个 worktree（dev-agent）。返工、change 级测试失败修复、spec 验收问题、`dev-test` 的返工都属于同一件事。
2. **档位不变**：升级规则要求换模型或提 effort 时，只能新派（模型和 effort 在派出时固定）。同档重派走重用。
3. **上下文健康**：对方没有用完 `maxTurns`，没有回报上下文接近上限，失败原因不是「来回打转 / 方案越走越偏」这类行为信号（上下文已被带偏）。
4. **还能寻址**：主会话没有重启或压缩掉它的名称。断点续做（`dev-workflow` 判断阶段后）一律新派，用状态报告和 tasks.md 补上下文。

不重用的角色：`dev-reviewer` 每次都用全新上下文，保证验收独立；`dev-scout`、`dev-ops` 任务短，直接新派。

`SendMessage` 不可用（比如团队负责人作为 subagent 拿不到这个工具）时，退回新派，并按最后一段补背景。

重用时消息里只写新增的内容（问题清单、新的决定、要改的范围），不要重复原 brief；但 `writes` 或验收标准有变化时，把变化后的完整值写出来。

新派替代旧 agent 时，在 brief 的【背景】里写清前一个 agent 做到了哪、为什么换人，附上它的回报摘要。

## 任务说明模板

派给任何 agent 都按这个格式。`dev-agent` 另有更具体的模板，见 `dev-implement` 的 `references/dev-agent-brief.md`。

```
【目标】要做什么，一两句话
【背景】为什么做，与整体任务的关系
【范围】允许修改的文件/目录；禁止修改的部分
【约束】技术栈、代码风格、依赖限制、构建命令必须带锁
【验收标准】可检查的具体条件：测试命令、预期行为
【汇报格式】见下
```

## 汇报格式

所有成员只交摘要，不交过程：

```
【状态】完成 / 部分完成 / 阻塞
【做了什么】
【验收结果】跑了哪些检查、结果
【遇到的问题】区分：环境问题 / 需求问题 / 其他
【修改的文件】
【需要上级决定的事】没有就写「无」
```

## 失败与升级

**失败 = 交付物没有达到派活时写好的验收标准。** 所以派活前必须先写验收标准。

不算失败（不计次数、不换人）：

- 环境问题：网络、依赖、权限、配置缺失 → 派 dev-ops 修，修不了上报。
- 需求问题：模糊、矛盾、缺信息 → 退回上级；到 dev-lead 这一级就问用户。

算失败：

- 硬失败：构建报错、测试不通过（包括原本通过的旧测试）、lint 或类型检查报错。
- 验收失败：dev-reviewer 判不通过、写了 `writes` 之外的文件、实现与 spec 不符。
- 行为信号：同一处来回改、谎报完成、`maxTurns` 用尽、方案越走越偏。

升级（每一级只在自己的权限内升级）：

1. 同一任务组失败 1 次 → 同档重派：满足「会话重用」条件时用 `SendMessage` 把问题清单发给原 agent，否则新派。
2. 再失败 → 提高 effort。
3. 再失败 → 换模型：haiku → sonnet → opus（high → xhigh）。
4. opus / xhigh 仍失败 → dev-team-lead 上报 dev-lead。
5. dev-lead 判断原因：拆分边界或接口设计有问题 → 回到 `dev-requirements` 改 change；单个问题太难 → 停止，整理现状交给用户，不再重试。dev-lead 也可以把该团队负责人提到 `xhigh` 重派一次。

`dev-test` 的返工轮数上限（两轮）不变，与上面的升级次数分开计。

## 试运行时重点观察

1. 团队负责人是否按难度定级，还是什么都给 opus（成本偏高）。
2. 派活的 brief 是否完整，验收标准能不能直接拿来检查。
3. 返工时是否优先重用了原团队和原 dev-agent，重用后有没有因为上下文被带偏而反复失败。
4. dev-reviewer 是否基于 diff 下结论，而不是复述执行者的汇报。
5. 各 agent 的 `maxTurns` 是否合适：太小频繁中断，太大浪费。

结果反馈用 `dev-feedback`。
