import std;
import http_qpack from "..";

fn main() {
    // 01: insert 3 entries and resolve relative & post-base dynamic indices
    var tbl = http_qpack::new_table(256, 2);
    assert(http_qpack::insert_entry(tbl, 16));
    assert(http_qpack::insert_entry(tbl, 16));
    assert(http_qpack::insert_entry(tbl, 16));
    let r1 = http_qpack::decode_table(tbl, 3, 0, false, 0, false);
    assert(r1.ok && r1.base == 3 && r1.abs_index == 2 && !r1.blocked);
    let r2 = http_qpack::decode_table(tbl, 3, 1, true, 1, true);
    assert(r2.ok && r2.base == 1 && r2.abs_index == 2);

    // 02: diagnostics for blocked stream cap, negative base, and out-of-range index
    assert(http_qpack::decode_table(tbl, 4, 0, false, 0, false).blocked);
    assert(http_qpack::decode_table(tbl, 4, 0, false, 0, false).blocked);
    let e1 = http_qpack::decode_table(tbl, 4, 0, false, 0, false);
    assert(!e1.ok && e1.rc == 2 && http_qpack::qpack_diagnostic(e1.rc) == "blocked_stream_limit_exceeded");
    let e2 = http_qpack::decode_table(tbl, 1, 2, true, 0, false);
    assert(!e2.ok && e2.rc == 1 && http_qpack::qpack_diagnostic(e2.rc) == "invalid_prefix_or_negative_base");
    let e3 = http_qpack::decode_table(tbl, 3, 0, false, 5, false);
    assert(!e3.ok && e3.rc == 3 && http_qpack::qpack_diagnostic(e3.rc) == "dynamic_index_out_of_range");

    // 03: zero RIC static-only decode
    let r0 = http_qpack::decode_table(tbl, 0, 0, false, 0, false);
    assert(r0.ok && !r0.blocked);
    // diagnostic coverage
    assert(http_qpack::qpack_diagnostic(0) == "ok");
    assert(http_qpack::qpack_diagnostic(1) == "invalid_prefix_or_negative_base");
    assert(http_qpack::qpack_diagnostic(2) == "blocked_stream_limit_exceeded");
    assert(http_qpack::qpack_diagnostic(3) == "dynamic_index_out_of_range");
    assert(http_qpack::qpack_diagnostic(99) == "unknown_qpack_error");
    assert(http_qpack::qpack_diagnostic(-1) == "unknown_qpack_error");
    // edge coverage
    var tbl_ev = http_qpack::new_table(80, 1);
    assert(http_qpack::insert_entry(tbl_ev, 16));
    assert(http_qpack::insert_entry(tbl_ev, 16));
    assert(tbl_ev.dropped_count >= 1);
    let e4 = http_qpack::decode_table(tbl, -1, 0, false, 0, false);
    assert(!e4.ok && e4.rc == 1);
    print("E2E OK");
}
