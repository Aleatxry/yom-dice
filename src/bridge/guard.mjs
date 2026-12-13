// รับ "end" ได้ครั้งเดียวต่อ runId ที่ออกให้จริง ข้อความซ้ำหรือ runId แปลกปลอมถูกทิ้ง
export function createRunGuard() {
  const open = new Set();
  const done = new Set();
  return {
    issue(runId) { open.add(runId); },
    // คืน true ถ้ารับได้ (ครั้งแรกของ runId นี้) นอกนั้น false
    acceptEnd(runId) {
      if (!open.has(runId) || done.has(runId)) return false;
      done.add(runId);
      return true;
    },
    // ข้อความ stage รับได้เฉพาะ runId ที่ยังไม่จบ
    acceptStage(runId) { return open.has(runId) && !done.has(runId); },
  };
}
