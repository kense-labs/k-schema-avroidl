import std;
import schema_avroidl from "..";

fn main() {
    var rec = schema_avroidl::AvroRecord { .. };
    let idl = "record Event {\n  long id;\n  string? note;\n}";
    assert(schema_avroidl::read_schema(idl, rec) == 0 && rec.count == 2);
    assert(!rec.fields[0].nullable && rec.fields[1].nullable && rec.fields[1].ftype[..] == "string");

    let dup = "record E {\n  int a;\n  string a;\n}";
    let rc_d = schema_avroidl::read_schema(dup, rec);
    assert(rc_d == 3 && schema_avroidl::avroidl_diagnostic(rc_d) == "duplicate_field_name");
    print("E2E OK");
}
