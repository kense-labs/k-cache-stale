namespace cache_stale;
import std;
import os;
struct Slot { key: u8[..255] = "", value: u8[..4096] = "", valid: bool = false, fresh: i64 = 0, expires: i64 = 0, rank: i64 = 0, ticket: i64 = 0, deadline: i64 = 0, }
struct Cache { slots: Slot[16] = [Slot { .. }; 16], capacity: i64 = 0, id: u64 = 0, clock: i64 = 0, seq: i64 = 0, n: i64 = 0, peak: i64 = 0, hits: i64 = 0, stale: i64 = 0, misses: i64 = 0, evicted: i64 = 0, }
struct Work { owner: u64 = 0, slot: i64 = 0, ticket: i64 = 0, key: u8[..255] = "", }
inline fn stale_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "fresh"; } if rc == 1 { return "stale"; } if rc == 2 { return "miss"; } if rc == 3 { return "invalid input"; } if rc == 4 { return "all slots refreshing"; } if rc == 5 { return "obsolete refresh"; } return "refresh failed";
}
inline fn init(c: Cache&, capacity: i64) -> bool {
    if capacity < 1 || capacity > 16 { return false; } c = Cache { capacity: capacity, id: random_seed(), .. }; return true;
}
inline fn is_stale_valid(s: const Slot&, now: i64) -> bool { return s.valid && now < s.expires; }
// At most one live work ticket per key. The worker runs outside the cache.
inline fn refresh_entry(c: Cache&, key: const u8[:], now: i64, lease: i64, job: Work&, out: u8[>..]&) -> i64 {
    let cap = min(c.capacity, 16);
    if cap < 1 || key.len == 0 || key.len > 255 || now < c.clock || lease <= now || c.seq >= 9223372036854775806 { return 3; }
    var index = -1; var victim = -1;
    let klen = key.len;
    for i in cap {
        if c.slots[i].key.len == klen && c.slots[i].key[..] == key { index = i; break; }
        if c.slots[i].ticket != 0 && now < c.slots[i].deadline { continue; }
        if victim < 0 || c.slots[i].key.len == 0 || (c.slots[victim & 15].key.len != 0 && c.slots[i].rank < c.slots[victim & 15].rank) { victim = i; }
    }
    if index < 0 {
        if victim < 0 { return 4; } index = victim & 15;
        if c.slots[index].key.len == 0 { c.n += 1; c.peak = max(c.peak, c.n); } else { c.evicted += 1; }
        c.slots[index] = Slot { key: key, .. };
    }
    let idx = index & 15;
    c.seq += 1; c.clock = now; c.slots[idx].rank = c.seq;
    job = Work { .. };
    if c.slots[idx].valid && now < c.slots[idx].fresh { out.clear(); out.append(c.slots[idx].value); c.hits += 1; return 0; }
    if c.slots[idx].ticket == 0 || now >= c.slots[idx].deadline {
        c.slots[idx].ticket = c.seq; c.slots[idx].deadline = lease; job = Work { c.id, idx, c.seq, c.slots[idx].key };
    }
    if is_stale_valid(c.slots[idx], now) { out.clear(); out.append(c.slots[idx].value); c.stale += 1; return 1; }
    c.misses += 1; return 2;
}
inline fn complete(c: Cache&, job: const Work&, now: i64, success: bool, value: const u8[:], fresh: i64, expires: i64) -> i64 {
    let cap = min(c.capacity, 16);
    if job.owner != c.id || job.slot < 0 || job.slot >= cap || job.ticket == 0 || now < c.clock { return 5; }
    let idx = job.slot & 15;
    if c.slots[idx].ticket != job.ticket || c.slots[idx].key[..] != job.key[..] || now >= c.slots[idx].deadline { return 5; }
    if success && (value.len > 4096 || fresh <= now || expires < fresh) { return 3; }
    c.clock = now; c.slots[idx].ticket = 0;
    if !success { if !c.slots[idx].valid { c.slots[idx] = Slot { .. }; c.n -= 1; } return 6; }
    c.slots[idx].valid = true; c.slots[idx].value = value;
    c.slots[idx].fresh = fresh; c.slots[idx].expires = expires; return 0;
}
