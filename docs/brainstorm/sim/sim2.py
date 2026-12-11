import random
from collections import Counter
from sim import run, stage, play_hand, score
rng = random.Random(7); N = 6000
s3opts = {"1s=0": {"curse1": True}, "reroll1": {"rerolls": 1}, "hold<=3": {"maxhold": 3}}
s2opts = {"s2 none": {}, "s2 hold<=2": {"maxhold": 2}, "s2 reroll1": {"rerolls": 1}}
for s2n, s2 in s2opts.items():
  for s3n, s3 in s3opts.items():
    for tg in ([200,500,900],[300,500,1000],[300,600,1000],[300,600,1200],[250,600,1100],[300,700,1200]):
      line=[]
      for start in [(),(4,),(7,),(9,),(6,)]:
        res=Counter(run(rng,tg,[{},s2,s3],start) for _ in range(N)); line.append(res[3]/N)
      print(f"{s2n:11} {s3n:8} {tg}  noNFT {line[0]:.0%}  +4 {line[1]:.0%} +7 {line[2]:.0%} +9 {line[3]:.0%} +6 {line[4]:.0%}")
