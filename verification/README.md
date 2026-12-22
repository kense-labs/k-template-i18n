# 有限域契约验证

- 实现提交 `4e046dbc1969dc821592f3ab315ad5ba40056170`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为国际化消息模板渲染器，支持语言目录查找、回退默认语言 (en) 与 {name} 占位符替换，拒绝未知消息键。
- [独立判据及枚举](model.k) 生成 23 个观察值，期望为真的有 11 个，为假的有 12 个。
- 输入边界为覆盖命中目标语言、回退 en 语言、缺失消息键与未闭合占位符共 24 组样本。
- 契约文件 SHA-256 为 `7dc4c6d053ac0824f7fec641edb15d4a9d5a5a3099eab673f8168356df89d4cd`。

## 结果

```text
states: 45 generated, 23 distinct, 0 left on queue, depth 2
actions (times enabled): Done=22 Evaluate=22
VERDICT: PASS
states: 47 generated, 24 distinct, 0 left on queue, depth 2
actions (times enabled): Done=23 Evaluate=23
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `        msg_idx = find_msg(cat, fallback_locale, key);
        fb = true;
    }
    if msg_idx < 0 {` 改为 `        msg_idx = find_msg(cat, fallback_locale, key);
        fb = true;
    }
    if false {` 后，第 4 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
