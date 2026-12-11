// ตรวจ bytecode ว่าไม่มี opcode ที่ KUB Mainnet ไม่รับ และขนาดไม่เกิน EIP-170
// รัน: npx hardhat compile && node scripts/kub-compat-check.js
const fs = require("fs");
const path = require("path");

const BANNED = {
  0x48: "BASEFEE",
  0x49: "BLOBHASH",
  0x4a: "BLOBBASEFEE",
  0x5c: "TLOAD",
  0x5d: "TSTORE",
  0x5e: "MCOPY",
  0x5f: "PUSH0",
};
const MAX_RUNTIME = 24576;

// เดิน opcode ทีละตัว ข้ามข้อมูลของ PUSH1–PUSH32 (0x60–0x7f) จะได้ไม่เจอ false positive
// หยุดที่ metadata ของ solc (2 ไบต์ท้ายบอกความยาว CBOR)
function scan(hex) {
  const code = Buffer.from(hex.replace(/^0x/, ""), "hex");
  const metaLen = code.length >= 2 ? code.readUInt16BE(code.length - 2) + 2 : 0;
  const end = metaLen < code.length ? code.length - metaLen : code.length;
  const found = [];
  for (let i = 0; i < end; i++) {
    const op = code[i];
    if (BANNED[op]) found.push(`${BANNED[op]} @${i}`);
    if (op >= 0x60 && op <= 0x7f) i += op - 0x5f;
  }
  return { found, size: code.length };
}

const file = path.join(__dirname, "..", "artifacts", "src", "Charms.sol", "Charms.json");
const art = JSON.parse(fs.readFileSync(file, "utf8"));
let ok = true;
for (const [label, hex] of [["creation", art.bytecode], ["runtime", art.deployedBytecode]]) {
  const { found, size } = scan(hex);
  console.log(`${label}: ${size} bytes, banned opcodes: ${found.length ? found.join(", ") : "none"}`);
  if (found.length) ok = false;
  if (label === "runtime" && size > MAX_RUNTIME) {
    console.log(`runtime too big: ${size} > ${MAX_RUNTIME}`);
    ok = false;
  }
}
console.log(ok ? "OK: safe for KUB Mainnet" : "FAIL: do not deploy");
process.exit(ok ? 0 : 1);
