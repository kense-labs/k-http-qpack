# k-http-qpack

K0437 · 动态头表 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

RFC 9204 QPACK 动态头表：插入计数、Base 相对/后置索引解析、阻塞流上限控制及表容量淘汰。

## 架构与安装

根门面 [`http_qpack.k`](http_qpack.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import http_qpack;`：

```sh
k add kense-labs/k-http-qpack --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](http_qpack.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：Required Insert Count、Delta Base 符号/值、阻塞流额度与相对索引越界组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
