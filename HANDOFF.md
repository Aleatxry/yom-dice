# HANDOFF

อัปเดตล่าสุด 2026-12-11

## เสร็จแล้ว
- repo `~/yom-dice` (private repo github.com/Aleatxry/yom-dice)
- `contracts/`: Hardhat 2.30 + toolbox 5 + OpenZeppelin 5.0.2, evm istanbul
- `Charms.sol` + เทส 18 ข้อผ่าน, `npm run check` ไม่เจอ opcode ต้องห้าม (runtime 8,250 bytes)
- `scripts/deploy.js` ส่งแบบ legacy + gasPrice จาก RPC, กันใช้ deployer = signer

## Fluke ต้องทำเอง (AI ไม่รันธุรกรรม)
1. สร้าง wallet 2 ตัว (deployer, signer) ใน MetaMask แยกจาก wallet ส่วนตัว
2. ขอ tKUB ให้ deployer ที่ faucet.kubchain.com
3. ใน `contracts/`: `npx hardhat vars set DEPLOYER_PRIVATE_KEY` (วาง key ตอนมันถาม ไม่ต้องพิมพ์ในคำสั่ง)
4. `npm run check` แล้ว
   `SIGNER_ADDRESS=0x... METADATA_BASE_URI=https://<โดเมนชั่วคราว>/metadata/ npx hardhat run scripts/deploy.js --network kubTestnet`
5. รันคำสั่ง verify ที่สคริปต์พิมพ์ออกมา แล้วส่ง address + tx hash มาให้ AI

## ขั้นต่อไป
- metadata 1.json–10.json (ข้อ 3)
- เว็บ Vite + React + Privy (ข้อ 4)
- ตกลงอัลกอริทึม PRNG กับคนทำ GameMaker (แนะนำ mulberry32)
