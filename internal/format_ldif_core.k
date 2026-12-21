namespace format_ldif_core;

import std;

inline fn strip_cr(s: const u8[:]) -> const u8[:] {
    if s.len > 0 && s[s.len - 1] == 13 {
        return s[..s.len - 1];
    }
    return s;
}

inline fn find_byte(s: const u8[:], start: i64, end: i64, target: u8) -> i64 {
    var i = start;
    while i < end {
        if s[i] == target {
            return i;
        }
        i += 1;
    }
    return -1;
}

inline fn trim_span(s: const u8[:], start: i64, end: i64) -> i64, i64 {
    var a = start;
    var b = end;
    while a < b && (s[a] == 32 || s[a] == 9 || s[a] == 13) {
        a += 1;
    }
    while b > a && (s[b - 1] == 32 || s[b - 1] == 9 || s[b - 1] == 13) {
        b -= 1;
    }
    return a, b;
}
