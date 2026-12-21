namespace http_qpack_core;
import std;

inline fn compute_base(ric: i64, delta_base: i64, sign: bool) -> i64 {
    if !sign {
        return ric + delta_base;
    }
    return ric - delta_base - 1;
}

// Resolve absolute dynamic entry index from base and relative index.
// post_base=false: abs = base - rel - 1; post_base=true: abs = base + rel.
inline fn resolve_abs(base: i64, rel_index: i64, post_base: bool) -> i64 {
    if post_base { return base + rel_index; }
    return base - rel_index - 1;
}
