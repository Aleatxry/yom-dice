# HANDOFF

อัปเดตล่าสุด 2026-12-11

## เสร็จแล้ว
- repo `~/yom-dice` (private repo github.com/Aleatxry/yom-dice)
- `contracts/`: Hardhat 2.30 + toolbox 5 + OpenZeppelin 5.0.2, evm istanbul
- `Charms.sol` + เทส 23 ข้อผ่าน, `npm run check` ไม่เจอ opcode ต้องห้าม (runtime 8,484 bytes)
  - มี `claimFor` ให้ backend จ่าย gas แทนผู้เล่น: wallet ของ backend ต้องมี KUB บน Mainnet (เป็น wallet ที่ 3 แยกจาก deployer/signer ได้)
- `scripts/deploy.js` ส่งแบบ legacy + gasPrice จาก RPC, กันใช้ deployer = signer
- metadata 10 ไฟล์ `public/metadata/{1..10}.json` + รูปชั่วคราว `img/{id}.svg` สร้างจาก `src/game-logic/charms.json` ด้วย `npm run metadata` (เทส `npm test` ผ่าน 3 ข้อ)
  - **ลิงก์รูปยังเป็น placeholder** ต้องรัน `SITE_URL=https://<โดเมนจริง> npm run metadata` ใหม่เมื่อรู้โดเมน
  - รูปจริงจากคนออกแบบ: วางทับ `public/metadata/img/{id}.svg` (ถ้าเป็น PNG ต้องแก้นามสกุลในสคริปต์)

## Fluke ต้องทำเอง (AI ไม่รันธุรกรรม)
1. สร้าง wallet 2 ตัว (deployer, signer) ใน MetaMask แยกจาก wallet ส่วนตัว
2. ขอ tKUB ให้ deployer ที่ faucet.kubchain.com
3. ใน `contracts/`: `npx hardhat vars set DEPLOYER_PRIVATE_KEY` (วาง key ตอนมันถาม ไม่ต้องพิมพ์ในคำสั่ง)
4. `npm run check` แล้ว
   `SIGNER_ADDRESS=0x... METADATA_BASE_URI=https://<โดเมนชั่วคราว>/metadata/ npx hardhat run scripts/deploy.js --network kubTestnet`
5. รันคำสั่ง verify ที่สคริปต์พิมพ์ออกมา แล้วส่ง address + tx hash มาให้ AI

## ขั้นต่อไป
- เว็บ Vite + React + Privy (ข้อ 4)
- ตกลงอัลกอริทึม PRNG กับคนทำ GameMaker (แนะนำ mulberry32)
