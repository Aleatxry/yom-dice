# AI Log: ทอยชะตา พญายม

บันทึกว่าใช้ AI ทำอะไร ไว้เล่าในเกณฑ์ "AI-Assisted Build" (250 คะแนน) และกรอกฟอร์ม

| วันที่ | เครื่องมือ | งาน | สิ่งที่ AI ช่วย / สิ่งที่เราตัดสินใจเอง |
| --- | --- | --- | --- |
| 2026-12-11 | Claude Code (Sonnet 5.5) | ตั้งโปรเจกต์ Hardhat + `Charms.sol` | AI อ่าน Builder Hub kit แล้วพบว่าต้องใช้ evmVersion `istanbul` + OpenZeppelin 5.0.2 (ไม่ใช่ paris) กันปัญหา invalid opcode บน Mainnet |
| 2026-12-11 | Claude Code | ออกแบบลายเซ็น claim | AI ชี้ช่องโหว่ในสเปกเดิม 3 จุด: score ไม่ถูกเซ็น (ปลอมอันดับได้), ลายเซ็น Testnet ใช้ซ้ำบน Mainnet ได้, `{id}` ใน uri ไม่ตรงชื่อไฟล์ → เปลี่ยนเป็น EIP-712 ผูก chainId + contract, ทีมเลือกเพิ่ม score ในลายเซ็น และใส่แผนสำรองจำกัดวันละ 1 ชิ้นไว้ใน contract |
| 2026-12-11 | Claude Code | เทส contract | เขียนเทส 18 ข้อ (mint, ซ้ำ, ลายเซ็นปลอม, ช่วง ID, แก้ score, ข้าม chain, จำกัดรายวัน) + สคริปต์สแกน opcode ต้องห้าม |
| 2026-12-11 | Claude Code | อ่าน Builder Hub kit ทั้งหมด | AI พบว่า KUB Mainnet ไม่มีระบบจ่าย gas แทน ผู้เล่นใหม่จะ mint ไม่ได้ → เพิ่ม `claimFor` ให้ backend จ่าย gas แต่ NFT ไปเข้าผู้เล่นในลายเซ็นเสมอ (+5 เทส รวม 23) และตัดสินใจไม่ใช้ Durian Entropy เพราะ SDK ลิขสิทธิ์ปิดขัดกับ repo สาธารณะ |
| 2026-12-11 | Claude Code | metadata เครื่องราง 10 ชิ้น | รวมข้อมูลเครื่องรางไว้ใน `charms.json` ไฟล์เดียว, สคริปต์สร้าง metadata ERC-1155 + รูป pixel 16×16 ชั่วคราว + เทส |
