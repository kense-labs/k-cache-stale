namespace cache_stale;
import std;
import os;
struct Slot { key: u8[..255] = "", value: u8[..4096] = "", valid: bool = false, fresh: i64 = 0, expires: i64 = 0, rank: i64 = 0, ticket: i64 = 0, deadline: i64 = 0, }
struct Cache { slots: Slot[16] = [Slot { .. }; 16], capacity: i64 = 0, id: u64 = 0, clock: i64 = 0, seq: i64 = 0, n: i64 = 0, peak: i64 = 0, hits: i64 = 0, stale: i64 = 0, misses: i64 = 0, evicted: i64 = 0, }
struct Work { owner: u64 = 0, slot: i64 = 0, ticket: i64 = 0, key: u8[..255] = "", }
fn stale_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "fresh"; } if rc == 1 { return "stale"; } if rc == 2 { return "miss"; } if rc == 3 { return "invalid input"; } if rc == 4 { return "all slots refreshing"; } if rc == 5 { return "obsolete refresh"; } return "refresh failed";
}
fn init(c: Cache&, capacity: i64) -> bool {
    if capacity < 1 || capacity > 16 { return false; } c = Cache { capacity: capacity, id: random_seed(), .. }; return true;
}
// At most one live work ticket per key. The worker runs outside the cache.
fn refresh_entry(c: Cache&, key: const u8[:], now: i64, lease: i64, job: Work&, out: u8[>..]&) -> i64 {
    if c.capacity < 1 || key.len == 0 || key.len > 255 || now < c.clock || lease <= now || c.seq >= 9223372036854775806 { return 3; }
    var index = -1; var victim = -1;
    for i in c.capacity {
        let s = c.slots[i]; if s.key[..] == key { index = i; break; }
        if s.ticket != 0 && now < s.deadline { continue; }
        if victim < 0 || s.key.len == 0 || (c.slots[victim].key.len != 0 && s.rank < c.slots[victim].rank) { victim = i; }
    }
    if index < 0 {
        if victim < 0 { return 4; } index = victim;
        if c.slots[index].key.len == 0 { c.n += 1; c.peak = max(c.peak, c.n); } else { c.evicted += 1; }
        c.slots[index] = Slot { key: key, .. };
    }
    c.seq += 1; c.clock = now; c.slots[index].rank = c.seq;
    let s = c.slots[index]; job = Work { .. };
    if s.valid && now < s.fresh { out.clear(); out.append(s.value); c.hits += 1; return 0; }
    if s.ticket == 0 || now >= s.deadline {
        c.slots[index].ticket = c.seq; c.slots[index].deadline = lease; job = Work { c.id, index, c.seq, s.key };
    }
    if s.valid && now < s.expires { out.clear(); out.append(s.value); c.stale += 1; return 1; }
    c.misses += 1; return 2;
}
fn complete(c: Cache&, job: const Work&, now: i64, success: bool, value: const u8[:], fresh: i64, expires: i64) -> i64 {
    if job.owner != c.id || job.slot < 0 || job.slot >= c.capacity || job.ticket == 0 || now < c.clock { return 5; }
    let s = c.slots[job.slot];
    if s.ticket != job.ticket || s.key[..] != job.key[..] || now >= s.deadline { return 5; }
    if success && (value.len > 4096 || fresh <= now || expires < fresh) { return 3; }
    c.clock = now; c.slots[job.slot].ticket = 0;
    if !success { if !s.valid { c.slots[job.slot] = Slot { .. }; c.n -= 1; } return 6; }
    c.slots[job.slot].valid = true; c.slots[job.slot].value = value;
    c.slots[job.slot].fresh = fresh; c.slots[job.slot].expires = expires; return 0;
}
