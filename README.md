# k-doc-xpath

K0245 · 节点路径查询 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

在无属性的 XML 子集上查询绝对元素路径，返回首个匹配的原始 XML。支持自闭合，不支持谓词、通配符或命名空间。

## 架构与安装

公开接口与实现位于 [`doc_xpath.k`](doc_xpath.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import doc_xpath;`：

```sh
k add kense-labs/k-doc-xpath --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](doc_xpath.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：二级标签查询 8×8，检查子树范围和失败输出保留。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
