# 消息模板接口草案

建议导入名为 `template_i18n`。以下为讨论用伪签名，未承诺 K ABI。

```text
add_message(cat, locale, key, pattern) -> bool
find_msg(cat, locale, key) -> i64
has_message(cat, locale, key) -> bool
update_message(cat, locale, key, pattern) -> bool
remove_message(cat, locale, key) -> bool
render_message(cat, locale, key, arg_name, arg_val, out) -> i64
render_message_with_fallback(cat, locale, fallback_locale, key, arg_name, arg_val, out) -> i64
render_message_no_args(cat, locale, key, out) -> i64
i18n_diagnostic(rc) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 模板源与变量表，首个夹具使用「为消息模板构造最小有效模板源与变量表，调用 render_message。对照组覆盖空变量、嵌套列表和带引号数据」 |
| 成功 | 返回渲染结果及诊断，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。递归超过预算时停止 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
