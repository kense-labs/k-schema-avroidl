import std;
import schema_avroidl from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for t_i in 3 {
        for nullable in 2 {
            for dup in 2 {
                for closed in 2 {
                    var s = str("record R {\n  ");
                    s.append(if t_i == 0 { "long" } else if t_i == 1 { "string" } else { "uuid" });
                    if nullable == 1 { s.append("?"); }
                    s.append(" f1;\n  int ");
                    s.append(if dup == 1 { "f1;\n" } else { "f2;\n" });
                    if closed == 1 { s.append("}"); }
                    let expected = t_i < 2 && dup == 0 && closed == 1;
                    var rec = schema_avroidl::AvroRecord { .. };
                    let rc = schema_avroidl::read_schema(s[..], rec);
                    let actual = rc == 0;
                    let post = if expected {
                        rec.count == 2 && rec.fields[0].nullable == (nullable == 1)
                    } else {
                        rec.count == 0 && rc != 0
                    };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }
}
