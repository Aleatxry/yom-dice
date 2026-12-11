import random, itertools, sys
from collections import Counter

HANDS = [  # name, base, mult
    ("yomaraj", 100, 8), ("four", 60, 5), ("lstraight", 50, 4), ("full", 40, 4),
    ("sstraight", 30, 3), ("three", 30, 3), ("twopair", 20, 2), ("pair", 10, 2), ("none", 0, 1)]

def matches(d):
    c = sorted(Counter(d).values(), reverse=True)
    s = set(d)
    out = ["none"]
    if c[0] >= 2: out.append("pair")
    if c[0] >= 3: out.append("three")
    if c[0] >= 4: out.append("four")
    if c[0] == 5: out.append("yomaraj")
    if (c[0] >= 3 and len(c) > 1 and c[1] >= 2) : out.append("full")
    if (c[0] >= 2 and len(c) > 1 and c[1] >= 2) or c[0] >= 4: out.append("twopair")
    if any(set(range(a, a+4)) <= s for a in (1, 2, 3)): out.append("sstraight")
    if s in ({1,2,3,4,5}, {2,3,4,5,6}): out.append("lstraight")
    return out

def score(d, curse1=False, charms=(), last=False):
    best = 0
    for name, base, mult in HANDS:
        if name not in matches(d): continue
        pts = sum(0 if (curse1 and x == 1) else x for x in d) + base
        m = mult
        if 1 in charms: pts += 3 * sum(1 for x in d if x % 2 == 0)
        if 4 in charms: pts += 6 * d.count(6)
        if 8 in charms and name in ("sstraight", "lstraight"): pts += 60
        if 3 in charms and name in ("pair", "twopair"): m += 1
        if 6 in charms: m += d.count(1)
        x = 1.0
        if 7 in charms and name in ("three", "full", "four", "yomaraj"): x *= 1.5
        if 9 in charms and last: x *= 2
        best = max(best, int(pts * m * x))
    return best

def choose_hold(d, maxhold=5):
    # greedy: try every hold mask, estimate EV by few samples is slow; use heuristic
    c = Counter(d)
    face, n = max(c.items(), key=lambda kv: (kv[1], kv[0]))
    s = set(d)
    # straight chase if 4 in a row and no triple
    for run in ([2,3,4,5,6], [1,2,3,4,5], [2,3,4,5], [3,4,5,6], [1,2,3,4]):
        have = [x for x in run if x in s]
        if len(have) >= 4 and n < 3:
            hold, used = [], set()
            for i, x in enumerate(d):
                if x in run and x not in used: hold.append(i); used.add(x)
            return hold[:maxhold]
    if n >= 2:
        hold = [i for i, x in enumerate(d) if x == face]
        # keep second pair too if full house possible
        others = [(v, k) for k, v in c.items() if k != face and v >= 2]
        if others and n == 3:
            hold += [i for i, x in enumerate(d) if x == others[0][1]]
        return hold[:maxhold]
    return [i for i, x in enumerate(d) if x >= 5][:maxhold]

def play_hand(rng, rerolls=2, maxhold=5, **kw):
    d = [rng.randint(1, 6) for _ in range(5)]
    for _ in range(rerolls):
        h = choose_hold(d, maxhold)
        if len(h) == 5: break
        d = [d[i] if i in h else rng.randint(1, 6) for i in range(5)]
    return d

def stage(rng, target, hands=4, rerolls=2, maxhold=5, curse1=False, charms=()):
    if 5 in charms: hands += 1
    if 2 in charms: rerolls += 1
    tot = 0
    for h in range(hands):
        d = play_hand(rng, rerolls, maxhold)
        tot += score(d, curse1, charms, last=(h == hands - 1))
        if tot >= target: return True, tot
    return False, tot

def run(rng, targets, stages_cfg, charms_start=(), temp=True):
    charms = list(charms_start)
    for i, (t, cfg) in enumerate(zip(targets, stages_cfg)):
        ok, _ = stage(rng, t, charms=tuple(charms), **cfg)
        if not ok: return i
        if temp and i < 2:
            pool = [c for c in range(1, 11) if c not in charms and c != 10]
            charms.append(rng.choice(pool))
    return 3

if __name__ == "__main__":
    rng = random.Random(1)
    N = 20000
    # hand score distribution
    for label, kw in [("plain", {}), ("curse1", {"curse1": True})]:
        xs = sorted(score(play_hand(rng)) if not kw else score(play_hand(rng), True) for _ in range(N))
        print(label, "hand median", xs[N//2], "p25", xs[N//4], "p75", xs[3*N//4], "mean", sum(xs)//N)
    # maxhold 2
    xs = sorted(score(play_hand(rng, maxhold=2)) for _ in range(N))
    print("hold<=2 hand median", xs[N//2], "mean", sum(xs)//N)

    cfgs = {
        "orig (300/800/2000, curse1 all? no: only s3)": ([300, 800, 2000], [{}, {}, {"curse1": True}]),
    }
    for t1 in [300]:
        for t2 in [500, 600, 700, 800]:
            for t3 in [800, 1000, 1200, 1500, 2000]:
                cfg = [{}, {"maxhold": 2}, {"curse1": True}]
                for start in [(), (4,), (7,), (9,)]:
                    res = Counter(run(rng, [t1, t2, t3], cfg, start) for _ in range(4000))
                    win = res[3] / 4000
                    if start == ():
                        print(f"targets {t1}/{t2}/{t3}  no-NFT win {win:.0%}  clear s1 {1-res[0]/4000:.0%} s2 {(res[2]+res[3])/4000:.0%}", end="")
                    else:
                        print(f" | +{start[0]} {win:.0%}", end="")
                print()
