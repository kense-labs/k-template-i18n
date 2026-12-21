namespace template_i18n;

import std;
import .internal.template_i18n_core;

struct MsgItem {
    locale:  u8[..15] = "",
    key:     u8[..31] = "",
    pattern: u8[..63] = "",
}

struct Catalog {
    items: MsgItem[16] = [MsgItem { .. }; 16],
    count: i64         = 0,
}

struct I18nOut {
    text:          u8[..127] = "",
    used_fallback: bool      = false,
}

fn i18n_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "message_not_found"; }
    return "placeholder_error";
}

fn add_message(cat: Catalog&, locale: const u8[:], key: const u8[:], pattern: const u8[:]) -> bool {
    if cat.count >= 16 || locale.len > 15 || key.len > 31 || pattern.len > 63 {
        return false;
    }
    cat.items[(cat.count) & 15] = MsgItem { locale: locale, key: key, pattern: pattern };
    cat.count += 1;
    return true;
}

inline fn find_msg(cat: Catalog&, locale: const u8[:], key: const u8[:]) -> i64 {
    for i in cat.count {
        if cat.items[i & 15].locale[..] == locale && cat.items[i & 15].key[..] == key {
            return i;
        }
    }
    return -1;
}

fn has_message(cat: Catalog&, locale: const u8[:], key: const u8[:]) -> bool {
    return find_msg(cat, locale, key) >= 0;
}

fn update_message(cat: Catalog&, locale: const u8[:], key: const u8[:], pattern: const u8[:]) -> bool {
    if locale.len > 15 || key.len > 31 || pattern.len > 63 {
        return false;
    }
    let idx = find_msg(cat, locale, key);
    if idx >= 0 {
        cat.items[idx & 15].pattern = pattern;
        return true;
    }
    return add_message(cat, locale, key, pattern);
}

fn remove_message(cat: Catalog&, locale: const u8[:], key: const u8[:]) -> bool {
    let idx = find_msg(cat, locale, key);
    if idx < 0 {
        return false;
    }
    let last = cat.count - 1;
    if idx != last {
        cat.items[idx & 15] = cat.items[last & 15];
    }
    cat.count = last;
    return true;
}

fn render_message_with_fallback(
    cat: Catalog&,
    locale: const u8[:],
    fallback_locale: const u8[:],
    key: const u8[:],
    arg_name: const u8[:],
    arg_val: const u8[:],
    out: I18nOut&,
) -> i64 {
    out.text = "";
    out.used_fallback = false;
    var msg_idx = find_msg(cat, locale, key);
    var fb = false;
    if msg_idx < 0 && fallback_locale.len > 0 {
        msg_idx = find_msg(cat, fallback_locale, key);
        fb = true;
    }
    if msg_idx < 0 {
        return 1;
    }
    if !template_i18n_core::replace_one_arg_fixed(cat.items[msg_idx & 15].pattern[..], arg_name, arg_val, out.text) {
        return 2;
    }
    out.used_fallback = fb;
    return 0;
}

fn render_message(cat: Catalog&, locale: const u8[:], key: const u8[:], arg_name: const u8[:], arg_val: const u8[:], out: I18nOut&) -> i64 {
    return render_message_with_fallback(cat, locale, "en", key, arg_name, arg_val, out);
}

fn render_message_no_args(cat: Catalog&, locale: const u8[:], key: const u8[:], out: I18nOut&) -> i64 {
    out.text = "";
    out.used_fallback = false;
    var msg_idx = find_msg(cat, locale, key);
    var fb = false;
    if msg_idx < 0 {
        msg_idx = find_msg(cat, "en", key);
        fb = true;
    }
    if msg_idx < 0 {
        return 1;
    }
    let pat = cat.items[msg_idx & 15].pattern[..];
    if template_i18n_core::has_brace(pat) {
        return 2;
    }
    out.text = pat;
    out.used_fallback = fb;
    return 0;
}
