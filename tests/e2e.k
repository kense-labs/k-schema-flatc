import std;
import schema_flatc from "..";

fn main() {
    var lay = schema_flatc::TableLayout { .. };
    let fbs = "table Monster {\n  hp: short;\n  id: long;\n  name: string;\n}";
    assert(schema_flatc::emit_tables(fbs, lay) == 0);
    // off: start 4 -> short(2): 4+2=6 -> long(8): align(6,8)=8, +8=16 -> string(4): 16+4=20
    assert(lay.name[..] == "Monster" && lay.field_count == 3 && lay.vtable_bytes == 10 && lay.inline_bytes == 20);

    let rc_u = schema_flatc::emit_tables("table X {\n  a: decimal;\n}", lay);
    assert(rc_u == 2 && schema_flatc::flatc_diagnostic(rc_u) == "unknown_fbs_type");
    print("E2E OK");
}
