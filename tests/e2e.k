import std;
import template_i18n from "..";

fn main() {
    var cat = template_i18n::Catalog { .. };
    assert(template_i18n::add_message(cat, "en", "greet", "Hello {name}!"));
    assert(template_i18n::add_message(cat, "zh", "greet", "Hi-{name}"));
    assert(template_i18n::has_message(cat, "en", "greet"));
    assert(!template_i18n::has_message(cat, "fr", "greet"));

    var out = template_i18n::I18nOut { .. };
    assert(template_i18n::render_message(cat, "zh", "greet", "name", "Roy", out) == 0);
    assert(out.text[..] == "Hi-Roy" && !out.used_fallback);

    // Fallback to "en"
    assert(template_i18n::render_message(cat, "fr", "greet", "name", "Roy", out) == 0);
    assert(out.text[..] == "Hello Roy!" && out.used_fallback);

    // Custom fallback
    assert(template_i18n::render_message_with_fallback(cat, "fr", "zh", "greet", "name", "Roy", out) == 0);
    assert(out.text[..] == "Hi-Roy" && out.used_fallback);
    assert(template_i18n::render_message_with_fallback(cat, "fr", "", "greet", "name", "Roy", out) == 1);

    // Update & remove
    assert(template_i18n::update_message(cat, "zh", "greet", "Nihao {name}"));
    assert(template_i18n::render_message(cat, "zh", "greet", "name", "Roy", out) == 0);
    assert(out.text[..] == "Nihao Roy");
    assert(template_i18n::update_message(cat, "en", "static", "Plain text"));
    assert(template_i18n::render_message_no_args(cat, "fr", "static", out) == 0);
    assert(out.text[..] == "Plain text" && out.used_fallback);
    assert(template_i18n::render_message_no_args(cat, "en", "greet", out) == 2);
    assert(template_i18n::remove_message(cat, "zh", "greet"));
    assert(!template_i18n::has_message(cat, "zh", "greet"));
    assert(!template_i18n::remove_message(cat, "zh", "greet"));

    let rc_m = template_i18n::render_message(cat, "en", "missing", "name", "Roy", out);
    assert(rc_m == 1 && template_i18n::i18n_diagnostic(rc_m) == "message_not_found");

    // Oversized pattern, unclosed/mismatched placeholders & diagnostic
    assert(!template_i18n::add_message(cat, "en", "big", "01234567890123456789012345678901234567890123456789012345678901234"));
    assert(template_i18n::add_message(cat, "en", "bad1", "Hi {open"));
    assert(template_i18n::render_message(cat, "en", "bad1", "name", "Roy", out) == 2);
    assert(template_i18n::add_message(cat, "en", "bad2", "Hi {other}"));
    let rc_p = template_i18n::render_message(cat, "en", "bad2", "name", "Roy", out);
    assert(rc_p == 2 && template_i18n::i18n_diagnostic(rc_p) == "placeholder_error");
    print("E2E OK");
}
