import std;
import format_ldif from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for n_ent in 1..4 {
        for has_dn in 2 {
            for attr_ok in 2 {
                for trailing_nl in 2 {
                    var s = str("");
                    for j in n_ent {
                        if j > 0 { s.append("\n"); }
                        if has_dn == 1 {
                            s.append("dn: cn=u\n");
                        } else {
                            s.append("cn: orphan\n");
                        }
                        s.append(if attr_ok == 1 { "uid: 1\n" } else { "broken_line\n" });
                    }
                    if trailing_nl == 1 { s.append("\n"); }
                    let expected = has_dn == 1 && attr_ok == 1;
                    var st = format_ldif::LdifStats { .. };
                    let rc = format_ldif::read_entries(s[..], st);
                    let actual = rc == 0;
                    let post = if expected {
                        st.entry_count == n_ent && st.attr_count == n_ent
                    } else {
                        st.entry_count == 0 && rc != 0
                    };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }

    var v: u8[..127] = "";
    let ok_a = format_ldif::get_attr("dn: cn=u\nmail: u@k.dev\n", "mail", v);
    var w: u8[..127] = "";
    let rcw = format_ldif::write_attr("mail", v[..], w);
    law(idx, true, ok_a && rcw == 0, w[..] == "mail: u@k.dev\n" && format_ldif::is_base64_attr("cn:: Um95") && !format_ldif::is_base64_attr(w[..]));
}
