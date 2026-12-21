namespace schema_avroidl;

import std;
import .internal.schema_avroidl_core;

struct AvroField {
    name:     u8[..23] = "",
    ftype:    u8[..15] = "",
    nullable: bool     = false,
}

struct AvroRecord {
    name:   u8[..23]      = "",
    fields: AvroField[16] = [AvroField { .. }; 16],
    count:  i64           = 0,
}

inline fn avroidl_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "syntax_error"; }
    if rc == 2 { return "unknown_avro_type"; }
    return "duplicate_field_name";
}

fn read_schema(idl: const u8[:], out: AvroRecord&) -> i64 {
    var next = AvroRecord { .. };
    var in_rec = false;
    var closed = false;
    for raw in split(idl, '\n') {
        let line = trim(raw);
        if line.len == 0 { continue; }
        if !in_rec {
            if !starts_with(line, "record ") || !ends_with(line, "{") { return 1; }
            let rn = trim(line[7..line.len - 1]);
            if rn.len == 0 || rn.len > 23 { return 1; }
            next.name = rn;
            in_rec = true;
        } else if line == "}" {
            in_rec = false;
            closed = true;
            break;
        } else {
            let clean = if ends_with(line, ";") { trim(line[..line.len - 1]) } else { line };
            let ft_raw, fn_raw, ok = split_once(clean, ' ');
            if !ok { return 1; }
            var ft = trim(ft_raw);
            let fname = trim(fn_raw);
            var nullable = false;
            if ends_with(ft, "?") {
                nullable = true;
                ft = ft[..ft.len - 1];
            }
            if !schema_avroidl_core::is_avro_prim(ft) { return 2; }
            if fname.len == 0 || fname.len > 23 || next.count >= 16 { return 1; }
            var dup_field = false;
            for i in next.count {
                if next.fields[(i) & 15].name[..] == fname {
                    dup_field = true;
                    break;
                }
            }
            if dup_field {
                return 3;
            }
            next.fields[(next.count) & 15] = AvroField { name: fname, ftype: ft, nullable: nullable };
            next.count += 1;
        }
    }
    if !closed { return 1; }
    out = next;
    return 0;
}
