# 有限域契约验证

- 实现提交 `6911b8149995cac886d4f5960833f8abf561e3d4`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为有限容量 LRU 缓存，区分新鲜、可返回旧值和完全过期。每键一个后台刷新任务，任务由调用方调度，按缓存实例、键、代次和截止时间接收结果。刷新失败不续期，活跃任务不被淘汰。最多 16 项，每值 4096 字节。供单线程事件循环串行调用，不自行启动线程，不用于授权或证书续期。
- [独立判据及枚举](model.k) 生成 112 个观察值，期望为真的有 15 个，为假的有 97 个。
- 输入边界为七个读取时刻、四类任务身份及四个完成延迟，检查两次读取只发一个任务、过期不返旧值及迟到写隔离。另测三键淘汰、全忙拒收、失败与跨实例交错。未穷举任意线程或随机标识碰撞。
- 契约文件 SHA-256 为 `c5add5371434a7d24711653704b4db495fe3ce86476db119efd70bc363e96fc5`。

## 结果

```text
states: 223 generated, 112 distinct, 0 left on queue, depth 2
actions (times enabled): Done=111 Evaluate=111
VERDICT: PASS
states: 225 generated, 113 distinct, 0 left on queue, depth 2
actions (times enabled): Done=112 Evaluate=112
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `now < s.expires` 改为 `now <= s.expires` 后，第 80 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
