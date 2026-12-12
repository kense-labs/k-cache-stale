import std;
import cache_stale from "..";
fn main() {
    var c = cache_stale::Cache { .. }; var other = cache_stale::Cache { .. }; assert(cache_stale::init(c, 2) && cache_stale::init(other, 1));
    var a = cache_stale::Work { .. }; var b = cache_stale::Work { .. }; var j = cache_stale::Work { .. }; var out = str("old");
    assert(cache_stale::refresh_entry(c, "a", 1, 5, a, out) == 2 && a.ticket > 0 && out == "old");
    assert(cache_stale::refresh_entry(c, "b", 1, 5, b, out) == 2 && cache_stale::refresh_entry(c, "c", 2, 5, j, out) == 4);
    assert(cache_stale::refresh_entry(other, "a", 1, 5, j, out) == 2 && cache_stale::complete(other, a, 2, true, "wrong", 10, 20) == 5);
    assert(cache_stale::complete(other, j, 2, true, "own", 10, 20) == 0);
    assert(cache_stale::complete(c, b, 2, true, "B", 10, 20) == 0 && cache_stale::complete(c, a, 3, true, "A", 10, 20) == 0);
    assert(cache_stale::refresh_entry(c, "a", 4, 9, j, out) == 0 && out == "A");
    assert(cache_stale::refresh_entry(c, "c", 5, 9, j, out) == 2 && c.evicted == 1 && c.peak == 2);
    assert(cache_stale::complete(c, j, 6, true, "C", 10, 20) == 0 && cache_stale::refresh_entry(c, "b", 6, 9, b, out) == 2 && c.evicted == 2);
    assert(cache_stale::complete(c, b, 7, false, "", 0, 0) == 6 && c.n == 1);
    assert(cache_stale::refresh_entry(c, "c", 10, 15, a, out) == 1 && a.ticket > 0 && out == "C");
    assert(cache_stale::refresh_entry(c, "c", 11, 14, j, out) == 1 && j.ticket == 0);
    assert(cache_stale::refresh_entry(c, "c", 15, 21, b, out) == 1 && b.ticket != a.ticket);
    assert(cache_stale::complete(c, a, 16, true, "late", 30, 40) == 5 && cache_stale::complete(c, b, 17, false, "", 0, 0) == 6);
    out.clear(); assert(cache_stale::refresh_entry(c, "c", 20, 25, j, out) == 2 && out.len == 0 && c.hits == 1 && c.stale == 3 && c.misses == 5);
    assert(cache_stale::complete(c, j, 21, true, "new", 40, 40) == 0 && cache_stale::refresh_entry(c, "c", 22, 33, j, out) == 0 && out == "new");
    assert(cache_stale::refresh_entry(other, "a", 4, 8, j, out) == 0 && out == "own" && cache_stale::stale_diagnostic(5) == "obsolete refresh"); print("E2E OK");
}
