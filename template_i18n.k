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

fn find_msg(cat: Catalog&, locale: const u8[:], key: const u8[:]) -> i64 {
    for i in cat.count {
        if cat.items[(i) & 15].locale[..] == locale && cat.items[(i) & 15].key[..] == key {
            return i;
        }
    }
    return -1;
}

fn render_message(cat: Catalog&, locale: const u8[:], key: const u8[:], arg_name: const u8[:], arg_val: const u8[:], out: I18nOut&) -> i64 {
    out = I18nOut { .. };
    var msg_idx = find_msg(cat, locale, key);
    var fb = false;
    if msg_idx < 0 {
        msg_idx = find_msg(cat, "en", key);
        fb = true;
    }
    let not_found = msg_idx < 0;
    if not_found {
        return 1;
    }
    let safe_idx = if msg_idx < 0 { 0 } else { msg_idx };
    var buf: u8[>..] = [];
    if !template_i18n_core::replace_one_arg(cat.items[(safe_idx) & 15].pattern[..], arg_name, arg_val, buf) || buf.len > 127 {
        return 2;
    }
    out = I18nOut { text: buf[..], used_fallback: fb };
    return 0;
}
