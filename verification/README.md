# 有限域契约验证

- 实现提交 `a8a75887a9bf06a3bae70a9134eae2e99c0868d4`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为RFC 2849 LDIF 目录记录解析器，解析多条 dn:/attr: 记录块（按空行分隔）与 # 注释，拒绝缺失 dn: 首行的畸形记录。
- [独立判据及枚举](model.k) 生成 25 个观察值，期望为真的有 7 个，为假的有 18 个。
- 输入边界为覆盖单/多条目、注释行、缺失 dn: 与非法属性行共 24 组样本。
- 契约文件 SHA-256 为 `fc48a203acc2ddd6f5cd6e3b030ea577978128e7aaa0b3c76823c2e64f3fd244`。

## 结果

```text
states: 49 generated, 25 distinct, 0 left on queue, depth 2
actions (times enabled): Done=24 Evaluate=24
VERDICT: PASS
states: 51 generated, 26 distinct, 0 left on queue, depth 2
actions (times enabled): Done=25 Evaluate=25
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `                if !cur_dn_ok {` 改为 `                if false {` 后，第 3 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
