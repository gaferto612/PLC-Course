/* ============================================================
   PLC-FastTrack — site-wide interactivity
   - Animated stat counters
   - Scroll-reveal sections
   - Mini "scan cycle" PLC demo on the landing page
   - Roadmap progress tracker (localStorage) + progress rail
   ============================================================ */

(function () {
  /* Tell the stylesheet that JS is alive. Until this class lands, .plc-reveal
     blocks stay fully visible — otherwise a blocked or failed script would
     leave most of the landing page permanently at opacity 0. */
  document.documentElement.classList.add("plc-js");

  /* ---------- Animated counters ---------- */
  function animateCounter(el) {
    // The reveal observer can see a counter both directly and via its
    // container; without this guard the animation restarts mid-flight.
    if (el.dataset.counted === "1") return;
    el.dataset.counted = "1";

    const target = parseFloat(el.dataset.count || "0");
    const suffix = el.dataset.suffix || "";
    const duration = 1200;
    const start = performance.now();
    const fmt = target % 1 === 0
      ? (v) => Math.round(v).toLocaleString()
      : (v) => v.toFixed(1);

    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) {
      el.textContent = fmt(target) + suffix;
      return;
    }

    function frame(now) {
      const t = Math.min((now - start) / duration, 1);
      const eased = 1 - Math.pow(1 - t, 3);
      el.textContent = fmt(target * eased) + suffix;
      if (t < 1) requestAnimationFrame(frame);
    }
    requestAnimationFrame(frame);
  }

  /* ---------- IntersectionObserver: reveals + counters ---------- */
  function initReveal() {
    const reveals = document.querySelectorAll(".plc-reveal");
    const counters = document.querySelectorAll("[data-count]");
    if (!("IntersectionObserver" in window)) {
      reveals.forEach((r) => r.classList.add("is-in"));
      counters.forEach(animateCounter);
      return;
    }
    const io = new IntersectionObserver(
      (entries) => {
        entries.forEach((entry) => {
          if (!entry.isIntersecting) return;
          entry.target.classList.add("is-in");
          if (entry.target.matches("[data-count]")) animateCounter(entry.target);
          entry.target.querySelectorAll &&
            entry.target.querySelectorAll("[data-count]").forEach(animateCounter);
          io.unobserve(entry.target);
        });
      },
      { threshold: 0.18 }
    );
    reveals.forEach((r) => io.observe(r));
    counters.forEach((c) => io.observe(c));
  }

  /* ---------- Mini scan-cycle demo ---------- */
  // Inputs: Start (latching), Stop (momentary), Sensor (momentary)
  // Logic: Run := (Start OR Run) AND NOT Stop
  //        Lamp := Run
  //        Alarm := Run AND Sensor
  //
  // Note on the Stop bit: this demo drives `Stop` to 1 when pressed, so the
  // rung reads `AND NOT Stop`. On real hardware the button is wired NC and the
  // input bit is 1 when *un*pressed, which flips the ladder symbol — see the
  // Sprint 3 cheat sheet. The panel label says so explicitly.
  function initScanDemo() {
    const root = document.getElementById("plc-demo");
    if (!root || root.dataset.wired === "1") return;
    root.dataset.wired = "1";

    const state = { Start: false, Stop: false, Sensor: false, Run: false };

    const $ = (sel) => root.querySelector(sel);
    const lampRun   = $('[data-out="Run"]');
    const lampLamp  = $('[data-out="Lamp"]');
    const lampAlarm = $('[data-out="Alarm"]');
    const rung      = $('[data-rung]');
    const stepLabel = $('[data-step]');

    const btnStart  = $('[data-btn="Start"]');
    const btnStop   = $('[data-btn="Stop"]');
    const btnSensor = $('[data-btn="Sensor"]');

    let timers = [];
    const clearTimers = () => { timers.forEach(clearTimeout); timers = []; };

    function paint(step) {
      lampRun.classList.toggle("is-on", state.Run);
      lampLamp.classList.toggle("is-on", state.Run);
      lampAlarm.classList.toggle("is-on", state.Run && state.Sensor);
      btnStart.classList.toggle("is-pressed", state.Start);
      btnStart.setAttribute("aria-pressed", String(state.Start));
      if (step) stepLabel.textContent = step;
    }

    function scan() {
      // Re-entrant clicks used to interleave two scans and leave the momentary
      // inputs latched on; cancel any scan already in flight first.
      clearTimers();

      // 1. Read inputs (already in state)
      stepLabel.textContent = "1 · Read inputs";
      rung.textContent = `START=${+state.Start}  STOP=${+state.Stop}  SENSOR=${+state.Sensor}`;
      timers.push(setTimeout(() => {
        // 2. Execute logic
        stepLabel.textContent = "2 · Execute logic";
        state.Run = (state.Start || state.Run) && !state.Stop;
        rung.textContent = `Run := (Start OR Run) AND NOT Stop  ⇒ ${+state.Run}`;
        timers.push(setTimeout(() => {
          // 3. Update outputs
          paint("3 · Update outputs");
          // momentary inputs reset after the scan
          state.Stop = false;
          state.Sensor = false;
          btnStop.classList.remove("is-pressed");
          btnSensor.classList.remove("is-pressed");
        }, 350));
      }, 350));
    }

    btnStart.addEventListener("click", () => {
      state.Start = !state.Start;
      scan();
    });
    btnStop.addEventListener("click", () => {
      state.Stop = true;
      state.Start = false;
      btnStop.classList.add("is-pressed");
      scan();
    });
    btnSensor.addEventListener("click", () => {
      state.Sensor = true;
      btnSensor.classList.add("is-pressed");
      scan();
    });

    paint("Idle · press an input");
    rung.textContent = "Run := (Start OR Run) AND NOT Stop";
  }

  /* ---------- Shared progress model ----------
     The roadmap on the start page and the dashboard table read and write the
     same store, so ticking a sprint in one place shows up in the other.
     v1 held booleans (done / not done); v2 holds a status string so the
     dashboard can express "in progress" too. v1 data is migrated on read. */
  const PROGRESS_KEY = "plc-fasttrack-progress-v2";
  const LEGACY_KEY = "plc-fasttrack-progress-v1";
  const STATUSES = ["none", "progress", "done"];

  function loadProgress() {
    let raw = {};
    try { raw = JSON.parse(localStorage.getItem(PROGRESS_KEY) || "null") || null; } catch (_) { raw = null; }
    if (raw) return raw;
    // Migrate the old boolean store rather than silently losing someone's ticks.
    let legacy = {};
    try { legacy = JSON.parse(localStorage.getItem(LEGACY_KEY) || "{}"); } catch (_) {}
    const migrated = {};
    Object.keys(legacy).forEach((k) => { if (legacy[k]) migrated[k] = "done"; });
    return migrated;
  }

  function saveProgress(state) {
    try { localStorage.setItem(PROGRESS_KEY, JSON.stringify(state)); } catch (_) {}
  }

  function statusOf(state, id) {
    return STATUSES.indexOf(state[id]) > 0 ? state[id] : "none";
  }

  /* ---------- Progress tracker (localStorage) on roadmap ---------- */
  function initProgress() {
    const steps = document.querySelectorAll(".plc-step[data-sprint-id]");
    if (!steps.length) return;
    const done = loadProgress();

    const railFill = document.querySelector(".plc-rail__fill");
    const railLabel = document.querySelector(".plc-rail__label");

    function save() { saveProgress(done); }

    function paintRail() {
      const total = steps.length;
      const count = Array.prototype.filter.call(
        steps, (s) => statusOf(done, s.dataset.sprintId) === "done").length;
      if (railFill) railFill.style.inset = `0 ${100 - (count / total) * 100}% 0 0`;
      if (railLabel) {
        railLabel.textContent = count
          ? `${count} of ${total} complete`
          : `${total} steps · tick one off as you finish it`;
      }
    }

    function toggle(step, id) {
      const isDone = statusOf(done, id) === "done";
      if (isDone) delete done[id]; else done[id] = "done";
      step.classList.toggle("is-done", !isDone);
      const check = step.querySelector(".plc-step__check");
      if (check) {
        check.textContent = statusOf(done, id) === "done" ? "✓" : "○";
        check.setAttribute("aria-pressed", String(statusOf(done, id) === "done"));
        check.setAttribute(
          "aria-label",
          `${statusOf(done, id) === "done" ? "Mark incomplete" : "Mark complete"}: ${
            (step.querySelector(".plc-step__title") || {}).textContent || id
          }`
        );
      }
      step.classList.remove("is-progress");
      save();
      paintRail();
    }

    steps.forEach((step) => {
      const id = step.dataset.sprintId;
      if (statusOf(done, id) === "done") step.classList.add("is-done");
      else if (statusOf(done, id) === "progress") step.classList.add("is-progress");

      // A real, tappable control. Alt-click is a keyboard-only gesture and is
      // unreachable on a phone, which is where most of this course gets read.
      if (!step.querySelector(".plc-step__check")) {
        const check = document.createElement("button");
        check.type = "button";
        check.className = "plc-step__check";
        check.textContent = statusOf(done, id) === "done" ? "✓" : "○";
        check.setAttribute("aria-pressed", String(statusOf(done, id) === "done"));
        check.setAttribute(
          "aria-label",
          `${statusOf(done, id) === "done" ? "Mark incomplete" : "Mark complete"}: ${
            (step.querySelector(".plc-step__title") || {}).textContent || id
          }`
        );
        check.addEventListener("click", (e) => {
          e.preventDefault();
          e.stopPropagation();
          toggle(step, id);
        });
        step.appendChild(check);
      }

      // Keep the alt-click shortcut for people who already know it.
      step.addEventListener("click", (e) => {
        if (e.altKey) {
          e.preventDefault();
          toggle(step, id);
        }
      });
    });

    paintRail();
  }

  /* ---------- Progress dashboard table ---------- */
  function initDashboard() {
    const root = document.querySelector(".plc-dash");
    if (!root) return;
    const rows = root.querySelectorAll("tr[data-sprint-id]");
    if (!rows.length) return;

    const state = loadProgress();
    const fill = root.querySelector(".plc-dash__fill");
    const countEl = root.querySelector(".plc-dash__count");
    const resetBtn = root.querySelector(".plc-dash__reset");

    const LABEL = { none: "Not started", progress: "In progress", done: "Done" };
    const ICON = { none: "⬜", progress: "🟡", done: "✅" };

    function paintRow(row) {
      const id = row.dataset.sprintId;
      const s = statusOf(state, id);
      const cell = row.querySelector(".plc-dash__status");
      row.className = `is-${s}`;
      const name = (row.querySelector("strong") || {}).textContent || id;
      cell.innerHTML =
        `<button type="button" class="plc-dash__btn" ` +
        `aria-label="${name}: ${LABEL[s]}. Activate to change status.">` +
        `<span aria-hidden="true">${ICON[s]}</span> ${LABEL[s]}</button>`;
      cell.querySelector("button").addEventListener("click", () => {
        const next = STATUSES[(STATUSES.indexOf(s) + 1) % STATUSES.length];
        if (next === "none") delete state[id]; else state[id] = next;
        saveProgress(state);
        paintRow(row);
        paintSummary();
      });
    }

    function paintSummary() {
      const total = rows.length;
      let done = 0, prog = 0;
      rows.forEach((r) => {
        const s = statusOf(state, r.dataset.sprintId);
        if (s === "done") done++;
        else if (s === "progress") prog++;
      });
      if (fill) fill.style.width = `${(done / total) * 100}%`;
      if (countEl) {
        countEl.textContent = done === total
          ? `All ${total} steps complete — go build something.`
          : `${done} of ${total} complete` + (prog ? ` · ${prog} in progress` : "");
      }
    }

    rows.forEach(paintRow);
    paintSummary();

    if (resetBtn) {
      resetBtn.addEventListener("click", () => {
        if (!window.confirm("Clear your saved progress for all steps?")) return;
        Object.keys(state).forEach((k) => delete state[k]);
        saveProgress(state);
        rows.forEach(paintRow);
        paintSummary();
      });
    }
  }

  function init() {
    initReveal();
    initScanDemo();
    initProgress();
    initDashboard();
  }

  /* Material's `navigation.instant` swaps page content over XHR, so
     DOMContentLoaded fires only for the very first page of a session. Hook
     Material's own `document$` observable when it exists so the landing page
     still initialises when reached via in-site navigation. */
  if (window.document$ && typeof window.document$.subscribe === "function") {
    window.document$.subscribe(init);
  } else if (document.readyState !== "loading") {
    init();
  } else {
    document.addEventListener("DOMContentLoaded", init);
  }
})();
