namespace template_i18n_core;

import std;

inline fn replace_one_arg(tpl: const u8[:], arg_name: const u8[:], arg_val: const u8[:], out: u8[>..]&) -> bool {
    out.clear();
    var p: i64 = 0;
    let n = tpl.len;
    while p < n {
        if tpl[p] == 123 {
            var q = p + 1;
            while q < n && tpl[q] != 125 {
                q += 1;
            }
            if q >= n || q == p + 1 {
                return false;
            }
            if tpl[(p + 1)..q] == arg_name {
                out.append(arg_val);
            } else {
                return false;
            }
            p = q + 1;
        } else {
            let start = p;
            p += 1;
            while p < n && tpl[p] != 123 {
                p += 1;
            }
            out.append(tpl[start..p]);
        }
    }
    return true;
}

inline fn replace_one_arg_fixed(tpl: const u8[:], arg_name: const u8[:], arg_val: const u8[:], out: u8[..127]&) -> bool {
    out = "";
    var p: i64 = 0;
    let n = tpl.len;
    while p < n {
        if tpl[p] == 123 {
            var q = p + 1;
            while q < n && tpl[q] != 125 {
                q += 1;
            }
            if q >= n || q == p + 1 {
                out = "";
                return false;
            }
            if tpl[(p + 1)..q] == arg_name {
                if out.len + arg_val.len > 127 {
                    out = "";
                    return false;
                }
                out.append(arg_val);
            } else {
                out = "";
                return false;
            }
            p = q + 1;
        } else {
            let start = p;
            p += 1;
            while p < n && tpl[p] != 123 {
                p += 1;
            }
            if out.len + (p - start) > 127 {
                out = "";
                return false;
            }
            out.append(tpl[start..p]);
        }
    }
    return true;
}

inline fn has_brace(tpl: const u8[:]) -> bool {
    for i in tpl.len {
        if tpl[i] == 123 || tpl[i] == 125 {
            return true;
        }
    }
    return false;
}
