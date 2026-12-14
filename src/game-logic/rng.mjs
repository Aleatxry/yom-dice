// xorshift32 ต้องตรงกับ GML (scr_yom_rng.gml) ทุกบิต
export function makeRng(seed) {
  let x = seed >>> 0;
  if (x === 0) x = 1;
  return {
    next() { x ^= x << 13; x ^= x >>> 17; x ^= x << 5; x >>>= 0; return x; },
    stick() { return (this.next() % 6) + 1; },
  };
}
