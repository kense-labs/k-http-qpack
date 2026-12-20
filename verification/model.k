import std;
import http_qpack from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for max_blk in 3 {
        for pre_blk in 0..max_blk + 1 {
            for ric in 1..5 {
                for rel in 4 {
                    var tbl = http_qpack::new_table(256, max_blk);
                    assert(http_qpack::insert_entry(tbl, 8));
                    assert(http_qpack::insert_entry(tbl, 8));
                    tbl.blocked_streams = pre_blk;
                    let r = http_qpack::decode_table(tbl, ric, 0, false, rel, false);
                    let exp = if ric > 2 { pre_blk < max_blk } else { rel < ric };
                    let post = if exp {
                        r.rc == 0 && (if ric > 2 { r.blocked && tbl.blocked_streams == pre_blk + 1 } else { !r.blocked && r.abs_index == ric - rel - 1 })
                    } else {
                        r.rc != 0 && tbl.blocked_streams == pre_blk
                    };
                    law(idx, exp, r.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
