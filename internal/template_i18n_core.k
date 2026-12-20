namespace template_i18n_core;

import std;

fn replace_one_arg(tpl: const u8[:], arg_name: const u8[:], arg_val: const u8[:], out: u8[>..]&) -> bool {
    out.clear();
    var p: i64 = 0;
    while p < tpl.len {
        if tpl[p] == 123 {
            let rel = find(tpl[p + 1..], "}");
            if rel <= 0 {
                return false;
            }
            let k = tpl[p + 1..p + 1 + rel];
            p = p + 2 + rel;
            if k == arg_name {
                out.append(arg_val);
            } else {
                return false;
            }
        } else {
            out.push(tpl[p]);
            p += 1;
        }
    }
    return true;
}
