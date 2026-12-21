namespace http_qpack;
import std;
import .internal.http_qpack_core;

struct QpackTable {
    capacity:        i64 = 256,
    used:            i64 = 0,
    insert_count:    i64 = 0,
    dropped_count:   i64 = 0,
    max_blocked:     i64 = 2,
    blocked_streams: i64 = 0,
}

struct QpackResult {
    ok:        bool = false,
    rc:        i64  = 0,
    base:      i64  = 0,
    abs_index: i64  = -1,
    blocked:   bool = false,
}

inline fn new_table(capacity: i64, max_blocked: i64) -> QpackTable {
    var cap = capacity;
    if cap < 0 { cap = 0; }
    var mb = max_blocked;
    if mb < 0 { mb = 0; }
    return QpackTable { capacity: cap, max_blocked: mb, .. };
}

inline fn qpack_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_prefix_or_negative_base"; }
    if rc == 2 { return "blocked_stream_limit_exceeded"; }
    if rc == 3 { return "dynamic_index_out_of_range"; }
    return "unknown_qpack_error";
}

inline fn insert_entry(tbl: QpackTable&, entry_bytes: i64) -> bool {
    let sz = 32 + entry_bytes;
    if sz > tbl.capacity { return false; }
    while tbl.used + sz > tbl.capacity && tbl.dropped_count < tbl.insert_count {
        tbl.used -= 32;
        if tbl.used < 0 { tbl.used = 0; }
        tbl.dropped_count += 1;
    }
    tbl.used += sz;
    tbl.insert_count += 1;
    return true;
}

inline fn decode_table(
    tbl:              QpackTable&,
    req_insert_count: i64,
    delta_base:       i64,
    sign:             bool,
    rel_index:        i64,
    post_base:        bool,
) -> QpackResult {
    if req_insert_count < 0 || delta_base < 0 || rel_index < 0 {
        return QpackResult { ok: false, rc: 1, .. };
    }
    let base = http_qpack_core::compute_base(req_insert_count, delta_base, sign);
    if base < 0 {
        return QpackResult { ok: false, rc: 1, base: base, .. };
    }
    if req_insert_count > tbl.insert_count {
        if tbl.blocked_streams >= tbl.max_blocked {
            return QpackResult { ok: false, rc: 2, base: base, blocked: true, .. };
        }
        tbl.blocked_streams += 1;
        return QpackResult { ok: true, rc: 0, base: base, abs_index: -1, blocked: true };
    }
    if req_insert_count == 0 {
        return QpackResult { ok: true, rc: 0, base: base, abs_index: -1, blocked: false };
    }
    let abs_i = http_qpack_core::resolve_abs(base, rel_index, post_base);
    if abs_i < tbl.dropped_count || abs_i >= req_insert_count {
        return QpackResult { ok: false, rc: 3, base: base, abs_index: abs_i, .. };
    }
    return QpackResult { ok: true, rc: 0, base: base, abs_index: abs_i, blocked: false };
}
