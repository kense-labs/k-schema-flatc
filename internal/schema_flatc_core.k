namespace schema_flatc_core;

import std;

inline fn fbs_scalar_size(t: const u8[:]) -> i64 {
    if t == "bool" || t == "byte" || t == "ubyte" { return 1; }
    if t == "short" || t == "ushort" { return 2; }
    if t == "int" || t == "uint" || t == "float" || t == "string" { return 4; }
    if t == "long" || t == "ulong" || t == "double" { return 8; }
    return 0;
}

inline fn align_up(v: i64, a: i64) -> i64 {
    if a <= 1 { return v; }
    let rem = v % a;
    return if rem == 0 { v } else { v + (a - rem) };
}
