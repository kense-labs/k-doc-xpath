# k-doc-xpath

K 语言的节点路径查询库。**实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

在无属性的 XML 子集上查询绝对元素路径，返回首个匹配的原始 XML。支持自闭合，不支持谓词、通配符或命名空间。

## 使用

```k
import doc_xpath from "kense-labs/k-doc-xpath@main";
```

[实际接口](doc_xpath.k) · [端到端调用示例](tests/e2e.k) · [有限域验证与反例](verification/README.md)

```sh
k run tests/e2e.k
k run verification/model.k
```

验证域为二级标签查询 8×8，检查子树范围和失败输出保留。 [原始设计](DESIGN.md)、[接口提案](API.md)与[验收规划](ACCEPTANCE.md)用于追踪后续工作，未覆盖的能力不计为已实现。
