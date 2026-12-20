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
    print("E2E OK");
}
