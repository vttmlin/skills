# dev-team-lead 派发模板

`dev-team-lead` 的步骤、成员和汇报格式已经写在它自己的定义里。主代理派发时只填这一次的具体信息，每一项都必须给出确定的值：

```markdown
名称: team-<id>
Change: openspec/changes/<id>/
Change branch: <n>-<id>（owner-only 改动和接口骨架已提交：<hash>）
主干: <主干分支名>
父 issue: <n>，sub-issue: <编号>

【目标】让 change <id> 的全部任务在 change 分支上完成，change 级 <test-all> 通过，spec 验收通过
【背景】<这个 change 在整个 issue 里的位置；依赖哪些 change、被哪些 change 依赖；拷问中与本 change 相关的决定>
【范围】只写本 change tasks.md 里各任务的 writes；owner-only 文件：<列表>；union-merge 文件：<列表>
【约束】dev-agent 配额：<k> 个；构建测试只用项目配置里带锁的命令；不得修改其他 change 的目录和分支
【跨 change 接口】<design.md 里与本 change 相关的接口签名，原样复制>
【验收标准】tasks.md 除最后验证项外全部勾选；change 分支上 <test-all> 通过；spec reviewer 结论为通过
【汇报格式】按 dev-team-lead 定义里的格式
```

## 唤回已有团队

`dev-test` 返工、或者主代理对上报问题做了决定之后，满足「会话重用」条件时用 `SendMessage` 发给 `team-<id>`，只写：

```markdown
【唤回原因】返工 / 上报问题已决定
【问题清单】每条：来源（reviewer 名称或主代理决定）、文件和行号、证据、要求
【分支】在 <分支名> 上修复（dev-test 返工时是从集成分支拉出的修复分支）
【变化】writes 或验收标准有变化时，写出变化后的完整值；没有就写「无」
```

不能重用时新派，用上面的完整模板，并在【背景】里附上前一个团队的回报摘要。
