/* Cinematic walkthrough engine. Presentation layer only: letterbox, captions,
   virtual cursor, spotlight, autoplay. It drives existing page controls
   (data-go / data-panel / data-segment) without changing page design. */
(() => {
  if (new URLSearchParams(location.search).get('embed') === '1') return;
  const $ = (sel, root = document) => root.querySelector(sel);
  const $$ = (sel, root = document) => Array.from(root.querySelectorAll(sel));
  const reduced = () => window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  const params = new URLSearchParams(location.search);
  const PAGE = document.body.classList.contains('citizen-page') ? 'citizen' : 'lgu';

  const state = {
    playing: false,
    paused: false,
    index: 0,
    controller: null,
    steps: [],
  };

  /* ---------- overlay ---------- */
  const overlay = document.createElement('div');
  overlay.innerHTML = `
    <div class="ct-letterbox-top"></div>
    <div class="ct-letterbox-bottom"></div>
    <div class="ct-vignette"></div>
    <div class="ct-grain"></div>
    <div class="ct-cursor" aria-hidden="true"><div class="ct-dot"></div><div class="ct-tag">Guide</div></div>
    <figure class="ct-caption" aria-live="polite">
      <div class="ct-kicker"><span class="ct-scene">Scene 1</span><span class="ct-kicker-text">EmergenC</span></div>
      <h2></h2><p></p><div class="ct-cta-row"></div>
      <div class="ct-progress"><span></span></div>
    </figure>
    <div class="ct-controls">
      <button type="button" data-ct="toggle"><span class="material-icons" data-ct-icon>pause</span><span data-ct-label>Pause</span></button>
      <button type="button" data-ct="skip"><span class="material-icons">skip_next</span>Skip</button>
      <button type="button" data-ct="exit"><span class="material-icons">close</span>Exit</button>
    </div>
    <button type="button" class="ct-launch"><span class="material-icons">movie</span>Play cinematic tour</button>`;
  document.body.appendChild(overlay);
  const cursor = $('.ct-cursor', overlay);
  const cursorTag = $('.ct-tag', overlay);
  const captionTitle = $('.ct-caption h2', overlay);
  const captionBody = $('.ct-caption p', overlay);
  const captionKicker = $('.ct-kicker-text', overlay);
  const captionScene = $('.ct-scene', overlay);
  const captionBar = $('.ct-progress span', overlay);
  const ctaRow = $('.ct-cta-row', overlay);
  const playIcon = $('[data-ct-icon]', overlay);
  const playLabel = $('[data-ct-label]', overlay);

  let cursorX = innerWidth * 0.7;
  let cursorY = innerHeight * 0.75;
  const placeCursor = () => { cursor.style.transform = `translate(${cursorX}px, ${cursorY}px)`; };
  placeCursor();

  function moveCursorTo(el, label) {
    if (!el) return Promise.resolve();
    const r = el.getBoundingClientRect();
    const tx = r.left + Math.min(r.width * 0.5, r.width - 8);
    const ty = r.top + Math.min(r.height * 0.5, r.height - 8);
    if (label) cursorTag.textContent = label;
    if (reduced()) { cursorX = tx; cursorY = ty; placeCursor(); return Promise.resolve(); }
    const fx = cursorX, fy = cursorY;
    const t0 = performance.now(), dur = 650;
    return new Promise((resolve) => {
      const tick = (t) => {
        if (!state.playing) return resolve();
        const k = Math.min((t - t0) / dur, 1);
        const e = 1 - Math.pow(1 - k, 3);
        cursorX = fx + (tx - fx) * e;
        cursorY = fy + (ty - fy) * e;
        placeCursor();
        if (k < 1) requestAnimationFrame(tick); else resolve();
      };
      requestAnimationFrame(tick);
    });
  }

  function clickEl(el) {
    if (!el) return;
    cursor.classList.add('is-clicking');
    setTimeout(() => cursor.classList.remove('is-clicking'), 280);
    el.click();
  }

  function spotlight(sel) {
    $$('.ct-spot').forEach((el) => el.classList.remove('ct-spot'));
    if (!sel) return null;
    const el = typeof sel === 'string' ? $(sel) : sel;
    if (!el) return null;
    el.classList.add('ct-spot');
    try {
      el.scrollIntoView({ block: 'center', inline: 'nearest', behavior: reduced() ? 'auto' : 'smooth' });
    } catch { /* noop */ }
    return el;
  }

  function setCaption(step, index, total) {
    captionKicker.textContent = step.kicker || 'EmergenC walkthrough';
    captionTitle.textContent = step.title || '';
    captionBody.textContent = step.body || '';
    captionScene.textContent = `Scene ${index + 1} / ${total}`;
    captionBar.style.width = `${Math.round(((index + 1) / total) * 100)}%`;
    ctaRow.innerHTML = '';
    if (step.cta) {
      const a = document.createElement(step.cta.href ? 'a' : 'button');
      a.className = 'ct-cta';
      a.innerHTML = `<span class="material-icons">${step.cta.icon || 'arrow_forward'}</span>${step.cta.label}`;
      if (step.cta.href) a.href = step.cta.href;
      else a.addEventListener('click', step.cta.onClick);
      ctaRow.appendChild(a);
    }
  }

  const wait = (ms) => new Promise((resolve) => {
    if (reduced()) return resolve();
    const id = setTimeout(resolve, ms);
    state.controller?.signal.addEventListener('abort', () => { clearTimeout(id); resolve(); }, { once: true });
  });

  async function typeInto(input, text) {
    if (!input) return;
    input.focus();
    input.value = '';
    input.dispatchEvent(new Event('input', { bubbles: true }));
    if (reduced()) {
      input.value = text;
      input.dispatchEvent(new Event('input', { bubbles: true }));
      return;
    }
    for (const ch of text) {
      if (!state.playing || state.controller?.signal.aborted) return;
      input.value += ch;
      input.dispatchEvent(new Event('input', { bubbles: true }));
      await wait(36);
    }
  }

  /* ---------- tours ---------- */
  const CITIZEN_TOUR = [
    {
      kicker: 'Opening wide', title: 'One record. Two calm surfaces.',
      body: 'A verified facility record, readable on the citizen phone and kept current from the LGU desk. This tour walks both — no clicks needed.',
      spot: '.phone-stage', hold: 2400,
    },
    {
      kicker: 'Care · search', title: 'Search stays one calm field.',
      body: 'Type a name, service, or barangay. The list below is verified stock — not ads, not noise.',
      spot: '.home-search', cursor: 'Search', hold: 900,
      run: async () => {
        document.querySelector('[data-screen="care"]') || $('[data-go="care"]')?.click();
        const input = $('.home-search input');
        await moveCursorTo(input, 'Search');
        await typeInto(input, 'District hospital');
      },
    },
    {
      kicker: 'Care · verified card', title: 'A verified card, not a listing.',
      body: 'Nearest ER, open status, distance, and three actions: call, route, open the record.',
      spot: '.best-card', cursor: 'Open record', hold: 1200,
      run: async () => {
        const btn = $('.best-card [data-go="facility"]');
        await moveCursorTo(btn, 'Open record');
        await wait(500);
        clickEl(btn);
      },
    },
    {
      kicker: 'Facility · truth first', title: 'ER status is confirmed, not guessed.',
      body: 'Open confirmation, services with honest limits, and provenance from the City Health Office.',
      spot: '.facility-body .facility-card', hold: 2200,
    },
    {
      kicker: 'Facility · actions', title: 'Call, route, save, share.',
      body: 'The dock keeps life-safety actions in thumb reach. Route previews the road to the entrance.',
      spot: '.facility-action-dock', hold: 1600,
    },
    {
      kicker: 'Map · same record', title: 'The map keeps the same record.',
      body: 'Pins mirror the directory. Amber means divert or stale — tap a pin for the same verified sheet.',
      spot: '.map-screen .full-map', cursor: 'Map', hold: 800,
      run: async () => { const tab = $('[data-go="map"].tab, [data-go="map"].screen-chip'); await moveCursorTo(tab, 'Map'); clickEl(tab); await wait(900); },
    },
    {
      kicker: 'Map · entrance sheet', title: 'Directions to the entrance.',
      body: 'The sheet carries distance, level, and hours — then hands off to the full route.',
      spot: '.map-sheet', hold: 2000,
    },
    {
      kicker: 'Saved · short list', title: 'Your short list, offline-ready.',
      body: 'Facilities, programmes, and people — segmented, with an offline pack that stays fresh.',
      spot: '[data-screen="saved"] .hero-saved', cursor: 'Saved', hold: 800,
      run: async () => { const tab = $('[data-go="saved"].tab'); await moveCursorTo(tab, 'Saved'); clickEl(tab); await wait(900); },
    },
    {
      kicker: 'SOS · a call, not a case', title: 'SOS is a call button with context.',
      body: 'One tap calls 911 in the dialer. Below it: the nearest ER and emergency contacts.',
      spot: '.sos-screen .radar', cursor: 'SOS', hold: 800,
      run: async () => { const tab = $('[data-go="sos"]'); await moveCursorTo(tab, 'SOS'); clickEl(tab); await wait(1100); },
    },
    {
      kicker: 'Handoff', title: 'Same record, LGU side next.',
      body: 'Continue the tour in the information console: verification, publishing, and settings.',
      spot: '.sos-screen .sos-actions', hold: 600,
      cta: { label: 'Continue to LGU console', icon: 'open_in_new', href: 'lgu.html?cinematic=autoplay' },
    },
  ];

  const LGU_TOUR = [
    {
      kicker: 'Opening wide', title: "The city's care record, in one place.",
      body: 'The LGU desk publishes what is true and keeps facility status fresh. This tour walks the console end to end.',
      spot: '.lgu-shell', hold: 2400,
    },
    {
      kicker: 'Sign in', title: 'One desk: the City Health Office.',
      body: 'A single officer desk in this prototype; production uses an LGU-issued account.',
      spot: '.login-card', cursor: 'Sign in', hold: 700,
      run: async () => {
        const email = $('#lgu-email');
        if (email && $('.login-screen')?.classList.contains('is-active')) {
          await moveCursorTo(email, 'Work email');
          await typeInto(email, 'cho@cabadbaran.gov.ph');
          await wait(300);
        }
        const btn = $('[data-login-submit]');
        await moveCursorTo(btn, 'Sign in');
        await wait(350);
        clickEl(btn);
      },
    },
    {
      kicker: 'Facilities · directory', title: 'The directory is the work queue.',
      body: 'Type, verification, live status, and the last operator update — stale rows surface first.',
      spot: '.lgu-shell .table', hold: 2200,
    },
    {
      kicker: 'Facility record', title: 'Edit the record, not a report.',
      body: 'Identity, location pin, contacts, hours, services, accreditation, and the operator account — one record.',
      spot: '[data-panel-view="facility-editor"] .editor-layout', cursor: 'Edit record', hold: 700,
      run: async () => {
        const edit = $('.facility-actions [data-panel="facility-editor"]');
        await moveCursorTo(edit || $('[data-panel="facility-editor"].rail-link'), 'Edit record');
        if (edit) clickEl(edit);
        await wait(1000);
      },
    },
    {
      kicker: 'Live status boundary', title: 'Only operators report live status.',
      body: 'ER open, admissions, ambulance — confirmed by the facility operator with a 45-minute freshness window.',
      spot: '[data-panel-view="facility-editor"] .editor-section:nth-of-type(9)', hold: 2200,
    },
    {
      kicker: 'Assistance', title: 'Programmes every citizen can see.',
      body: 'Medical assistance, PhilHealth enrolment, burial assistance — published to every phone-verified citizen.',
      spot: '[data-panel-view="assistance"] .panel', cursor: 'Assistance', hold: 700,
      run: async () => { const link = $('.rail-link[data-panel="assistance"]'); await moveCursorTo(link, 'Assistance'); clickEl(link); await wait(1000); },
    },
    {
      kicker: 'Settings · composition', title: 'The console composes the citizen app.',
      body: 'Screens, publication rules, verification cadence, and the 911 boundary — in Settings.',
      spot: '[data-panel-view="settings"] .panel', cursor: 'Settings', hold: 700,
      run: async () => { const link = $('.rail-link[data-panel="settings"]'); await moveCursorTo(link, 'Settings'); clickEl(link); await wait(1000); },
    },
    {
      kicker: 'Finale', title: 'Verified information, kept current.',
      body: 'Publish once and both surfaces agree. Exit anytime — the pages are fully explorable.',
      spot: '.lgu-shell .topbar', hold: 800,
      cta: { label: 'Replay citizen tour', icon: 'replay', href: 'citizen.html?cinematic=autoplay' },
    },
  ];

  /* ---------- runner ---------- */
  function setPlaying(on) {
    state.playing = on;
    document.body.classList.toggle('ct-cinema', on);
    playIcon.textContent = state.paused ? 'play_arrow' : on ? 'pause' : 'play_arrow';
    playLabel.textContent = !on ? 'Play' : state.paused ? 'Resume' : 'Pause';
  }

  async function play(steps) {
    if (state.playing) return;
    state.controller = new AbortController();
    state.steps = steps;
    state.index = 0;
    state.paused = false;
    setPlaying(true);
    for (let i = 0; i < steps.length; i++) {
      if (state.controller.signal.aborted) break;
      while (state.paused) { await wait(300); if (state.controller.signal.aborted) break; }
      if (state.controller.signal.aborted) break;
      state.index = i;
      const step = steps[i];
      setCaption(step, i, steps.length);
      if (step.run) { try { await step.run(); } catch { /* keep tour alive */ } }
      const el = spotlight(step.spot);
      if (step.cursor && el) await moveCursorTo(el, step.cursor);
      await wait(step.hold ?? 1800);
    }
    if (!state.controller.signal.aborted) {
      const last = steps.length - 1;
      captionBar.style.width = '100%';
      captionScene.textContent = `Scene ${steps.length} / ${steps.length}`;
      await wait(2600);
    }
    stop(false);
  }

  function stop(removeClass = true) {
    state.controller?.abort();
    state.playing = false;
    state.paused = false;
    $$('.ct-spot').forEach((el) => el.classList.remove('ct-spot'));
    if (removeClass) document.body.classList.remove('ct-cinema');
    else document.body.classList.remove('ct-cinema');
    playIcon.textContent = 'play_arrow';
    playLabel.textContent = 'Play';
  }

  /* controls */
  $('[data-ct="toggle"]', overlay).addEventListener('click', () => {
    if (!state.playing) return play(PAGE === 'citizen' ? CITIZEN_TOUR : LGU_TOUR);
    state.paused = !state.paused;
    playIcon.textContent = state.paused ? 'play_arrow' : 'pause';
    playLabel.textContent = state.paused ? 'Resume' : 'Pause';
  });
  $('[data-ct="skip"]', overlay).addEventListener('click', async () => {
    if (!state.playing) return;
    state.paused = false;
    const next = state.steps[state.index + 1];
    if (next?.spot) spotlight(next.spot);
  });
  $('[data-ct="exit"]', overlay).addEventListener('click', () => stop(true));
  $('.ct-launch', overlay).addEventListener('click', () => play(PAGE === 'citizen' ? CITIZEN_TOUR : LGU_TOUR));
  document.addEventListener('keydown', (e) => { if (e.key === 'Escape' && state.playing) stop(true); });
  ['pointerdown', 'wheel'].forEach((evt) => document.addEventListener(evt, (e) => {
    if (!state.playing || state.paused) return;
    if (e.target.closest('.ct-controls, .ct-caption, .ct-launch')) return;
    state.paused = true;
    playIcon.textContent = 'play_arrow';
    playLabel.textContent = 'Resume';
  }, { passive: true }));

  if (params.get('cinematic') === 'autoplay') {
    setTimeout(() => play(PAGE === 'citizen' ? CITIZEN_TOUR : LGU_TOUR), 700);
  }
})();
