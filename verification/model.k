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
    assert(template_i18n::add_message(cat, "en", "plain", "Static"));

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

    // Exercise has_message, render_message_with_fallback, render_message_no_args, update_message, remove_message
    var out2 = template_i18n::I18nOut { .. };
    let has_zh = template_i18n::has_message(cat, "zh", "hi");
    law(idx, true, has_zh, has_zh);
    idx += 1;

    let rc_fb = template_i18n::render_message_with_fallback(cat, "de", "zh", "hi", "u", "K", out2);
    law(idx, true, rc_fb == 0, out2.used_fallback && out2.text[..] == "ZH K");
    idx += 1;

    let rc_na = template_i18n::render_message_no_args(cat, "de", "plain", out2);
    law(idx, true, rc_na == 0, out2.used_fallback && out2.text[..] == "Static");
    idx += 1;

    let upd = template_i18n::update_message(cat, "zh", "hi", "Z2 {u}");
    let rc_u = template_i18n::render_message(cat, "zh", "hi", "u", "K", out2);
    law(idx, true, upd && rc_u == 0, out2.text[..] == "Z2 K");
    idx += 1;

    let rem = template_i18n::remove_message(cat, "zh", "hi");
    let gone = !template_i18n::has_message(cat, "zh", "hi");
    law(idx, true, rem && gone, gone);
}
