# k-cache-stale

K0684 · 后台刷新缓存 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

有限容量 LRU 缓存，区分新鲜、可返回旧值和完全过期。每键一个后台刷新任务，任务由调用方调度，按缓存实例、键、代次和截止时间接收结果。刷新失败不续期，活跃任务不被淘汰。最多 16 项，每值 4096 字节。供单线程事件循环串行调用，不自行启动线程，不用于授权或证书续期。

## 使用与验证

在消费项目运行 `k add kense-labs/k-cache-stale` 和 `k lock`，然后在源码中使用 `import cache_stale;`。

[实现](cache_stale.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

七个读取时刻、四类任务身份及四个完成延迟，检查两次读取只发一个任务、过期不返旧值及迟到写隔离。另测三键淘汰、全忙拒收、失败与跨实例交错。未穷举任意线程或随机标识碰撞。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
