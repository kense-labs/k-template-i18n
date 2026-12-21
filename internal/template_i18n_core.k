namespace template_i18n_core;

import std;

inline fn _k_at(b: const u8[:], i: i64) -> u8 {
    return if i >= 0 && i < b.len { b[i] } else { 0 };
}

inline fn _k_find1(s: const u8[:], c: u8) -> i64 {
    for i in s.len { if s[i] == c { return i; } }
    return -1;
}
inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn replace_one_arg(tpl: const u8[:], arg_name: const u8[:], arg_val: const u8[:], out: u8[>..]&) -> bool {
    out.clear();
    var p: i64 = 0;
    while p < tpl.len {
        if _k_at(tpl[..], p) == 123 {
            let rel = _k_find1(_k_sub(tpl[..], p + 1, tpl.len), 125);
            if rel <= 0 {
                return false;
            }
            let k = _k_sub(tpl[..], p + 1, p + 1 + rel);
            p = p + 2 + rel;
            if k == arg_name {
                out.append(arg_val);
            } else {
                return false;
            }
        } else {
            out.push(_k_at(tpl[..], p));
            p += 1;
        }
    }
    return true;
}
