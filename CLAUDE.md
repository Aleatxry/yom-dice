# Loss and Woe (ชื่อเดิมระหว่างทำ: ทอยชะตา พญายม) — สรุปโปรเจกต์สำหรับ Claude Code

อ่านไฟล์นี้ก่อนเริ่มงานทุกครั้ง เป็นสรุปทุกอย่างที่ตัดสินใจไว้แล้ว สถานะงานล่าสุดอยู่ใน `HANDOFF.md`

## 1. งานแข่ง AI Arcade 2026

- จัดโดย KUB Chain + Superteam Thailand วันที่ 15 ธ.ค. 2569 ที่ FYI Center กรุงเทพฯ
- โจทย์: สร้างเกมที่เล่นได้จริงบน KUB Chain โดยใช้ AI ช่วยสร้าง (ตัวเกมไม่ต้องมี AI)
- ใช้ **KUB Mainnet เท่านั้น** (Chain ID 96) ซ้อมบน Testnet ได้
- ทีม 1–3 คน ส่งได้ 1 ผลงาน
- ฟอร์มส่งงานเปิด 15 ธ.ค. 09:00–17:00 น. แก้ได้จนปิด ประกาศ 30 ทีมสุดท้าย 18:00 น. แล้ว pitch
- Builder Hub: https://builder-hub-three.vercel.app/
- ~~เขียนโค้ดก่อนวันงานได้ไหม~~ **ตอบแล้ว: ผู้จัดยืนยันว่าทำก่อนได้** (เก็บภาพหน้าจอคำตอบไว้ใน `docs/`)

### เกณฑ์ตัดสิน (เต็ม 1,500)

| เกณฑ์ | คะแนน |
| --- | --- |
| KUB On-Chain Design & Utility | 350 |
| Gameplay & Fun Factor | 250 |
| AI-Assisted Build & Technical Execution | 250 |
| User Experience & Live Demo | 150 |
| Bonus: Solana Cross-Chain | +250 |
| Bonus: USDT In-Game Utility | +250 |

Bonus นับเฉพาะเมื่อเกณฑ์หลักครบ รางวัล 10,000 / 5,000 / 3,000 บาท

### ฟอร์มส่งงานต้องมี

ชื่อทีม สมาชิก อีเมล, ชื่อเกม + pitch 1 ประโยค + คำอธิบาย, ลิงก์เกม (เล่นบนมือถือได้), source code, วิดีโอเดโม ≤ 3 นาที, **contract address + tx hash จากเกมบน Mainnet**, อะไรอยู่บน chain และทำไม, เครื่องมือ AI ที่ใช้และใช้ทำส่วนไหน, (Bonus) หลักฐาน Solana / tx hash USDT

## 2. ตัวเกม

เกมทอยลูกเต๋าแบบโป๊กเกอร์สไตล์โรกไลก์ (แรงบันดาลใจ Dice of Kalma / Balatro แต่ธีมไทยของเราเอง ห้ามลอกชื่อ ภาพ หรือตัวละครต้นฉบับ) ผู้เล่นตายแล้วต้องทอยเต๋าชนะพญายมเพื่อคืนชีพ เครื่องรางที่ชนะได้เป็น NFT และพกเข้ารอบถัดไปได้

UI: pixel art ขาวดำ, เล่นด้วยการแตะบนมือถือ, รอบละ 3–5 นาที

### กติกา (ห้ามเปลี่ยนเองถ้าไม่ได้สั่ง)

- 1 รอบ = 3 ด่าน: ยมบาลเฝ้าประตู (เป้า 300), นายนิรยบาล (800), พญายม (2,000)
- แต่ละด่าน 4 มือ, 1 มือทอย 5 ลูก, ล็อกลูกแล้วทอยใหม่ได้ 2 ครั้ง
- บอส: ลูกหน้า 1 ไม่นับแต้ม
- แต้ม = (ผลรวมหน้าเต๋าทั้ง 5 ลูก + แต้มฐาน) × ตัวคูณ
- เข้าได้หลายมือ → เลือกมือที่แต้มสูงสุด
- ลำดับคิด: ผลรวมหน้าเต๋า → บวกแต้มจากเครื่องราง → บวกตัวคูณจากเครื่องราง → คูณตัวคูณสุดท้าย
- เริ่มรอบเลือกพกเครื่องราง NFT ได้ 1 ชิ้น, ผ่านด่าน 1 และ 2 เลือกเครื่องรางชั่วคราว 1 จาก 3 (ไม่ใช่ NFT), ถือได้สูงสุด 5 ชิ้น
- ชนะพญายม → mint เครื่องราง NFT 1 ชิ้น สุ่มความหายาก ธรรมดา 70% / หายาก 25% / ตำนาน 5%

| มือ | เงื่อนไข | แต้มฐาน | ตัวคูณ |
| --- | --- | --- | --- |
| ยมราช | 5 ลูกเหมือนกัน | 100 | ×8 |
| โฟร์ | 4 ลูกเหมือนกัน | 60 | ×5 |
| เรียงใหญ่ | 5 ลูกเรียง | 50 | ×4 |
| ฟูลเฮาส์ | ตอง + คู่ | 40 | ×4 |
| เรียงเล็ก | 4 ลูกเรียง | 30 | ×3 |
| ตอง | 3 ลูกเหมือนกัน | 30 | ×3 |
| สองคู่ | 2 คู่ | 20 | ×2 |
| คู่ | 2 ลูกเหมือนกัน | 10 | ×2 |
| ว่าง | — | 0 | ×1 |

### เครื่องราง 10 ชนิด (Token ID 1–10)

| ID | ชื่อ | ความหายาก | ความสามารถ |
| --- | --- | --- | --- |
| 1 | ตะกรุดเลขคู่ | ธรรมดา | ลูกหน้าคู่ +3 แต้มต่อลูก |
| 2 | เบี้ยแก้ | ธรรมดา | ทอยใหม่ +1 ครั้งต่อมือ |
| 3 | ผ้ายันต์ | ธรรมดา | มือคู่/สองคู่ ตัวคูณ +1 |
| 4 | พระหน้าหก | ธรรมดา | ลูกหน้า 6 +6 แต้มต่อลูก |
| 5 | ลูกประคำ | ธรรมดา | มือ +1 ต่อด่าน |
| 6 | แมวดำ | หายาก | ลูกหน้า 1 ให้ตัวคูณ +1 ต่อลูก (ใช้ไม่ได้ในด่านบอส) |
| 7 | ไม้เท้ายมบาล | หายาก | มือตองขึ้นไป ตัวคูณ ×1.5 |
| 8 | เข็มทิศเรียง | หายาก | มือเรียงเล็ก/ใหญ่ แต้มฐาน +60 |
| 9 | ตาชั่งพญายม | ตำนาน | มือสุดท้ายของด่าน ตัวคูณ ×2 |
| 10 | ดวงใจคืนชีพ | ตำนาน | แพ้แล้วรอด 1 ครั้งต่อรอบ กลับด่านเดิมพร้อม 1 มือ |

ตัวเลขทั้งหมดเป็นค่าเริ่มต้น ปรับหลังลองเล่น โดยเก็บไว้ในไฟล์ config ไฟล์เดียว

## 3. ทีมและหน้าที่

| คน | หน้าที่ |
| --- | --- |
| คนออกแบบ | ภาพ sprite (แนะนำ 16×16 px), UI, เสียง, เพลง, ภาพสไลด์, วิดีโอเดโม |
| คนทำ GameMaker | ตัวเกม: logic ทอย/คิดแต้ม, ด่าน, เครื่องราง, แอนิเมชัน, export เว็บ, ฝั่ง GML ของสะพานเชื่อม |
| Fluke (repo นี้) | ทุกอย่างที่แตะ chain และเว็บ: contract, เว็บห่อเกม, wallet, mint, backend กันโกง, Bonus, ข้อความในฟอร์ม/บท pitch |

**repo นี้คือส่วนของ Fluke** ไม่ได้มีตัวเกม GameMaker อยู่ข้างใน

## 4. สถาปัตยกรรม

```
หน้าเว็บ (Vite + React + TS, Vercel)
 ├─ Privy: ล็อกอิน Google/email/wallet
 ├─ อ่านเครื่องราง: balanceOfBatch ตอนเริ่มรอบ
 ├─ เกม GameMaker (web export) ฝังอยู่ในหน้า
 ├─ ปุ่ม mint + สถานะ 3 ขั้น + ลิงก์ KUB Scan
 └─ ตารางอันดับ (อ่าน event Claimed)
api/claim (Vercel function) → ตรวจผล → เซ็นรับรอง
contracts/src/Charms.sol (ERC-1155) บน KUB
```

ธุรกรรมต่อรอบมีแค่ 1–2 ครั้ง ระหว่างเล่นไม่แตะ chain

### สะพานเชื่อมเว็บ ↔ เกม (ตกลงกับคนทำเกม)

```
เว็บ → เกม:  { type: "charms", owned: [1, 2, 6] }
เกม → เว็บ:  { type: "win", runId, seed, actions, score }
```

- ฝั่ง JS (repo นี้) + ฝั่ง GML ผ่าน JS extension ของ GameMaker
- **ตัวสุ่มเลขจาก seed ต้องเป็นอัลกอริทึมเดียวกันทั้ง GML และ JS** (เช่น integer PRNG 32-bit) เพื่อให้ backend เล่นซ้ำตรวจผลได้

### Contract `Charms.sol` (สร้างแล้ว 2026-12-11)

- ERC-1155 (OpenZeppelin **5.0.2**) Token ID 1–10
- `uri(id)` คืน `{baseURI}{id}.json` แบบเลขฐานสิบ, `setBaseURI()` เฉพาะเจ้าของ
- `claim(bytes32 runId, uint256 tokenId, uint256 score, bytes sig)` mint 1 ชิ้นให้ `msg.sender` (ผู้เล่นจ่าย gas เอง)
- `claimFor(address player, ...)` ใครส่งก็ได้ แต่ NFT ไปเข้า `player` ในลายเซ็นเสมอ → **backend จ่าย gas แทนผู้เล่นที่ไม่มี KUB** (Mainnet ไม่มี gasless/paymaster ตาม kit)
- ความเสี่ยงที่ยังไม่ได้ทดสอบ: ERC-1155 mint ให้ wallet ที่เป็น contract (เช่น KUB Wallet smart account) จะ revert ถ้า wallet นั้นไม่รองรับ `onERC1155Received` ต้องลองบน Mainnet ด้วย KUB Wallet จริง
- ลายเซ็นเป็น **EIP-712** domain `{name: "Charms", version: "1", chainId, verifyingContract}`
  type `Claim(address player, bytes32 runId, uint256 tokenId, uint256 score)` โดย `player` ต้องเท่ากับ `msg.sender`
  (ผูก chainId + address ของ contract ไว้ ลายเซ็นจาก Testnet เลยเอาไปใช้บน Mainnet ไม่ได้)
- `claimed[runId]` กัน mint ซ้ำ, `setSigner()` เฉพาะเจ้าของ
- event `Claimed(player, tokenId, score, runId)` (score อยู่ในลายเซ็น จึงปลอมขึ้นตารางอันดับไม่ได้)
- แผนสำรอง `setDailyLimit(bool)` เฉพาะเจ้าของ: เปิดแล้ว wallet ละ 1 ชิ้นต่อวัน (UTC) ค่าเริ่มต้นปิด
- เทส 23 ข้อใน `contracts/test/Charms.test.js`

### Backend `api/claim`

- รับ wallet, runId, seed, actions → เล่นซ้ำด้วย logic คิดแต้ม JS (ต้องให้ผลตรงกับ GML ทุกมือ) → ชนะจริงค่อยสุ่มความหายาก → เซ็น EIP-712 `Claim(player, runId, tokenId, score)`
- **แผนสำรอง:** ถ้าไม่ทัน ตัดการเล่นซ้ำ แล้วเปิด `setDailyLimit(true)` บน contract เดิม (ไม่ต้อง deploy ใหม่)

### Bonus (ทำหลังสุด)

- USDT: ร้านสกินเต๋า 1 USDT (address ประกาศวันงาน) ลำดับ เช็กยอด → approve → จ่าย → รอยืนยัน → ปลดล็อก อ่าน `decimals` จาก contract
- Solana: เปิด Solana ใน Privy แล้ว mint "ตราคืนชีพ" (ถามผู้จัดว่าใช้ Devnet ได้ไหม)
- **ห้าม** เดิมพัน USDT กับผลลูกเต๋า หรือขายซองสุ่มด้วย USDT

## 5. โครงสร้าง repo

```
src/
  chain/      address, ABI, อ่าน/เขียน contract (viem)
  bridge/     รับ-ส่งข้อความกับเกม GameMaker
  game-logic/ logic คิดแต้มฉบับ JS (ใช้ใน backend + เทสเทียบกับ GML)
  ui/         หน้าเว็บ: ล็อกอิน, เลือกเครื่องราง, mint, ตารางอันดับ
public/
  game/       ไฟล์ web export จาก GameMaker
  metadata/   1.json – 10.json + รูปเครื่องราง
api/          Vercel function: claim
contracts/    โปรเจกต์ Hardhat แยก (package.json ของตัวเอง)
  src/        Charms.sol
  test/       เทส
  scripts/    deploy.js, kub-compat-check.js
ai-log.md     จด prompt สำคัญ ใช้เล่าตอน pitch
HANDOFF.md    สถานะล่าสุด + ขั้นต่อไป
```

## 6. ข้อมูลเทคนิค KUB (ตรวจกับ Builder Hub kit วันที่ 2026-12-09)

| | Mainnet | Testnet |
| --- | --- | --- |
| RPC | `https://rpc.bitkubchain.io` (สำรอง `https://rpc.kubchain.io`) | `https://rpc-testnet.bitkubchain.io` (ตัว `rpc-testnet.kubchain.io` ใช้ไม่ได้) |
| Chain ID | 96 | 25925 |
| เหรียญ | KUB | tKUB (faucet.kubchain.com 5 tKUB/24 ชม.) |
| Explorer | `https://www.kubscan.com` | `https://testnet.kubscan.com` |

- **Hardhat 2** (`hardhat@2` + `@nomicfoundation/hardhat-toolbox@5`) ไม่ใช่ Hardhat 3
- Compiler `evmVersion: "istanbul"` (ไม่ใช่ paris) **ห้ามเปลี่ยน** Mainnet ไม่รับ PUSH0/MCOPY/TLOAD/TSTORE/BASEFEE
- OpenZeppelin ต้องเป็น **5.0.2** (เวอร์ชันใหม่ใช้ mcopy)
- **Testnet รับ opcode ใหม่ แต่ Mainnet ไม่รับ** deploy บน Testnet ผ่าน ไม่ได้แปลว่า Mainnet ผ่าน ให้รัน `npm run check` ก่อน deploy ทุกครั้ง
- Mainnet ไม่รองรับ EIP-1559 → ธุรกรรม legacy (`type: 0` / `type: "legacy"`) + `gasPrice` จาก `eth_gasPrice` (ประมาณ 30 gwei) ห้าม hard-code
- Testnet มี base fee 30 gwei: legacy tx ที่ราคาต่ำกว่านั้นจะโดนปฏิเสธ
- Public RPC แบน IP ถ้า poll ถี่เกิน (HTTP 403 "error code: 1006") ให้ poll ทุก 10–15 วิ และ back off
- verify บน KUB Scan ใช้ Blockscout: `npx hardhat verify --network kubTestnet <address> <args...>`
- Privy: `@privy-io/react-auth` + viem, ใช้ `defineChain` เอง (chain `bitkub` ใน viem ชี้ explorer เก่า), KUB Wallet ล็อกอินผ่าน Privy ไม่ได้, embedded wallet เริ่มต้นไม่มีเหรียญ ต้องเติม KUB ให้ผู้เล่นก่อน mint
- KUB Wallet บน WalletConnect ไม่มี chain 25925 → ทดสอบ Testnet ด้วย MetaMask
- Reown AppKit มี KUB ในตัว: `import { bitkub } from '@reown/appkit/networks'`
- คู่มือให้ AI อ่านก่อนเขียนโค้ด chain: https://builder-hub-three.vercel.app/kits/privy-kub.md, kub-wallet-solana.md, kublerx-swap.md, durian-entropy.md, kub-wallet-connect.md, defi-kap20-launchpad.md, tougue-wallet-kit.md (prefix เดียวกัน)
- kit ทั้งหมดเก็บสำเนาไว้ที่ `docs/kub/kits/` (2026-12-11)
- USDT บน KUB ตาม kit: `0x21CdC3706B8C7B1836Df0E533Dd884069521350B` **6 decimals** แต่ address ทางการ**ประกาศวันงาน** ต้องเช็กอีกรอบ มี token ปลอมชื่อ USDT บน KubScan ด้วย, approve ต้องตั้งเป็น 0 ก่อนถ้ามีค่าเดิม, `transfer`/`approve` ไม่คืน bool
- ไม่ใช้ Durian Entropy: SDK ลิขสิทธิ์ปิด ห้ามใส่ repo สาธารณะ, ~0.016 KUB/ครั้ง, ไม่ใช่ VRF
- รางวัลตามหน้า Builder Hub: 10,000 / 6,000 / 4,000 บาท + ElevenLabs
- KUB Docs MCP: ติดตั้งแล้วใน Claude Code ชื่อ `kub-docs` (local scope ของโปรเจกต์นี้) ถามเรื่อง KUB ผ่าน MCP นี้ก่อนเดา
- docs ทางการเก็บไว้ใน `docs/kub/llms.txt` (สารบัญ) และ `docs/kub/llms-full.txt` (snapshot 2026-12-11) ใช้ grep หาได้
- docs ทางการแนะนำ `paris` แต่เราใช้ `istanbul` ตาม kit เพราะเก่ากว่าจึงปลอดภัยกว่า (ทั้งสองไม่มี PUSH0) และ RPC Testnet ใน docs (`rpc-testnet.kubchain.io`) ใช้ไม่ได้จริง ทดสอบแล้ว 2026-12-11 ให้ใช้ `rpc-testnet.bitkubchain.io`

## 7. ความปลอดภัย (ห้ามพลาด)

- ห้ามใส่ private key ในโค้ดหน้าเว็บ ห้าม commit ห้ามวางในแชต
- key ของ deployer ตั้งด้วย `npx hardhat vars set DEPLOYER_PRIVATE_KEY` (เก็บนอก repo)
- `.env` อยู่ใน `.gitignore` เสมอ
- ใช้ wallet แยก 2 ตัว: deployer และ signer (`deploy.js` จะไม่ยอมถ้าเป็นตัวเดียวกัน)
- ตัวแปรที่หน้าเว็บอ่านได้ขึ้นต้นด้วย `VITE_` และต้องเป็นค่าสาธารณะเท่านั้น
- key ของ signer อยู่ใน env ของ Vercel function เท่านั้น
- ก่อนส่งงาน ตรวจ repo ว่าไม่มี key หลุด

## 8. วิธีทำงานของ AI ใน repo นี้

1. ทำทีละ 1 ฟีเจอร์ บอกแผนสั้น ๆ ว่าจะแตะไฟล์ไหนก่อนแก้
2. logic และ contract เขียนเทสก่อน แล้วรัน `npm test` (ใน `contracts/` = Hardhat)
3. รัน `npm run build` ให้ผ่านก่อนบอกว่าเสร็จ (contract: `npm run check`)
4. ไม่แก้ไฟล์นอกขอบเขตที่สั่ง
5. ไม่แน่ใจเรื่องกติกา ให้ถาม ห้ามเดา
6. ห้าม deploy Mainnet หรือส่งธุรกรรมเอง ให้ Fluke เป็นคนรันคำสั่ง
7. performance: หน้าแรกโหลดเร็ว, โหลด Privy/โค้ด chain แบบ lazy, อ่าน contract เฉพาะตอนเริ่มรอบและหลัง mint
8. จด prompt/การตัดสินใจสำคัญลง `ai-log.md` และอัปเดต `HANDOFF.md` หลังงานใหญ่

## 9. ลำดับงานของ Fluke

1. ตั้ง wallet + tKUB + โปรเจกต์ Hardhat
2. `Charms.sol` + เทส + deploy Testnet
3. metadata 10 ไฟล์ (รูปชั่วคราวไปก่อน)
4. หน้าเว็บห่อเกม + Privy + อ่านเครื่องราง
5. สะพานเชื่อม (ทดสอบกับ export เปล่าจาก GameMaker ก่อน)
6. ปุ่ม mint + `api/claim`
7. deploy Mainnet + verify บน KUB Scan + เล่นจริง 1 รอบเก็บ tx hash
8. ตารางอันดับ → USDT → Solana
9. ข้อความในฟอร์ม, บท pitch, สรุปการใช้ AI จาก `ai-log.md`

## 10. Pitch (6 ขั้น)

Hook "คุณตายแล้ว ทางเดียวที่จะกลับมาคือทอยเต๋าชนะพญายม" → Live demo → เปิด KUB Scan ให้เห็นธุรกรรม mint แล้วกลับเข้าเกมให้เห็นว่าพกเครื่องรางได้ → Built with AI → Bonus → Next (โหมดแข่งเพื่อน, ลีก, ตลาดแลกเครื่องราง)

เตรียม: วิดีโอเดโมสำรอง, hotspot มือถือ, wallet เดโมมี KUB/USDT พอ, ซ้อมจับเวลา

## เอกสารที่เกี่ยวข้อง

- Game Design Doc: https://claude.ai/artifact/LhQpH7f45ez6uNKKYES3Ez
- แผนงานโปรเจกต์: https://claude.ai/artifact/HtPe9fSGhEDZ3gNXZixNH5
- ต้นแบบ UI pixel: https://claude.ai/artifact/AWyoomXk6CKRq7Jz2QQVRq
