import std;
import schema_flatc from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for t1_i in 4 {
        for t2_i in 2 {
            for closed in 2 {
                let t1 = if t1_i == 0 { "byte" } else if t1_i == 1 { "int" } else if t1_i == 2 { "long" } else { "weird" };
                let t2 = if t2_i == 0 { "string" } else { "short" };
                var s = str("table T {\n  a: ");
                s.append(t1);
                s.append(";\n  b: ");
                s.append(t2);
                s.append(";\n");
                if closed == 1 { s.append("}"); }
                let expected = t1_i < 3 && closed == 1;
                var lay = schema_flatc::TableLayout { .. };
                let rc = schema_flatc::emit_tables(s[..], lay);
                let actual = rc == 0;
                let post = if expected {
                    lay.field_count == 2 && lay.vtable_bytes == 8 && lay.inline_bytes > 4
                } else {
                    lay.field_count == 0 && rc != 0
                };
                law(idx, expected, actual, post);
                idx += 1;
            }
        }
    }
}
