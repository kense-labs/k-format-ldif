import std;
import format_ldif from "..";

fn main() {
    var st = format_ldif::LdifStats { .. };
    let ldif = "# dir\ndn: cn=Roy,dc=kense\ncn: Roy\nmail: r@k.dev\n\ndn: cn=Ops,dc=kense\ncn: Ops\n";
    assert(format_ldif::read_entries(ldif, st) == 0);
    assert(st.entry_count == 2 && st.attr_count == 3 && st.first_dn[..] == "cn=Roy,dc=kense");

    let rc_nd = format_ldif::read_entries("cn: NoDN\n\n", st);
    assert(rc_nd == 1 && format_ldif::ldif_diagnostic(rc_nd) == "missing_dn");

    // CRLF EOF entry, EOF missing DN, malformed attribute & diagnostic
    assert(format_ldif::read_entries("dn: cn=A\r\ncn: A", st) == 0 && st.entry_count == 1);
    assert(format_ldif::read_entries("cn: NoDN", st) == 1);
    let rc_m = format_ldif::read_entries("nocolon\n", st);
    assert(rc_m == 2 && format_ldif::ldif_diagnostic(rc_m) == "malformed_attribute");

    // get_attr, write_attr, is_base64_attr
    var v: u8[..127] = "";
    assert(format_ldif::get_attr(ldif, "mail", v) && v[..] == "r@k.dev");
    assert(!format_ldif::get_attr(ldif, "missing", v));
    var line_buf: u8[..127] = "";
    assert(format_ldif::write_attr("cn", "Roy", line_buf) == 0 && line_buf[..] == "cn: Roy\n");
    assert(format_ldif::is_base64_attr("cn:: Um95"));
    assert(!format_ldif::is_base64_attr("cn: Roy"));

    print("E2E OK");
}
