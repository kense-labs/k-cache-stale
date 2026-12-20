# k-cache-stale

K0684 · 后台刷新缓存 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

有限容量 LRU 缓存，区分新鲜、可返回旧值和完全过期。每键一个后台刷新任务，任务由调用方调度，按缓存实例、键、代次和截止时间接收结果。刷新失败不续期，活跃任务不被淘汰。最多 16 项，每值 4096 字节。供单线程事件循环串行调用，不自行启动线程，不用于授权或证书续期。

## 架构与安装

公开接口与实现位于 [`cache_stale.k`](cache_stale.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import cache_stale;`：

```sh
k add kense-labs/k-cache-stale --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](cache_stale.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：七个读取时刻、四类任务身份及四个完成延迟，检查两次读取只发一个任务、过期不返旧值及迟到写隔离。另测三键淘汰、全忙拒收、失败与跨实例交错。未穷举任意线程或随机标识碰撞。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
