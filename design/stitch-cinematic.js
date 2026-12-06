/* EmergenC — The reference film
   Clean LGU reference screens. The exact Stitch citizen source in the phone,
   walked feature by feature with a cursor. */
(() => {
  const body = document.body;
  const shell = document.querySelector('[data-shell]');
  const gate = document.querySelector('[data-gate]');
  const copy = document.querySelector('[data-copy]');
  const kicker = document.querySelector('[data-kicker]');
  const title = document.querySelector('[data-title]');
  const copyBody = document.querySelector('[data-body]');
  const copyCount = document.querySelector('[data-count]');
  const featureRow = document.querySelector('[data-feature-row]');
  const featureName = document.querySelector('[data-feature]');
  const featureCount = document.querySelector('[data-feature-count]');
  const counter = document.querySelector('[data-counter]');
  const phaseLabel = document.querySelector('[data-phase-label] span');
  const progress = document.querySelector('[data-progress]');
  const end = document.querySelector('[data-end]');
  const lguImg = document.querySelector('[data-lgu]');
  const citizenFrame = document.querySelector('[data-citizen-frame]');
  const spotCitizen = document.querySelector('[data-spot-citizen]');
  const cursorCitizen = document.querySelector('[data-cursor-citizen]');
  const pauseButton = document.querySelector('[data-pause]');
  const replayButton = document.querySelector('[data-replay]');
  const startButton = document.querySelector('[data-start]');

  if (!shell || !copy || !citizenFrame) return;

  const FEATURE_DUR = 2600;

  const TABS = [
    /* LGU — clean, fitted reference, one caption per tab. */
    { phase: 'lgu', kicker: 'LGU · Facilities', title: 'Facilities master registry', body: 'One verified record, kept current by the City Health Office.', image: 'lgu-registry', dur: 4600 },
    { phase: 'lgu', kicker: 'LGU · Facility record', title: 'The facility record', body: 'Identity, capacity, and the entrance — verified.', image: 'lgu-record', dur: 4600 },
    { phase: 'lgu', kicker: 'LGU · DeepSearch', title: 'DeepSearch', body: 'Facilities and assistance in one query; candidates stay drafts.', image: 'lgu-deepsearch', dur: 4600 },
    { phase: 'lgu', kicker: 'LGU · Assistance', title: 'Assistance programmes', body: 'The city’s benefits, with a source and a desk.', image: 'lgu-assistance', dur: 4600 },
    { phase: 'lgu', kicker: 'LGU · Settings', title: 'Publication rules', body: 'Freshness, review, and the rules that keep the record true.', image: 'lgu-settings', dur: 4600 },
    { phase: 'lgu', kicker: 'LGU · Review queue', title: 'Review queue', body: 'The drift that gets caught before a resident does.', image: 'lgu-directory', dur: 4600 },

    /* Citizen — the exact Stitch source in the phone. */
    {
      phase: 'citizen', kicker: 'Citizen · Care', title: 'Care near you',
      source: 'stitch_emergenc_citizen_portal/care_emergency_health_triage/code.html',
      features: [
        { name: 'Search care', body: 'Facility, service, or need — the resident’s first question.', label: 'Search', rect: [.04, .14, .92, .08] },
        { name: 'Find the right service', body: 'Emergency, maternity, dialysis, or a barangay health station.', label: 'Filters', rect: [.04, .24, .92, .07] },
        { name: 'Nearest ER, then the door', body: 'One verified facility, its status, and the route to the entrance.', label: 'Open ER', rect: [.04, .33, .92, .26] },
      ],
    },
    {
      phase: 'citizen', kicker: 'Citizen · Facility', title: 'Facility detail',
      source: 'stitch_emergenc_citizen_portal/facility_details_pasig_city_general_hospital/code.html',
      features: [
        { name: 'City-verified', body: 'The record says who confirmed it and when — before the trip.', label: 'Verified', rect: [.04, .08, .92, .09] },
        { name: 'Know before you go', body: 'Trauma, ICU, and ER capacity in plain language.', label: 'Capacity', rect: [.04, .36, .92, .18] },
        { name: 'The exact entrance', body: 'The gate, the bay, and the road that reaches it.', label: 'Entrance', rect: [.04, .57, .92, .2] },
      ],
    },
    {
      phase: 'citizen', kicker: 'Citizen · Map', title: 'Health map',
      source: 'stitch_emergenc_citizen_portal/map_spatial_care_finder/code.html',
      features: [
        { name: '14 nearby', body: 'Every pin is a verified record, not a scraped place.', label: 'Nearby', rect: [.04, .07, .6, .07] },
        { name: 'Filter by need', body: '24/7 ER, maternity, or all — the map answers the need.', label: 'Filters', rect: [.04, .15, .92, .07] },
        { name: 'Route to the gate', body: 'The card keeps the record and the route in the same hand.', label: 'Route', rect: [.04, .6, .92, .25] },
      ],
    },
    {
      phase: 'citizen', kicker: 'Citizen · Saved', title: 'Saved & offline',
      source: 'stitch_emergenc_citizen_portal/saved_records_emergency_cache/code.html',
      features: [
        { name: 'Ready offline', body: 'A saved pack keeps the record when the signal drops.', label: 'Offline pack', rect: [.04, .1, .92, .18] },
        { name: 'The places you keep', body: 'Saved facilities, assistance, and the people to call.', label: 'Saved', rect: [.04, .38, .92, .14] },
        { name: 'Help you can keep', body: 'Saved assistance stays on the device for the signal drop.', label: 'Saved aid', rect: [.04, .55, .92, .14] },
      ],
    },
    {
      phase: 'citizen', kicker: 'Citizen · You', title: 'You, in one place',
      source: 'stitch_emergenc_citizen_portal/you_saved_care_offline_pack/code.html',
      features: [
        { name: 'Your profile', body: 'The number the city can reach, and the record behind it.', label: 'Profile', rect: [.04, .08, .92, .17] },
        { name: 'People to call', body: 'Emergency contacts and the hotlines that matter.', label: 'Contacts', rect: [.04, .34, .92, .18] },
        { name: 'Preferences that stick', body: 'Theme, text size, and the way the app meets you.', label: 'Preferences', rect: [.04, .58, .92, .16] },
      ],
    },
    {
      phase: 'citizen', kicker: 'Citizen · SOS', title: 'SOS dispatch',
      source: 'stitch_emergenc_citizen_portal/sos_emergency_guided_first_aid/code.html',
      features: [
        { name: '911 stays the call', body: 'One tap to the emergency line — no case, no tracking.', label: 'Call 911', rect: [.06, .1, .88, .2] },
        { name: 'The nearest ER', body: 'The verified facility and the entrance, right under the call.', label: 'Nearest ER', rect: [.04, .39, .92, .17] },
        { name: 'CPR, guided', body: 'A paced protocol for the minutes before help arrives.', label: 'CPR pacer', rect: [.04, .57, .92, .15] },
      ],
    },
  ];

  const state = {
    tab: 0,
    feature: 0,
    mode: 'intro',
    running: false,
    paused: false,
    timer: 0,
    introTimer: 0,
    deadline: 0,
    remaining: 0,
    started: false,
    noFullscreen: new URLSearchParams(location.search).has('nofullscreen'),
    autoplay: new URLSearchParams(location.search).has('autoplay'),
  };

  const images = {
    'lgu-registry': 'assets/references/lgu-registry.png',
    'lgu-directory': 'assets/references/lgu-directory.png',
    'lgu-record': 'assets/references/lgu-record.png',
    'lgu-deepsearch': 'assets/references/lgu-deepsearch.png',
    'lgu-assistance': 'assets/references/lgu-assistance.png',
    'lgu-settings': 'assets/references/lgu-settings.png',
  };

  const pad = (n) => String(n).padStart(2, '0');

  function fit() {
    const scale = Math.min(window.innerWidth / 1440, window.innerHeight / 900);
    body.style.transform = `translate(-50%, -50%) scale(${Math.max(0.2, scale)})`;
  }

  function setPhase(phase) {
    shell.dataset.phase = phase;
    if (phase === 'lgu') phaseLabel.textContent = 'LGU console';
    else if (phase === 'morph') phaseLabel.textContent = 'Handoff';
    else if (phase === 'citizen') phaseLabel.textContent = 'Citizen app';
    else if (phase === 'final') phaseLabel.textContent = 'One verified record';
    else phaseLabel.textContent = 'Reference film';
  }

  function clearTimers() {
    clearTimeout(state.timer);
    clearTimeout(state.introTimer);
    state.timer = 0;
    state.introTimer = 0;
    state.deadline = 0;
    state.remaining = 0;
  }

  function setLguImage(key, immediate) {
    const src = images[key];
    if (!src) return;
    if (lguImg.dataset.key === key && lguImg.getAttribute('src') === src) return;
    lguImg.dataset.key = key;
    lguImg.style.opacity = '0';
    const swap = () => {
      lguImg.src = src;
      lguImg.alt = key.replace(/-/g, ' ');
      const show = () => { lguImg.style.opacity = '1'; };
      if (lguImg.decode) lguImg.decode().then(show).catch(show);
      else if (lguImg.complete) show();
      else lguImg.onload = show;
    };
    if (immediate) swap();
    else window.setTimeout(swap, 160);
  }

  function citizenGo(source) {
    if (!citizenFrame || !source) return;
    if (citizenFrame.getAttribute('src') !== source) citizenFrame.src = source;
  }

  function setProgress(tabIndex, featureIndex = 0) {
    const tab = TABS[tabIndex];
    let fraction;
    if (!tab) fraction = 1;
    else if (tab.phase === 'lgu') fraction = (tabIndex + 1) / TABS.length;
    else {
      const within = (featureIndex + 1) / tab.features.length;
      fraction = (tabIndex + within) / TABS.length;
    }
    progress.style.width = `${Math.min(100, fraction * 100)}%`;
    counter.textContent = `${pad(tabIndex + 1)} / ${TABS.length}`;
    copyCount.textContent = `${pad(tabIndex + 1)} / ${TABS.length}`;
  }

  function hideSpot() {
    spotCitizen?.classList.remove('is-on');
    cursorCitizen?.classList.remove('is-visible');
  }

  function setSpot(feature) {
    if (!spotCitizen || !cursorCitizen) return;
    const [x, y, w, h] = feature.rect;
    spotCitizen.style.left = `${x * 100}%`;
    spotCitizen.style.top = `${y * 100}%`;
    spotCitizen.style.width = `${w * 100}%`;
    spotCitizen.style.height = `${h * 100}%`;
    spotCitizen.classList.add('is-on');

    const cx = x + w / 2;
    const cy = y + h / 2;
    cursorCitizen.style.left = `${cx * 100}%`;
    cursorCitizen.style.top = `${cy * 100}%`;
    cursorCitizen.classList.toggle('is-flipped', cx > .62);
    const label = cursorCitizen.querySelector('span');
    if (label) label.textContent = feature.label || feature.name;
    window.setTimeout(() => cursorCitizen.classList.add('is-visible'), 340);
  }

  function renderTab(tabIndex) {
    const tab = TABS[tabIndex];
    if (!tab) return;
    setPhase(tab.phase);
    end.hidden = true;
    kicker.textContent = tab.kicker;
    title.textContent = tab.title;
    copyCount.textContent = `${pad(tabIndex + 1)} / ${TABS.length}`;
    if (tab.phase === 'lgu') {
      setLguImage(tab.image, false);
      hideSpot();
      featureRow.hidden = true;
    } else {
      citizenGo(tab.source);
      hideSpot();
    }
  }

  function playTab(tabIndex) {
    if (tabIndex >= TABS.length) { finish(); return; }
    clearTimers();
    state.mode = 'tab';
    state.tab = tabIndex;
    state.feature = 0;

    copy.classList.add('is-out');
    hideSpot();
    featureRow.hidden = true;

    window.setTimeout(() => {
      if (!state.running) return;
      renderTab(tabIndex);
      copy.classList.remove('is-out');
      window.setTimeout(() => {
        if (!state.running) return;
        if (TABS[tabIndex].phase === 'lgu') playLguTab(tabIndex);
        else playFeature(tabIndex, 0);
      }, 90);
    }, 260);
  }

  function playLguTab(tabIndex) {
    const tab = TABS[tabIndex];
    if (!tab || tab.phase !== 'lgu') return;
    clearTimers();
    state.mode = 'lgu';
    state.tab = tabIndex;
    state.feature = 0;
    featureRow.hidden = true;
    copyBody.textContent = tab.body;
    setProgress(tabIndex, 0);
    copy.style.setProperty('--dur', `${tab.dur}ms`);
    copy.classList.remove('is-running');
    void copy.offsetWidth;
    copy.classList.add('is-running');
    schedule(tab.dur);
  }

  function playFeature(tabIndex, featureIndex) {
    const tab = TABS[tabIndex];
    if (!tab || tab.phase !== 'citizen' || !state.running) return;
    const feature = tab.features[featureIndex];
    if (!feature) return;

    clearTimers();
    state.mode = 'citizen';
    state.tab = tabIndex;
    state.feature = featureIndex;

    featureRow.hidden = false;
    copy.classList.add('is-feature-out');

    window.setTimeout(() => {
      featureName.textContent = feature.name;
      featureCount.textContent = `${pad(featureIndex + 1)} / ${pad(tab.features.length)}`;
      copyBody.textContent = feature.body;
      copy.classList.remove('is-feature-out');
    }, 120);

    setSpot(feature);
    setProgress(tabIndex, featureIndex);

    copy.style.setProperty('--dur', `${FEATURE_DUR}ms`);
    copy.classList.remove('is-running');
    void copy.offsetWidth;
    copy.classList.add('is-running');

    schedule(FEATURE_DUR);
  }

  function schedule(duration) {
    clearTimeout(state.timer);
    state.deadline = Date.now() + duration;
    state.remaining = duration;
    state.timer = window.setTimeout(advance, duration);
  }

  function advance(force = false) {
    if (!state.running || (state.paused && !force)) return;
    if (state.mode === 'handoff') { endHandoff(); return; }
    const tab = TABS[state.tab];
    if (!tab) return;

    if (tab.phase === 'lgu') {
      if (state.tab === 5) playHandoff();
      else playTab(state.tab + 1);
      return;
    }

    if (state.feature + 1 < tab.features.length) {
      playFeature(state.tab, state.feature + 1);
    } else if (state.tab === TABS.length - 1) {
      finish();
    } else {
      playTab(state.tab + 1);
    }
  }

  function playHandoff() {
    clearTimers();
    state.mode = 'handoff';
    setPhase('morph');
    hideSpot();
    featureRow.hidden = true;
    copy.classList.add('is-out');
    copy.classList.remove('is-running');
    citizenGo(TABS[6].source);

    window.setTimeout(() => {
      kicker.textContent = 'Handoff';
      title.textContent = 'The same record, in hand';
      copyBody.textContent = 'The desktop record becomes the citizen app.';
      copyCount.textContent = `${pad(6)} / ${TABS.length}`;
      copy.classList.remove('is-out');
    }, 220);

    progress.style.width = '50%';
    counter.textContent = `06 / ${TABS.length}`;
    state.deadline = Date.now() + 2800;
    state.remaining = 2800;
    state.timer = window.setTimeout(() => {
      if (state.running && !state.paused) endHandoff();
    }, 2800);
  }

  function endHandoff() {
    setPhase('citizen');
    playTab(6);
  }

  function finish() {
    clearTimers();
    state.running = false;
    state.mode = 'final';
    state.tab = TABS.length - 1;
    state.feature = TABS[state.tab].features.length - 1;
    setPhase('final');
    hideSpot();
    featureRow.hidden = true;
    end.hidden = false;
    progress.style.width = '100%';
    counter.textContent = `${TABS.length} / ${TABS.length}`;
    pauseButton.hidden = true;
    replayButton.hidden = false;
    copy.classList.remove('is-running');
  }

  function startFilm() {
    if (state.running) return;
    clearTimers();
    state.running = true;
    state.started = true;
    state.mode = 'tab';
    state.tab = 0;
    state.feature = 0;
    shell.classList.add('is-film');
    shell.classList.remove('is-ready');
    setPhase('lgu');
    end.hidden = true;
    copy.classList.remove('is-out');
    counter.hidden = false;
    pauseButton.hidden = false;
    replayButton.hidden = false;
    featureRow.hidden = true;
    setProgress(0, 0);
    setLguImage(TABS[0].image, true);
    citizenGo(TABS[6].source);
    state.timer = window.setTimeout(() => playTab(0), 600);
  }

  function startFormation() {
    if (state.started) return;
    clearTimeout(state.introTimer);
    shell.classList.remove('is-forming');
    shell.classList.add('is-formed');
    state.introTimer = window.setTimeout(() => {
      shell.classList.add('is-ready');
      state.introTimer = window.setTimeout(startFilm, 3200);
    }, 700);
  }

  function closeGate() {
    gate.classList.add('is-closing');
    window.setTimeout(() => { gate.hidden = true; }, 560);
    startFormation();
  }

  function replay() {
    clearTimers();
    state.running = false;
    state.paused = false;
    state.started = false;
    state.mode = 'intro';
    state.tab = 0;
    state.feature = 0;
    body.classList.remove('is-paused');
    shell.dataset.phase = 'intro';
    shell.classList.remove('is-film', 'is-ready', 'is-formed');
    shell.classList.add('is-forming');
    end.hidden = true;
    copy.classList.remove('is-out', 'is-feature-out', 'is-running');
    featureRow.hidden = true;
    hideSpot();
    progress.style.width = '0%';
    counter.hidden = true;
    pauseButton.hidden = true;
    replayButton.hidden = true;
    phaseLabel.textContent = 'Reference film';
    citizenGo(TABS[6].source);
    window.setTimeout(() => {
      shell.classList.remove('is-forming');
      shell.classList.add('is-formed');
      state.introTimer = window.setTimeout(() => {
        shell.classList.add('is-ready');
        state.introTimer = window.setTimeout(startFilm, 3200);
      }, 700);
    }, 120);
  }

  function togglePause() {
    if (!state.running) return;
    state.paused = !state.paused;
    body.classList.toggle('is-paused', state.paused);
    pauseButton.setAttribute('aria-label', state.paused ? 'Resume the film' : 'Pause the film');
    if (state.paused) {
      if (state.timer) {
        state.remaining = Math.max(400, state.deadline - Date.now());
        clearTimeout(state.timer);
        state.timer = 0;
      }
    } else if (state.remaining) {
      state.deadline = Date.now() + state.remaining;
      state.timer = window.setTimeout(advance, state.remaining);
    }
  }

  function nextStep() {
    if (!state.started) return;
    if (!state.running) { replay(); return; }
    clearTimers();
    advance(true);
  }

  async function enterFullscreen() {
    try {
      if (!document.fullscreenElement) await document.documentElement.requestFullscreen();
      return true;
    } catch (error) {
      return false;
    }
  }

  function toggleFullscreen() {
    if (document.fullscreenElement) document.exitFullscreen?.().catch(() => {});
    else enterFullscreen();
  }

  function boot() {
    fit();
    window.addEventListener('resize', fit);

    document.querySelector('[data-gate-go]')?.addEventListener('click', () => {
      enterFullscreen();
      closeGate();
    });
    document.querySelector('[data-gate-skip]')?.addEventListener('click', closeGate);
    startButton?.addEventListener('click', () => {
      clearTimeout(state.introTimer);
      startFilm();
    });
    pauseButton?.addEventListener('click', togglePause);
    replayButton?.addEventListener('click', replay);
    document.querySelector('[data-replay-cta]')?.addEventListener('click', replay);
    document.querySelector('[data-fullscreen]')?.addEventListener('click', toggleFullscreen);

    document.addEventListener('keydown', (event) => {
      const key = event.key;
      if (key === ' ' || key === 'k') { event.preventDefault(); togglePause(); }
      else if (key === 'ArrowRight') { event.preventDefault(); nextStep(); }
      else if (key === 'r' || key === 'R') replay();
      else if (key === 'f' || key === 'F') toggleFullscreen();
      else if (key === 'Escape' && !gate.hidden) closeGate();
    });

    Object.values(images).forEach((src) => {
      const image = new Image();
      image.src = src;
    });

    if (state.noFullscreen || state.autoplay) {
      gate.hidden = true;
      startFormation();
    } else {
      window.setTimeout(() => { if (!gate.hidden) enterFullscreen(); }, 700);
    }

    setPhase('intro');
    counter.hidden = true;
    pauseButton.hidden = true;
    replayButton.hidden = true;
    featureRow.hidden = true;
  }

  window.stitch = {
    start: startFilm,
    next: nextStep,
    replay,
    pause: togglePause,
    go: (tabIndex, featureIndex = 0) => {
      if (!state.running) {
        state.running = true;
        state.started = true;
        shell.classList.add('is-film');
        pauseButton.hidden = false;
        replayButton.hidden = false;
        counter.hidden = false;
      }
      clearTimers();
      playTab(Math.max(0, Math.min(TABS.length - 1, tabIndex)));
      if (featureIndex > 0 && TABS[tabIndex]?.phase === 'citizen') {
        window.setTimeout(() => {
          if (state.running) playFeature(tabIndex, featureIndex);
        }, 900);
      }
    },
    get tab() { return state.tab; },
    get feature() { return state.feature; },
    get tabs() { return TABS.length; },
    get running() { return state.running; },
  };

  boot();
})();
