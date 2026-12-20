import std;
import format_ldif from "..";

fn main() {
    var st = format_ldif::LdifStats { .. };
    let ldif = "# dir\ndn: cn=Roy,dc=kense\ncn: Roy\nmail: r@k.dev\n\ndn: cn=Ops,dc=kense\ncn: Ops\n";
    assert(format_ldif::read_entries(ldif, st) == 0);
    assert(st.entry_count == 2 && st.attr_count == 3 && st.first_dn[..] == "cn=Roy,dc=kense");

    let rc_nd = format_ldif::read_entries("cn: NoDN\n\n", st);
    assert(rc_nd == 1 && format_ldif::ldif_diagnostic(rc_nd) == "missing_dn");
    print("E2E OK");
}
