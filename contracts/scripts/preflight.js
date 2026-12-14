// ตรวจก่อน deploy ไม่ส่งธุรกรรมใดๆ ไม่พิมพ์กุญแจ
//   SIGNER_ADDRESS=0x... METADATA_BASE_URI=https://.../ npx hardhat run scripts/preflight.js --network kubTestnet
const { ethers, network } = require("hardhat");
const { execSync } = require("child_process");

const results = [];
const ok = (name, detail = "") => results.push({ s: "ผ่าน ", name, detail });
const warn = (name, detail = "") => results.push({ s: "เตือน", name, detail });
const fail = (name, detail = "") => results.push({ s: "ไม่ผ่าน", name, detail });

(async () => {
  const want = network.config.chainId;
  if (!want) { console.log("ใช้กับ --network kubTestnet หรือ kubMainnet เท่านั้น"); process.exit(1); }

  // 1. RPC ตอบ และ chainId ตรง
  let chainId, gasPrice;
  try {
    chainId = Number((await ethers.provider.getNetwork()).chainId);
    gasPrice = BigInt(await ethers.provider.send("eth_gasPrice", []));
    chainId === want ? ok("RPC ตอบ และ chainId ตรง", `${chainId}`) : fail("chainId ไม่ตรง", `ได้ ${chainId} ต้องการ ${want}`);
    ok("ราคา gas จาก chain", `${ethers.formatUnits(gasPrice, "gwei")} gwei (legacy)`);
  } catch (e) { fail("เชื่อมต่อ RPC ไม่ได้", String(e.shortMessage ?? e.message).slice(0, 120)); }

  // 2. มีกุญแจ deployer ที่ใช้ได้
  const [deployer] = await ethers.getSigners();
  if (!deployer) fail("ไม่มีกุญแจ deployer ที่ใช้ได้", "ตั้งด้วย npx hardhat vars set DEPLOYER_PRIVATE_KEY (0x + 64 ตัว hex ไม่มีช่องว่าง)");
  else ok("มีกุญแจ deployer", `address ${deployer.address}`);

  // 3. SIGNER ถูกรูปแบบ และไม่ซ้ำ deployer
  const signer = process.env.SIGNER_ADDRESS;
  if (!signer || !ethers.isAddress(signer)) fail("SIGNER_ADDRESS ไม่ถูกต้อง", "ต้องเป็น address 0x... ของ wallet เซ็นรับรอง");
  else if (deployer && signer.toLowerCase() === deployer.address.toLowerCase()) fail("signer ซ้ำกับ deployer", "ต้องเป็นคนละ wallet");
  else ok("SIGNER_ADDRESS ถูกต้อง และไม่ซ้ำ deployer", signer);

  // 4. ลิงก์ metadata
  const base = process.env.METADATA_BASE_URI;
  if (!base || !base.endsWith("/")) fail("METADATA_BASE_URI ต้องลงท้ายด้วย /");
  else if (/invalid|REPLACE|localhost/i.test(base)) warn("METADATA_BASE_URI ยังเป็นค่าสมมติ", "เปลี่ยนทีหลังได้ด้วย setBaseURI");
  else ok("METADATA_BASE_URI", base);

  // 5. ยอดพอจ่ายค่า deploy (ประเมินจาก RPC จริง ไม่ส่งธุรกรรม) เผื่อ 50%
  if (deployer && gasPrice && signer && ethers.isAddress(signer) && base) {
    try {
      const F = await ethers.getContractFactory("Charms");
      const tx = await F.getDeployTransaction(deployer.address, signer, base);
      const gas = await ethers.provider.estimateGas({ ...tx, from: deployer.address });
      const need = (gas * gasPrice * 150n) / 100n;
      const bal = await ethers.provider.getBalance(deployer.address);
      const msg = `ยอด ${ethers.formatEther(bal)} · ค่า deploy ประเมิน ${ethers.formatEther(gas * gasPrice)} (เผื่อ 50% = ${ethers.formatEther(need)}) gas ${gas}`;
      bal >= need ? ok("ยอด deployer พอ", msg) : fail("ยอด deployer ไม่พอ", msg);
    } catch (e) { fail("ประเมินค่า deploy ไม่ได้", String(e.shortMessage ?? e.message).slice(0, 140)); }
  }

  // 6. ไม่มี opcode ต้องห้าม (รัน kub-compat-check)
  try { execSync("node scripts/kub-compat-check.js", { stdio: "pipe" }); ok("ตรวจ opcode ต้องห้ามบน KUB ผ่าน"); }
  catch { fail("kub-compat-check ไม่ผ่าน", "รัน npm run check ดูรายละเอียด"); }

  console.log(`\nตรวจก่อน deploy: ${network.name}\n`);
  for (const r of results) console.log(`[${r.s}] ${r.name}${r.detail ? " — " + r.detail : ""}`);
  const bad = results.filter((r) => r.s === "ไม่ผ่าน").length;
  console.log(bad ? `\nมี ${bad} ข้อที่ไม่ผ่าน ยังไม่ควร deploy` : "\nพร้อม deploy (ยังไม่ได้ส่งอะไรขึ้น chain)");
  process.exit(bad ? 1 : 0);
})();
