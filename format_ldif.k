namespace format_ldif;

import std;
import .internal.format_ldif_core;

struct LdifStats {
    entry_count: i64      = 0,
    attr_count:  i64      = 0,
    first_dn:    u8[..63] = "",
}

inline fn ldif_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "missing_dn"; }
    return "malformed_attribute";
}

fn read_entries(src: const u8[:], out: LdifStats&) -> i64 {
    var next = LdifStats { .. };
    var in_entry = false;
    var cur_dn_ok = false;

    for raw in split(src, '\n') {
        let line = format_ldif_core::strip_cr(raw);
        if line.len == 0 {
            if in_entry {
                if cur_dn_ok == false {
                    return 1;
                }
                next.entry_count += 1;
                in_entry = false;
                cur_dn_ok = false;
            }
            continue;
        }
        if line[0] == 35 {
            continue;
        }
        let k, v, ok = split_once(line, ':');
        if !ok || k.len == 0 {
            return 2;
        }
        let val = trim(v);
        if !in_entry {
            in_entry = true;
            if k == "dn" && val.len > 0 {
                cur_dn_ok = true;
                if next.first_dn.len == 0 && val.len <= 63 {
                    next.first_dn = val;
                }
            }
        } else {
            next.attr_count += 1;
        }
    }
    if in_entry {
        if !cur_dn_ok {
            return 1;
        }
        next.entry_count += 1;
    }
    out = next;
    return 0;
}
