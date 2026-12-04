/* =========================================================
   EmergenC â€” One city. Two surfaces.
   Centered hero â†’ LGU walkthrough â†’ desktop-to-phone morph â†’
   citizen walkthrough. Every tab gets one feature and one line.
   ========================================================= */
(() => {
  const $ = (sel, root = document) => root.querySelector(sel);
  const $$ = (sel, root = document) => [...root.querySelectorAll(sel)];
  const reduced = () => matchMedia('(prefers-reduced-motion: reduce)').matches;

  const rootEl = $('[data-dashboard]');
  const citizenFrame = $('#citizen-frame');
  const lguFrame = $('#lgu-frame');
  const cursor = $('[data-cursor]');
  const cursorLabel = $('[data-cursor-label]');
  const cursorGlow = $('[data-cursor-glow]');
  const toastEl = $('[data-toast]');
  const copyEl = $('[data-tour-copy]');
  const copyKicker = $('[data-tour-kicker]');
  const copyTitle = $('[data-tour-title]');
  const copyBody = $('[data-tour-body]');
  const copyCount = $('[data-tour-count]');
  const phaseOne = $('[data-phase-one]');
  const phaseTwo = $('[data-phase-two]');

  const state = {
    running: false,
    phase: 'intro',
    token: 0,
    autoTimer: 0,
    step: 0,
    autoplay: false,
    paused: false,
    busy: false,
    stepDone: false,
    programmatic: 0,
  };
  const SESSION_KEY = 'emergenc-demo-v3';
  const pos = { x: innerWidth * 0.6, y: innerHeight * 0.42 };

  let toastTimer;
  function toast(message) {
    if (!toastEl) return;
    toastEl.textContent = message;
    toastEl.classList.add('is-visible');
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => toastEl.classList.remove('is-visible'), 2200);
  }

  /* ---------- formation ---------- */
  function form() {
    requestAnimationFrame(() => {
      document.body.classList.remove('is-forming');
      document.body.classList.add('is-formed');
      setTimeout(() => document.body.classList.add('is-ready'), 2500);
    });
    clearTimeout(state.autoTimer);
    updateControls();
  }
  form();

  /* ---------- cursor ---------- */
  function placeCursor() {
    cursor.style.transform = `translate3d(${pos.x}px, ${pos.y}px, 0)`;
    cursorGlow.style.transform = `translate3d(${pos.x - 190}px, ${pos.y - 190}px, 0)`;
    cursor.classList.toggle('is-left', pos.x > innerWidth - 190);
    cursor.classList.toggle('is-up', pos.y > innerHeight - 100);
  }
  placeCursor();

  function moveCursor(x, y, label, duration = 980) {
    if (label) cursorLabel.textContent = label;
    if (reduced()) { pos.x = x; pos.y = y; placeCursor(); return Promise.resolve(); }
    const fx = pos.x, fy = pos.y;
    const t0 = performance.now();
    const motion = new Promise((resolve) => {
      const tick = (t) => {
        const k = Math.min((t - t0) / duration, 1);
        const e = 1 - Math.pow(1 - k, 4);
        pos.x = fx + (x - fx) * e;
        pos.y = fy + (y - fy) * e;
        placeCursor();
        if (k < 1) requestAnimationFrame(tick); else resolve();
      };
      requestAnimationFrame(tick);
    });
    /* A background tab throttles rAF; never let the tour stall on it. */
    return Promise.race([motion, sleep(duration + 260)]);
  }

  function ripple() {
    const r = document.createElement('span');
    r.className = 'cursor-ripple';
    cursor.appendChild(r);
    setTimeout(() => r.remove(), 700);
  }

  /* ---------- iframe fit ---------- */
  const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
  const docOf = (frame) => { try { return frame.contentDocument; } catch { return null; } };

  const CITIZEN_FIT = `
    html, body { margin: 0 !important; padding: 0 !important; height: 844px !important; overflow: hidden !important; background: #E7EEE8 !important; }
    .prototype-bar { display: none !important; }
    .phone-stage { display: block !important; width: 390px !important; height: 844px !important; padding: 0 !important; margin: 0 !important; }
    .phone { width: 390px !important; height: 844px !important; padding: 0 !important; margin: 0 !important; border-radius: 0 !important; background: transparent !important; box-shadow: none !important; }
    .phone::after { display: none !important; }
    .phone-screen { height: 844px !important; border-radius: 0 !important; }
    .screen.is-active { animation: none !important; }
    .toast { display: none !important; }
  `;
  const LGU_FIT = `
    html, body { margin: 0 !important; background: #EEF4EF !important; }
    body { overflow-x: hidden !important; }
    .toast { z-index: 5 !important; }
  `;
  function injectFit() {
    for (const [frame, css] of [[citizenFrame, CITIZEN_FIT], [lguFrame, LGU_FIT]]) {
      try {
        const doc = docOf(frame);
        if (!doc?.head) continue;
        let style = doc.getElementById('dash-fit');
        if (!style) { style = doc.createElement('style'); style.id = 'dash-fit'; doc.head.appendChild(style); }
        style.textContent = css;
      } catch { /* not ready */ }
    }
  }
  const wireFrames = () => { injectFit(); bindFrameSync(); };
  citizenFrame.addEventListener('load', wireFrames);
  lguFrame.addEventListener('load', wireFrames);
  wireFrames();
  setTimeout(wireFrames, 900);

  /* ---------- outro scene ---------- */
  const outroEl = $('.outro');
  const outroLguFrame = $('#outro-lgu-frame');
  const outroPhoneFrame = $('#outro-phone-frame');
  const outroPhoneApp = $('#outro-phone-app');
  const outroPhoneScreen = outroPhoneFrame?.querySelector('.outro-phone-screen');
  const OUTRO_QUAD_PCT = [
    [30.46781539026222, 6.482595412332865],
    [83.36397045933249, 0.9803944484674328],
    [63.856158643345985, 96.0184085167648],
    [10.209706202149734, 94.51780081659355],
  ];

  function fitOutro() {
    if (!outroEl) return;
    const scale = Math.min(innerWidth / 1920, innerHeight / 1080);
    outroEl.style.setProperty('--outro-scale', Math.max(scale, .2).toFixed(4));
  }
  addEventListener('resize', fitOutro);
  fitOutro();

  /* ---------- tour stage — continuous fit (same fit at any zoom/window) ---------- */
  const tourStageEl = $('.screen-stage');
  function fitTourStage() {
    if (!tourStageEl) return;
    const scale = Math.min(1, (innerWidth - 24) / 1390, (innerHeight - 60) / 840);
    tourStageEl.style.zoom = Math.max(scale, .2).toFixed(4);
  }
  addEventListener('resize', fitTourStage);
  fitTourStage();

  function homographyMatrix(w, h, quad) {
    const src = [[0, 0], [w, 0], [w, h], [0, h]];
    const A = [];
    const B = [];
    for (let i = 0; i < 4; i++) {
      const [x, y] = src[i];
      const [u, v] = quad[i];
      A.push([x, y, 1, 0, 0, 0, -x * u, -y * u]); B.push(u);
      A.push([0, 0, 0, x, y, 1, -x * v, -y * v]); B.push(v);
    }
    for (let c = 0; c < 8; c++) {
      let p = c;
      for (let r = c + 1; r < 8; r++) if (Math.abs(A[r][c]) > Math.abs(A[p][c])) p = r;
      [A[c], A[p]] = [A[p], A[c]];
      [B[c], B[p]] = [B[p], B[c]];
      const piv = A[c][c];
      for (let k = c; k < 8; k++) A[c][k] /= piv;
      B[c] /= piv;
      for (let r = 0; r < 8; r++) {
        if (r === c) continue;
        const f = A[r][c];
        if (!f) continue;
        for (let k = c; k < 8; k++) A[r][k] -= f * A[c][k];
        B[r] -= f * B[c];
      }
    }
    const [a, b, c, d, e, f, g, hh] = B;
    return `matrix3d(${a}, ${d}, 0, ${g}, ${b}, ${e}, 0, ${hh}, 0, 0, 1, 0, ${c}, ${f}, 0, 1)`;
  }

  function placeOutroPhone() {
    if (!outroPhoneFrame || !outroPhoneScreen) return;
    const w = outroPhoneFrame.clientWidth;
    const h = outroPhoneFrame.clientHeight;
    if (!w || !h) return;
    const quad = OUTRO_QUAD_PCT.map(([px, py]) => [(px / 100) * w, (py / 100) * h]);
    outroPhoneScreen.style.transform = homographyMatrix(390, 844, quad);
  }
  const outroMockup = outroPhoneFrame?.querySelector('img');
  if (outroMockup) {
    if (outroMockup.complete && outroMockup.naturalWidth) placeOutroPhone();
    else outroMockup.addEventListener('load', placeOutroPhone);
  }

  function outroFit(doc) {
    if (!doc?.head) return;
    let style = doc.getElementById('outro-fit');
    if (!style) { style = doc.createElement('style'); style.id = 'outro-fit'; doc.head.appendChild(style); }
    return style;
  }

  function primeOutroScreens() {
    try {
      const lguDoc = docOf(outroLguFrame);
      if (lguDoc) {
        outroFit(lguDoc).textContent = LGU_FIT;
        if (lguDoc.querySelector('.login-screen.is-active')) lguDoc.querySelector('[data-login-submit]')?.click();
        lguDoc.querySelector('.rail-link[data-panel="facilities"]')?.click();
      }
    } catch { /* not ready */ }
    try {
      const doc = docOf(outroPhoneApp);
      if (doc) {
        outroFit(doc).textContent = CITIZEN_FIT;
        doc.querySelector('.tab[data-go="care"]')?.click();
      }
    } catch { /* not ready */ }
    placeOutroPhone();
  }
  function primeOutroScreensSoon() {
    primeOutroScreens();
    setTimeout(primeOutroScreens, 700);
    setTimeout(primeOutroScreens, 1600);
  }
  outroLguFrame?.addEventListener('load', primeOutroScreens);
  outroPhoneApp?.addEventListener('load', primeOutroScreens);

  function visibleEl(frame, selector) {
    const doc = docOf(frame);
    if (!doc) return null;
    const active = doc.querySelector('.screen.is-active') || doc.querySelector('.lgu-view.is-active');
    return active?.querySelector(selector) || doc.querySelector(selector);
  }

  function pointFor(frame, el) {
    if (!el || !frame.contentWindow) return null;
    const fr = frame.getBoundingClientRect();
    const sx = fr.width / frame.contentWindow.innerWidth;
    const sy = fr.height / frame.contentWindow.innerHeight;
    const er = el.getBoundingClientRect();
    return {
      x: fr.left + (er.left + er.width / 2) * sx,
      y: fr.top + (er.top + er.height / 2) * sy,
    };
  }

  async function aim(frame, selector, label, { click = false, after = 700, settle = 450 } = {}) {
    const el = visibleEl(frame, selector);
    if (!el) return null;
    try { el.scrollIntoView({ block: 'center', inline: 'center', behavior: 'instant' }); } catch { /* noop */ }
    await sleep(settle);
    const er = el.getBoundingClientRect();
    if (er.width < 2 || er.height < 2) return null;
    const p = pointFor(frame, el);
    if (!p) return null;
    await moveCursor(p.x, p.y, label, 980);
    if (click) {
      ripple();
      programmaticClick(el);
      await sleep(after);
    }
    return el;
  }

  function programmaticClick(el) {
    if (!el) return false;
    state.programmatic += 1;
    try { el.click(); } finally { state.programmatic -= 1; }
    return true;
  }

  async function typeIn(frame, selector, text, speed = 42) {
    const el = visibleEl(frame, selector);
    if (!el) return;
    el.focus();
    el.value = '';
    el.dispatchEvent(new Event('input', { bubbles: true }));
    if (reduced()) {
      el.value = text;
      el.dispatchEvent(new Event('input', { bubbles: true }));
      return;
    }
    for (const ch of text) {
      if (!state.running || state.paused) return;
      el.value += ch;
      el.dispatchEvent(new Event('input', { bubbles: true }));
      await sleep(speed);
    }
  }

  function directClick(frame, selector) {
    const doc = docOf(frame);
    if (!doc) return false;
    const el = doc.querySelector(selector);
    if (!el) return false;
    programmaticClick(el);
    return true;
  }

  function citizenGo(name) {
    const doc = docOf(citizenFrame);
    if (!doc) return;
    const el = doc.querySelector(`.tab[data-go="${name}"]`) || doc.querySelector(`[data-go="${name}"]`);
    programmaticClick(el);
    const screen = doc.querySelector(`[data-screen="${name}"]`);
    if (screen) screen.scrollTop = 0;
  }

  function lguSignIn() {
    const doc = docOf(lguFrame);
    if (!doc) return;
    if (doc.querySelector('.login-screen.is-active')) programmaticClick(doc.querySelector('[data-login-submit]'));
    else programmaticClick(doc.querySelector('.rail-link[data-panel="facilities"]'));
  }

  function lguOpenLogin() {
    const doc = docOf(lguFrame);
    if (!doc || doc.querySelector('.login-screen.is-active')) return;
    (doc.querySelector('.rail-link[data-login]') || doc.querySelector('[data-login]'))?.click();
  }

  function filterFacilities(query) {
    const doc = docOf(lguFrame);
    if (!doc) return;
    const q = query.toLowerCase();
    doc.querySelectorAll('[data-panel-view="facilities"] tbody tr').forEach((row) => {
      row.style.display = row.textContent.toLowerCase().includes(q) ? '' : 'none';
    });
  }
  function restoreFacilities() {
    const doc = docOf(lguFrame);
    doc?.querySelectorAll('[data-panel-view="facilities"] tbody tr').forEach((row) => { row.style.display = ''; });
  }
  function closeDeepSearch() {
    const doc = docOf(lguFrame);
    const modal = doc?.querySelector('[data-ds-modal]');
    if (modal) {
      modal.hidden = true;
      modal.style.display = 'none';
    }
    if (doc?.body) doc.body.style.overflow = '';
  }

  /* ---------- copy ---------- */
  const TOUR = [
    { kicker: 'LGU Â· The desk', title: 'The city desk', body: 'One verified record, kept current by the City Health Office.' },
    { kicker: 'LGU Â· Facilities', title: 'Find the record', body: 'Search the verified directory by name, barangay, or service.' },
    { kicker: 'LGU Â· DeepSearch', title: 'One search, both registries', body: 'Facilities and assistance in one query; candidates stay drafts.' },
    { kicker: 'LGU Â· Record', title: 'The record', body: 'Identity, location, contacts, services, verification.' },
    { kicker: 'LGU Â· Assistance', title: 'Help, with a source', body: 'Programmes every citizen can see â€” DeepSearch works here too.' },
    { kicker: 'LGU Â· Settings', title: 'Rules that keep it true', body: 'Freshness, publication, and the app composition.' },
    { kicker: 'Handoff', title: 'The same record, in hand', body: 'The desktop record becomes the citizen app.' },
    { kicker: 'Citizen Â· Care', title: 'Care near you', body: 'Verified facilities, nearest ER, one calm place.' },
    { kicker: 'Citizen Â· Facility', title: 'Trust under stress', body: 'ER status, services, and provenance in one surface.' },
    { kicker: 'Citizen Â· Map', title: 'To the entrance', body: 'Pins mirror the record; routing lands at the gate.' },
    { kicker: 'Citizen Â· Saved', title: 'Ready offline', body: 'Facilities, programmes, and people on device.' },
    { kicker: 'Citizen Â· You', title: 'You, in one place', body: 'Profile, hotlines, privacy, and preferences.' },
    { kicker: 'Citizen Â· SOS', title: '911 stays the call', body: 'A call shortcut, not a case or a tracked response.' },
  ];

  async function setCopy(index) {
    if (!copyEl) return;
    copyEl.classList.add('is-out');
    await sleep(180);
    const item = TOUR[index];
    copyKicker.textContent = item.kicker;
    copyTitle.textContent = item.title;
    copyBody.textContent = item.body;
    copyCount.textContent = `${String(index + 1).padStart(2, '0')} / ${String(TOUR.length).padStart(2, '0')}`;
    copyEl.classList.remove('is-out');
    await sleep(160);
  }

  /* ---------- phases ---------- */
  function setPhase(phase) {
    state.phase = phase;
    rootEl.dataset.phase = phase;
    if (phase === 'lgu' || phase === 'morph') {
      phaseOne?.classList.add('is-active');
      phaseTwo?.classList.remove('is-active');
    } else if (phase === 'citizen' || phase === 'complete') {
      phaseOne?.classList.remove('is-active');
      phaseTwo?.classList.add('is-active');
    } else {
      phaseOne?.classList.remove('is-active');
      phaseTwo?.classList.remove('is-active');
    }
  }

  /* ---------- session + controls ---------- */
  function saveSession() {
    try {
      localStorage.setItem(SESSION_KEY, JSON.stringify({
        step: state.step,
        phase: state.phase,
        autoplay: state.autoplay,
        paused: state.paused,
        stepDone: state.stepDone,
        ts: Date.now(),
      }));
    } catch { /* storage unavailable */ }
  }

  function readSession() {
    try {
      const raw = localStorage.getItem(SESSION_KEY);
      if (!raw) return null;
      const saved = JSON.parse(raw);
      if (!saved || !Number.isFinite(saved.step)) return null;
      if (Date.now() - saved.ts > 1000 * 60 * 60 * 8) return null;
      return saved;
    } catch { return null; }
  }

  function clearSession() {
    try { localStorage.removeItem(SESSION_KEY); } catch { /* noop */ }
  }

  function updateControls() {
    const intro = state.phase === 'intro';
    const playing = state.autoplay && !state.paused && state.running;
    const label = intro
      ? 'Autoplay the walkthrough'
      : state.autoplay
        ? (state.paused ? 'Resume' : 'Pause')
        : 'Autoplay';
    const icon = playing ? 'pause' : 'play_arrow';

    $$('[data-autoplay-label]').forEach((el) => { el.textContent = label; });
    $$('[data-autoplay-icon]').forEach((el) => { el.textContent = icon; });
    $$('[data-action="autoplay"]').forEach((el) => {
      el.classList.toggle('is-playing', playing);
      el.setAttribute('aria-pressed', String(playing));
    });
    rootEl.classList.toggle('is-paused', state.paused);
    rootEl.classList.toggle('is-autoplay', playing);

    const toCitizen = $('[data-action="to-citizen"]');
    if (toCitizen) toCitizen.hidden = !(state.running && (state.phase === 'lgu' || state.phase === 'morph'));
  }

  function alive(token) {
    return state.running && !state.paused && token === state.token;
  }

  function waitFor(frame, selector, timeout = 4200) {
    const t0 = performance.now();
    return new Promise((resolve) => {
      const tick = () => {
        if (visibleEl(frame, selector)) { resolve(true); return; }
        if (performance.now() - t0 >= timeout) { resolve(false); return; }
        setTimeout(tick, 100);
      };
      tick();
    });
  }

  /* ---------- adaptive surface sync ---------- */
  function bindFrameSync() {
    const lguDoc = docOf(lguFrame);
    if (lguDoc && !lguDoc.__dashSync) {
      lguDoc.addEventListener('click', () => onFrameClick('lgu'), true);
      lguDoc.__dashSync = true;
    }
    const citizenDoc = docOf(citizenFrame);
    if (citizenDoc && !citizenDoc.__dashSync) {
      citizenDoc.addEventListener('click', () => onFrameClick('citizen'), true);
      citizenDoc.__dashSync = true;
    }
  }

  function onFrameClick(phase) {
    if (state.programmatic > 0 || !state.running) return;
    setTimeout(() => syncSurface(phase), 260);
  }

  function currentLguStep() {
    const doc = docOf(lguFrame);
    if (!doc) return 0;
    const modal = doc.querySelector('[data-ds-modal]');
    if (modal && modal.hidden === false && modal.style.display !== 'none') return 2;
    const panel = doc.querySelector('.lgu-view.is-active')?.dataset.panelView;
    if (panel === 'facility-editor') return 3;
    if (panel === 'assistance') return 4;
    if (panel === 'settings') return 5;
    if (panel === 'facilities') return 1;
    return 0;
  }

  function currentCitizenStep() {
    const screen = docOf(citizenFrame)?.querySelector('.screen.is-active')?.dataset.screen;
    const map = { care: 7, facility: 8, map: 9, saved: 10, you: 11, sos: 12 };
    return map[screen] ?? 7;
  }

  function syncSurface(phase) {
    if (!state.running) return;
    const mapped = phase === 'citizen' ? currentCitizenStep() : currentLguStep();
    clearTimeout(state.autoTimer);
    state.token += 1;
    state.busy = false;
    state.step = mapped;
    state.stepDone = true;
    state.phase = mapped < 6 ? 'lgu' : mapped === 6 ? 'morph' : 'citizen';
    setPhase(state.phase);
    setCopy(mapped);
    updateControls();
    saveSession();

    if (state.autoplay && !state.paused) {
      state.autoTimer = setTimeout(() => {
        if (state.running && state.autoplay && !state.paused) playStep(Math.min(mapped + 1, STEPS.length));
      }, 2000);
    }
  }

  /* ---------- steps ---------- */
  const STEPS = [
    {
      copy: 0,
      run: async (token) => {
        restoreFacilities();
        closeDeepSearch();
        citizenGo('care');
        await waitFor(lguFrame, '.login-screen.is-active, .lgu-view.is-active', 2600);
        if (!alive(token)) return;
        const doc = docOf(lguFrame);
        if (doc?.querySelector('.login-screen.is-active')) {
          await aim(lguFrame, '[data-login-submit]', 'Open the desk', { click: true, after: 1200, settle: 600 });
        } else {
          await aim(lguFrame, '.rail-link[data-panel="facilities"]', 'Facilities', { click: true, after: 900, settle: 400 });
        }
      },
    },
    {
      copy: 1,
      run: async (token) => {
        closeDeepSearch();
        await aim(lguFrame, '.rail-link[data-panel="facilities"]', 'Facilities', { click: true, after: 700, settle: 320 });
        if (!alive(token)) return;
        await aim(lguFrame, '[data-panel-view="facilities"] .search input', 'Search directory', { click: true, after: 320, settle: 500 });
        await typeIn(lguFrame, '[data-panel-view="facilities"] .search input', 'district');
        filterFacilities('district');
        await sleep(1400);
      },
    },
    {
      copy: 2,
      run: async (token) => {
        closeDeepSearch();
        await aim(lguFrame, '.rail-link[data-panel="facilities"]', 'Facilities', { click: true, after: 700, settle: 320 });
        if (!alive(token)) return;
        await aim(lguFrame, '[data-panel-view="facilities"] [data-ds-open]', 'DeepSearch', { click: false, settle: 350 });
        directClick(lguFrame, '[data-panel-view="facilities"] [data-ds-open]');
        await sleep(750);
        if (!alive(token)) return;
        await aim(lguFrame, '[data-ds-query]', 'Facilities + assistance', { click: false, settle: 300 });
        await typeIn(lguFrame, '[data-ds-query]', 'medical', 42);
        await aim(lguFrame, '[data-ds-run]', 'Run DeepSearch', { click: false, settle: 300 });
        directClick(lguFrame, '[data-ds-run]');
        await sleep(2400);
        if (!alive(token)) return;
        await aim(lguFrame, '[data-ds-import]', 'Import facility', { click: false, settle: 300 });
        directClick(lguFrame, '[data-ds-import]');
        await sleep(950);
        await aim(lguFrame, '.ds-close', 'Close discovery', { click: false, settle: 250 });
        closeDeepSearch();
        await sleep(650);
      },
    },
    {
      copy: 3,
      run: async (token) => {
        closeDeepSearch();
        await aim(lguFrame, '.rail-link[data-panel="facilities"]', 'Facilities', { click: true, after: 700, settle: 320 });
        await sleep(250);
        if (!alive(token)) return;
        await aim(lguFrame, '[data-panel-view="facilities"] .facility-actions [data-panel="facility-editor"]', 'Open record', { click: true, after: 1200, settle: 420 });
        await sleep(1700);
      },
    },
    {
      copy: 4,
      run: async (token) => {
        closeDeepSearch();
        await aim(lguFrame, '.rail-link[data-panel="assistance"]', 'Assistance', { click: true, after: 900, settle: 400 });
        await sleep(600);
        if (!alive(token)) return;
        await aim(lguFrame, '[data-panel-view="assistance"] [data-ds-open]', 'DeepSearch', { click: false, settle: 350 });
        directClick(lguFrame, '[data-panel-view="assistance"] [data-ds-open]');
        await sleep(750);
        await aim(lguFrame, '[data-ds-query]', 'Both registries', { click: false, settle: 300 });
        await typeIn(lguFrame, '[data-ds-query]', 'medical', 42);
        await aim(lguFrame, '[data-ds-run]', 'Run DeepSearch', { click: false, settle: 300 });
        directClick(lguFrame, '[data-ds-run]');
        await sleep(2400);
        if (!alive(token)) return;
        await aim(lguFrame, '[data-ds-open-programme]', 'Open programme', { click: false, settle: 300 });
        directClick(lguFrame, '[data-ds-open-programme]');
        await sleep(900);
        await aim(lguFrame, '[data-panel-view="assistance"] [aria-label="Edit programme"]', 'Open programme', { click: true, after: 900, settle: 300 });
        await sleep(1300);
      },
    },
    {
      copy: 5,
      run: async (token) => {
        await aim(lguFrame, '.rail-link[data-panel="settings"]', 'Settings', { click: true, after: 900, settle: 400 });
        await sleep(500);
        if (!alive(token)) return;
        await aim(lguFrame, '[data-subtab="composition"]', 'Citizen app', { click: true, after: 900, settle: 300 });
        await sleep(700);
        await aim(lguFrame, '[data-subview="composition"] .btn-primary', 'Publish manifest', { click: true, after: 900, settle: 300 });
        await sleep(1700);
      },
    },
    {
      copy: 6,
      run: async (token) => {
        await sleep(1350);
        if (!alive(token)) return;
        await aim(citizenFrame, '.home-top', 'Citizen app', { settle: 260 });
        await sleep(1000);
      },
    },
    {
      copy: 7,
      run: async (token) => {
        citizenGo('care');
        await sleep(550);
        if (!alive(token)) return;
        await aim(citizenFrame, '.home-search input', 'Search care', { click: true, after: 320, settle: 360 });
        await typeIn(citizenFrame, '.home-search input', 'district hospital', 46);
        await sleep(1200);
      },
    },
    {
      copy: 8,
      run: async (token) => {
        citizenGo('care');
        await sleep(300);
        if (!alive(token)) return;
        await aim(citizenFrame, '.best-card [data-go="facility"]', 'Open record', { click: true, after: 1200, settle: 400 });
        await sleep(1500);
        if (!alive(token)) return;
        await aim(citizenFrame, '.facility-back', 'Back to care', { click: true, after: 700, settle: 300 });
      },
    },
    {
      copy: 9,
      run: async (token) => {
        await aim(citizenFrame, '.tab[data-go="map"]', 'Map', { click: true, after: 900, settle: 320 });
        await sleep(1500);
      },
    },
    {
      copy: 10,
      run: async (token) => {
        await aim(citizenFrame, '.tab[data-go="saved"]', 'Saved', { click: true, after: 900, settle: 320 });
        await sleep(700);
        if (!alive(token)) return;
        await aim(citizenFrame, '[data-segment="contacts"]', 'Contacts', { click: true, after: 700, settle: 260 });
        await sleep(1200);
      },
    },
    {
      copy: 11,
      run: async (token) => {
        await aim(citizenFrame, '.tab[data-go="you"]', 'You', { click: true, after: 900, settle: 320 });
        await sleep(700);
        if (!alive(token)) return;
        await aim(citizenFrame, '.switch', 'Preferences', { click: true, after: 700, settle: 260 });
        await sleep(1300);
      },
    },
    {
      copy: 12,
      run: async (token) => {
        await aim(citizenFrame, '.sos-button', 'SOS', { click: true, after: 1200, settle: 320 });
        await sleep(2100);
      },
    },
  ];

  /* ---------- controller ---------- */
  async function playStep(index) {
    if (!state.running) return;
    if (index >= STEPS.length) { complete(); return; }

    clearTimeout(state.autoTimer);
    const token = ++state.token;
    state.busy = true;
    state.stepDone = false;
    state.step = index;
    state.paused = false;
    document.body.classList.remove('is-paused');
    const step = STEPS[index];

    setPhase(index < 6 ? 'lgu' : index === 6 ? 'morph' : 'citizen');
    updateControls();
    saveSession();

    await setCopy(step.copy);
    if (!alive(token)) return;
    try { await step.run(token); } catch { /* step interrupted */ }
    if (!alive(token)) return;

    state.busy = false;

    if (index === 6) {
      setPhase('citizen');
      await setCopy(7);
      state.step = 7;
      saveSession();
      if (state.autoplay && !state.paused) {
        state.autoTimer = setTimeout(() => {
          if (state.running && state.autoplay && !state.paused) playStep(7);
        }, 1400);
      } else {
        state.stepDone = true;
        updateControls();
        saveSession();
      }
      return;
    }

    if (index === STEPS.length - 1) { complete(); return; }

    if (state.autoplay && !state.paused) {
      state.autoTimer = setTimeout(() => {
        if (state.running && state.autoplay && !state.paused) playStep(index + 1);
      }, 1800);
    } else {
      state.stepDone = true;
      updateControls();
      saveSession();
    }
  }

  function startDemo(autoplay) {
    if (state.running) return;
    clearTimeout(state.autoTimer);
    state.running = true;
    state.autoplay = autoplay;
    state.paused = false;
    state.step = 0;
    state.stepDone = false;
    state.busy = false;
    document.body.classList.add('is-formed', 'is-ready', 'is-sequence');
    document.body.classList.remove('is-forming', 'is-complete', 'is-paused');
    $('[data-action="advance"]')?.classList.add('is-pushing');
    setPhase('lgu');
    updateControls();
    saveSession();
    playStep(0);
  }

  function complete() {
    clearTimeout(state.autoTimer);
    state.running = false;
    state.busy = false;
    state.step = STEPS.length - 1;
    state.stepDone = true;
    state.autoplay = false;
    state.paused = false;
    document.body.classList.add('is-complete');
    document.body.classList.remove('is-sequence', 'is-paused');
    setPhase('complete');
    updateControls();
    saveSession();
    primeOutroScreensSoon();
    toast('One record. Two surfaces.');
  }

  function pauseDemo() {
    if (!state.running) return;
    state.paused = true;
    state.autoplay = true;
    state.token += 1;
    clearTimeout(state.autoTimer);
    state.busy = false;
    state.stepDone = false;
    document.body.classList.add('is-paused');
    updateControls();
    saveSession();
    toast('Autoplay paused');
  }

  function toggleAutoplay() {
    if (!state.running) { startDemo(true); return; }
    if (state.autoplay && !state.paused) { pauseDemo(); return; }

    state.autoplay = true;
    state.paused = false;
    state.token += 0;
    clearTimeout(state.autoTimer);
    document.body.classList.remove('is-paused');
    updateControls();
    saveSession();

    if (state.busy) return;
    const next = state.stepDone ? Math.min(state.step + 1, STEPS.length) : state.step;
    playStep(next);
  }

  function nextStep() {
    if (!state.running) { startDemo(false); return; }
    clearTimeout(state.autoTimer);
    state.autoplay = false;
    state.paused = false;
    state.token += 1;
    state.busy = false;
    document.body.classList.remove('is-paused');
    const next = state.step + 1;
    if (next >= STEPS.length) { complete(); return; }
    updateControls();
    saveSession();
    playStep(next);
  }

  function toCitizen() {
    if (state.phase === 'citizen' || state.phase === 'complete') return;
    if (!state.running) { startDemo(false); return; }
    const wasAuto = state.autoplay && !state.paused;
    clearTimeout(state.autoTimer);
    state.autoplay = wasAuto;
    state.paused = false;
    state.token += 1;
    state.busy = false;
    state.step = 6;
    state.stepDone = false;
    document.body.classList.remove('is-paused');
    updateControls();
    saveSession();
    playStep(6);
  }

  function prepareSurface(step) {
    if (step < 6) {
      const enter = () => {
        lguSignIn();
        const panel = step === 4 ? 'assistance' : step === 5 ? 'settings' : 'facilities';
        directClick(lguFrame, `.rail-link[data-panel="${panel}"]`);
      };
      enter();
      window.setTimeout(enter, 1200);
    } else if (step >= 7) {
      const map = { 7: 'care', 8: 'facility', 9: 'map', 10: 'saved', 11: 'you', 12: 'sos' };
      citizenGo(map[step] || 'care');
    }
  }

  function openLguOnLaunch() {
    clearTimeout(state.autoTimer);
    state.running = true;
    state.autoplay = false;
    state.paused = false;
    state.step = 0;
    state.stepDone = true;
    state.busy = false;
    document.body.classList.add('is-formed', 'is-ready', 'is-sequence');
    document.body.classList.remove('is-forming', 'is-complete', 'is-paused');
    setPhase('lgu');
    prepareSurface(0);
    setCopy(0);
    updateControls();
    saveSession();
  }

  function restoreSession() {
    updateControls();
    if (new URLSearchParams(location.search).get('reset') === '1') {
      clearSession();
      return;
    }
    const saved = readSession();
    if (!saved) return;

    if (saved.phase === 'complete') {
      state.step = STEPS.length - 1;
      state.feature = 0;
      state.stepDone = true;
      state.running = false;
      state.autoplay = false;
      state.paused = false;
      document.body.classList.add('is-formed', 'is-ready', 'is-complete');
      document.body.classList.remove('is-forming', 'is-sequence');
      setPhase('complete');
      prepareSurface(state.step);
      setCopy(state.step);
      updateControls();
      primeOutroScreensSoon();
      return;
    }

    if (saved.step === 0 && saved.phase === 'lgu') {
      openLguOnLaunch();
      return;
    }

    state.step = Math.max(0, Math.min(STEPS.length - 1, Number(saved.step) || 0));
    state.autoplay = Boolean(saved.autoplay);
    state.paused = Boolean(saved.paused);
    state.stepDone = Boolean(saved.stepDone);
    state.running = true;
    state.busy = false;

    document.body.classList.add('is-formed', 'is-ready', 'is-sequence');
    document.body.classList.remove('is-forming');
    setPhase(state.step < 6 ? 'lgu' : state.step === 6 ? 'morph' : 'citizen');
    prepareSurface(state.step);
    setCopy(state.step);
    updateControls();

    if (state.autoplay && !state.paused) {
      const next = state.stepDone ? Math.min(state.step + 1, STEPS.length) : state.step;
      setTimeout(() => {
        if (state.running && state.autoplay && !state.paused) playStep(next);
      }, 700);
    }
  }

  function resetSequence() {
    clearTimeout(state.autoTimer);
    state.running = false;
    state.autoplay = false;
    state.paused = false;
    state.step = 0;
    state.stepDone = false;
    state.busy = false;
    state.token += 1;
    clearSession();
    $('[data-action="advance"]')?.classList.remove('is-pushing');
    document.body.classList.remove('is-sequence', 'is-complete', 'is-paused', 'is-formed', 'is-ready');
    document.body.classList.add('is-forming');
    setPhase('intro');
    copyEl?.classList.remove('is-out');
    cursor.style.opacity = '0';
    restoreFacilities();
    lguOpenLogin();
    citizenGo('care');
    updateControls();
    form();
  }

  /* ---------- launch / controls ---------- */
  $$('[data-action="autoplay"]').forEach((button) => {
    button.addEventListener('click', () => {
      if (!state.running) startDemo(true);
      else toggleAutoplay();
    });
  });
  $('[data-action="advance"]')?.addEventListener('click', () => {
    if (!state.running) startDemo(false);
    else nextStep();
  });
  $('[data-action="next"]')?.addEventListener('click', nextStep);
  $('[data-action="to-citizen"]')?.addEventListener('click', toCitizen);
  $$('[data-action="replay"]').forEach((button) => button.addEventListener('click', resetSequence));
  $$('[data-action="fullscreen"]').forEach((button) => button.addEventListener('click', async () => {
    try {
      if (document.fullscreenElement) await document.exitFullscreen();
      else await document.documentElement.requestFullscreen();
    } catch { toast('Fullscreen unavailable.'); }
  }));

  document.addEventListener('keydown', (event) => {
    if (event.key === 'Escape' && document.fullscreenElement) document.exitFullscreen().catch(() => {});
    if (event.key === ' ' && state.running) { event.preventDefault(); toggleAutoplay(); }
    if (event.key === 'Enter' && !state.running) startDemo(false);
  });

  restoreSession();
  updateControls();
  window.__demoState = state;
})();
