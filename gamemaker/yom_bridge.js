// yom_bridge.js — ไฟล์ JS Extension ของ GameMaker (HTML5) ใช้ตัวเดียวกันทั้งในเกมจริงและหน้าทดสอบ
// ห้ามใช้ import/export ไฟล์นี้เป็น script ธรรมดา
// หน้าที่: รับข้อความจากหน้าเว็บเก็บเข้าคิว ให้ GML ดึงไปอ่าน และส่งข้อความกลับไปหน้าเว็บ
(function () {
  var queue = [];
  window.addEventListener("message", function (e) {
    if (e.origin !== window.location.origin) return; // รับเฉพาะหน้าเว็บของเราเอง
    if (e.source !== window.parent) return;
    if (!e.data || typeof e.data !== "object" || e.data.yom !== 1) return;
    queue.push(JSON.stringify(e.data));
  });

  // GML: yom_poll() คืนข้อความ JSON 1 ข้อความ หรือ "" ถ้าไม่มี (เรียกใน Step event)
  window.yom_poll = function () { return queue.length ? queue.shift() : ""; };

  // GML: yom_in_frame() คืน 1 ถ้าเกมถูกฝังในหน้าเว็บของเรา (iframe) 0 ถ้าเปิดเกมตรงๆ (โหมดทดสอบ ไม่ต้องรอเว็บ)
  window.yom_in_frame = function () { return window.parent !== window ? 1 : 0; };

  // GML: yom_send(json_stringify(struct)) ส่งข้อความไปหน้าเว็บ คืน 1 ถ้าส่งได้
  window.yom_send = function (jsonString) {
    try {
      var msg = JSON.parse(jsonString);
      msg.yom = 1;
      window.parent.postMessage(msg, window.location.origin);
      return 1;
    } catch (err) { return 0; }
  };
})();
