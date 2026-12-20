namespace schema_flatc;

import std;
import .internal.schema_flatc_core;

struct TableLayout {
    name:         u8[..23] = "",
    field_count:  i64      = 0,
    vtable_bytes: i64      = 0,
    inline_bytes: i64      = 0,
}

fn flatc_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "syntax_error"; }
    return "unknown_fbs_type";
}

fn emit_tables(fbs: const u8[:], out: TableLayout&) -> i64 {
    var next = TableLayout { .. };
    var in_tbl = false;
    var closed = false;
    var cur_off: i64 = 4; // 4-byte soffset to vtable

    for raw in split(fbs, '\n') {
        let line = trim(raw);
        if line.len == 0 || starts_with(line, "//") { continue; }
        if !in_tbl {
            if !starts_with(line, "table ") || !ends_with(line, "{") { return 1; }
            let tn = trim(line[6..line.len - 1]);
            if tn.len == 0 || tn.len > 23 { return 1; }
            next.name = tn;
            in_tbl = true;
        } else if line == "}" {
            in_tbl = false;
            closed = true;
            break;
        } else {
            let clean = if ends_with(line, ";") { line[..line.len - 1] } else { line };
            let fn_raw, ft_raw, ok = split_once(clean, ':');
            if !ok { return 1; }
            let fname = trim(fn_raw);
            let ftype = trim(ft_raw);
            if fname.len == 0 { return 1; }
            let sz = schema_flatc_core::fbs_scalar_size(ftype);
            if sz == 0 {
                return 2;
            }
            cur_off = schema_flatc_core::align_up(cur_off, sz) + sz;
            next.field_count += 1;
        }
    }
    if !closed { return 1; }
    next.vtable_bytes = 4 + next.field_count * 2;
    next.inline_bytes = cur_off;
    out = next;
    return 0;
}
