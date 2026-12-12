import std;
import cache_stale from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let times = [2, 9, 10, 11, 19, 20, 21]; var k = 0;
    for a in 7 { for b in 4 { for d in 4 {
        var c = cache_stale::Cache { .. }; assert(cache_stale::init(c, 1)); var j = cache_stale::Work { .. }; var next = cache_stale::Work { .. }; var out = str("none");
        assert(cache_stale::refresh_entry(c, "a", 1, 5, j, out) == 2 && cache_stale::complete(c, j, 2, true, "prior", 10, 20) == 0);
        let t = times[a]; let rc = cache_stale::refresh_entry(c, "a", t, t + 3, j, out);
        let again = cache_stale::refresh_entry(c, "a", t, t + 5, next, out);
        let state = if a < 2 { 0 } else if a < 5 { 1 } else { 2 };
        let check = rc == state && again == state && next.ticket == 0 && (j.ticket != 0) == (a >= 2) && out == (if a < 5 { "prior" } else { "none" });
        if b == 1 { j.owner ^= 1; } if b == 2 { j.ticket += 1; } if b == 3 { j.key = "other"; }
        let ok = cache_stale::complete(c, j, t + d, true, "new", 30, 40) == 0;
        let want = a >= 2 && b == 0 && d < 3;
        law(k, want, ok, check && c.slots[0].value[..] == (if want { "new" } else { "prior" }) && c.n == 1 && c.peak == 1); k += 1;
    } } }
}
