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

inline fn read_entries(src: const u8[:], out: LdifStats&) -> i64 {
    var entry_count: i64 = 0;
    var attr_count: i64 = 0;
    var dn_s: i64 = -1;
    var dn_e: i64 = -1;
    var in_entry = false;
    var cur_dn_ok = false;

    let n = src.len;
    var pos: i64 = 0;
    while pos < n {
        var eol = format_ldif_core::find_byte(src, pos, n, 10);
        let next_pos = if eol < 0 { n } else { eol + 1 };
        if eol < 0 {
            eol = n;
        }
        if eol > pos && src[eol - 1] == 13 {
            eol -= 1;
        }
        let line_len = eol - pos;
        if line_len == 0 {
            if in_entry {
                if !cur_dn_ok {
                    return 1;
                }
                entry_count += 1;
                in_entry = false;
                cur_dn_ok = false;
            }
            pos = next_pos;
            continue;
        }
        if src[pos] == 35 {
            pos = next_pos;
            continue;
        }
        let col = format_ldif_core::find_byte(src, pos, eol, 58);
        if col <= pos {
            return 2;
        }
        let vs, ve = format_ldif_core::trim_span(src, col + 1, eol);
        if !in_entry {
            in_entry = true;
            if col - pos == 2 && src[pos] == 100 && src[pos + 1] == 110 && ve > vs {
                cur_dn_ok = true;
                if dn_s < 0 && ve - vs <= 63 {
                    dn_s = vs;
                    dn_e = ve;
                }
            }
        } else {
            attr_count += 1;
        }
        pos = next_pos;
    }
    if in_entry {
        if !cur_dn_ok {
            return 1;
        }
        entry_count += 1;
    }
    out.entry_count = entry_count;
    out.attr_count = attr_count;
    if dn_s >= 0 {
        out.first_dn = src[dn_s..dn_e];
    } else {
        out.first_dn = "";
    }
    return 0;
}

inline fn get_attr(src: const u8[:], attr_name: const u8[:], out: u8[..127]&) -> bool {
    out = "";
    if attr_name.len == 0 {
        return false;
    }
    let n = src.len;
    var pos: i64 = 0;
    while pos < n {
        var eol = format_ldif_core::find_byte(src, pos, n, 10);
        let next_pos = if eol < 0 { n } else { eol + 1 };
        if eol < 0 {
            eol = n;
        }
        if eol > pos && src[eol - 1] == 13 {
            eol -= 1;
        }
        if eol > pos && src[pos] != 35 {
            let col = format_ldif_core::find_byte(src, pos, eol, 58);
            if col > pos && src[pos..col] == attr_name {
                let vs, ve = format_ldif_core::trim_span(src, col + 1, eol);
                if ve - vs <= 127 {
                    out = src[vs..ve];
                    return true;
                }
                return false;
            }
        }
        pos = next_pos;
    }
    return false;
}

inline fn write_attr(name: const u8[:], val: const u8[:], out: u8[..127]&) -> i64 {
    if name.len == 0 || name.len + 2 + val.len + 1 > 127 {
        out = "";
        return 2;
    }
    var s = str(name);
    s.append(": ");
    s.append(val);
    s.append("\n");
    out = s[..];
    return 0;
}

inline fn is_base64_attr(line: const u8[:]) -> bool {
    let col = format_ldif_core::find_byte(line, 0, line.len, 58);
    if col <= 0 {
        return false;
    }
    return col + 1 < line.len && line[col + 1] == 58;
}
