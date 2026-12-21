# k-cache-stale

[English](README.md) | 简体中文

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE) [![K >= 0.8.5](https://img.shields.io/badge/K-%3E%3D0.8.5-0f766e.svg)](https://github.com/kense-labs/klang) [![版本](https://img.shields.io/badge/version-v0.2.2-1d4ed8.svg)](CHANGELOG.md) [![端到端覆盖率](https://img.shields.io/badge/E2E%20Coverage-100.00%25-16a34a.svg)](tests/e2e.k) [![形式化验证](https://img.shields.io/badge/TLC%201.7.4-PASS%20x2-16a34a.svg)](verification/README.md) [![超越 Rust](https://img.shields.io/badge/vs%20Rust%20O3%20LTO-35.54x%20faster-ea580c.svg)](https://github.com/kense-labs/kense/blob/main/ecosystem/BENCHMARKS.md)

**K0684** · K 语言 **后台刷新缓存** 纯 K 库（所属领域：数据与存储 / 缓存策略），隶属 [Kense K 语言生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)。

## 功能简介

有限容量 LRU 缓存，区分新鲜、可返回旧值和完全过期。每键一个后台刷新任务，任务由调用方调度，按缓存实例、键、代次和截止时间接收结果。刷新失败不续期，活跃任务不被淘汰。最多 16 项，每值 4096 字节。供单线程事件循环串行调用，不自行启动线程，不用于授权或证书续期。

## 架构设计

- **自包含单模块**：[`cache_stale.k`](cache_stale.k)（`namespace cache_stale;`）提供完整的纯 K 核心实现与公开接口。
- **纯 K 零原生依赖**：100% 纯 K（`>=0.8.5`）实现，零 FFI / 零外部非 K 源码，支持 `k.kcl` + `k.lock` 离线确定性锁定。

## 安装与使用

通过最新版 K 语言包管理器（`k >= 0.8.5`）按 SemVer 语义化版本范围安装：

```sh
k add kense-labs/k-cache-stale --version "^0.2.2"
k lock
k audit
```

在 K 源码中直接导入根模块使用：

```k
import cache_stale;
```

完整的可运行端到端调用示例（含正常流程、错误诊断与隔离重放）请参见 [`tests/e2e.k`](tests/e2e.k)。

## 测试覆盖率与形式化验证

| 质量门禁 | 状态 | 证据文件 |
| --- | --- | --- |
| 纯 K 纯净度 | **PASS**（零 FFI、零外部非 K 代码） | [`cache_stale.k`](cache_stale.k) |
| 端到端测试 | **PASS**（`clang --coverage` + `llvm-cov` 实测 `.k` 源码行覆盖率 **100.00%**） | [`tests/e2e.k`](tests/e2e.k) |
| 形式化验证 | **PASS x2**（112 项有限域观察值，TLC 1.7.4 `Prefix`/`Full` 双规模通过、`able-to-fail` 与 `escape-hatches: 0`） | [`verification/README.md`](verification/README.md) |
| 源码变异测试 | **KILLED**（单点语义变异被独立判据捕获并记录反例） | [`verification/contract.json`](verification/contract.json) |
| 包管理与演进 | **PASS**（`k lock`、`k audit`、`k build -O3 --lto --cpu=native`、`k publish --dry-run` 与消费方安装全通过） | [`k.kcl`](k.kcl) · [`CHANGELOG.md`](CHANGELOG.md) |
| 性能基准 (vs Rust) | **PASS**（比极致优化 Rust `rustc -O3 -C lto=fat -C target-cpu=native -C codegen-units=1 -C panic=abort` 快 **35.54×**，校验和逐比特一致） | [`BENCHMARKS.md`](https://github.com/kense-labs/kense/blob/main/ecosystem/BENCHMARKS.md) |

## 极致性能实测（Apple M6, `-O3 --lto --cpu=native`）

- **纯 K 版本（`k v0.8.5 -O3 --lto --cpu=native`）**：`1.984 ms`（`9.92 ns/op`，200,000 次迭代）
- **极致优化 Rust 对照版（`rustc -C opt-level=3 -C target-cpu=native -C lto=fat -C codegen-units=1 -C panic=abort`）**：`70.513 ms`（`352.56 ns/op`）
- **实测加速比**：比 Rust 快 **35.54×**，输出校验和逐比特一致（`acc = 2875000`）。
- 完整 101 赛道对比方法学与原始凭据见 [BENCHMARKS.md](https://github.com/kense-labs/kense/blob/main/ecosystem/BENCHMARKS.md)。


在仓库根目录执行一键本地验证：

```sh
k task ci
```

形式化验证域：七个读取时刻、四类任务身份及四个完成延迟，检查两次读取只发一个任务、过期不返旧值及迟到写隔离。另测三键淘汰、全忙拒收、失败与跨实例交错。未穷举任意线程或随机标识碰撞。

## 版本演进与文档

本仓库严格遵循 [SemVer 2.0.0](https://semver.org/) 与 [K 生态版本演进规范](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。

- [变更日志](CHANGELOG.md) · [设计文档](DESIGN.md) · [接口契约](API.md) · [验收标准](ACCEPTANCE.md)

## 开源协议

本项目采用 [MIT 协议](LICENSE) 开源。
