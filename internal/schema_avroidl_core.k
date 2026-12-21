namespace schema_avroidl_core;

import std;

inline fn is_avro_prim(t: const u8[:]) -> bool {
    return t == "null" || t == "boolean" || t == "int" || t == "long" || t == "float" || t == "double" || t == "bytes" || t == "string";
}
