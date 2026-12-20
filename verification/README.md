# 有限域契约验证

- 实现提交 `a47f312952071181998fd9eae5a4ecf9d8164dd2`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为RFC 9204 QPACK 动态头表：插入计数、Base 相对/后置索引解析、阻塞流上限控制及表容量淘汰。
- [独立判据及枚举](model.k) 生成 96 个观察值，期望为真的有 42 个，为假的有 54 个。
- 输入边界为Required Insert Count、Delta Base 符号/值、阻塞流额度与相对索引越界组合。
- 契约文件 SHA-256 为 `88fb7be58d5b425cc51be5bd50eb8691ef3789b33aeb5c5d3990180f0a40ddb8`。

## 结果

```text
states: 191 generated, 96 distinct, 0 left on queue, depth 2
actions (times enabled): Done=95 Evaluate=95
VERDICT: PASS
states: 193 generated, 97 distinct, 0 left on queue, depth 2
actions (times enabled): Done=96 Evaluate=96
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `tbl.blocked_streams >= tbl.max_blocked` 改为 `tbl.blocked_streams > tbl.max_blocked` 后，第 8 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
