// scr_yom_bridge — Script asset (ฟังก์ชันต้องอยู่ใน Script ไม่ใช่ใน event)
function yom_report_stage(_stage, _score) {
    if (!global.yom_is_web) return;
    yom_send(json_stringify({ type: "stage", runId: global.run_id, stage: _stage, score: _score }));
}
function yom_report_end(_win, _stage, _score, _actions) {
    if (!global.yom_is_web) return;
    yom_send(json_stringify({
        type: "end", runId: global.run_id, result: _win ? "win" : "lose",
        seed: global.yom_seed0, stage: _stage, score: _score, actions: _actions
    }));
}
