import std;
import template_i18n from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var cat = template_i18n::Catalog { .. };
    assert(template_i18n::add_message(cat, "en", "hi", "Hi {u}"));
    assert(template_i18n::add_message(cat, "zh", "hi", "ZH {u}"));
    assert(template_i18n::add_message(cat, "en", "only_en", "EN {u}"));

    var idx: i64 = 0;
    for loc_i in 3 {
        for key_i in 3 {
            for arg_ok in 2 {
                let loc = if loc_i == 0 { "zh" } else if loc_i == 1 { "en" } else { "de" };
                let key = if key_i == 0 { "hi" } else if key_i == 1 { "only_en" } else { "none" };
                let aname = if arg_ok == 1 { "u" } else { "wrong" };
                let expected = key_i < 2 && arg_ok == 1;
                var out = template_i18n::I18nOut { .. };
                let rc = template_i18n::render_message(cat, loc, key, aname, "K", out);
                let actual = rc == 0;
                let expect_fb = (loc_i == 2) || (loc_i == 0 && key_i == 1);
                let post = if expected {
                    out.used_fallback == expect_fb && out.text.len > 0
                } else {
                    out.text[..] == "" && rc != 0
                };
                law(idx, expected, actual, post);
                idx += 1;
            }
        }
    }
}
