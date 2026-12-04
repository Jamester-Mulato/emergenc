/* EmergenC — Reference surfaces
   A separate board for the LGU and citizen interface references. */
(() => {
  const body = document.body;
  const stage = document.querySelector('[data-stage]');
  const lguImg = document.querySelector('[data-lgu-img]');
  const citizenImg = document.querySelector('[data-citizen-img]');
  const lguName = document.querySelector('[data-lgu-name]');
  const citizenName = document.querySelector('[data-citizen-name]');
  const lguCaption = document.querySelector('[data-lgu-caption]');
  const citizenCaption = document.querySelector('[data-citizen-caption]');
  const counter = document.querySelector('[data-counter]');
  const stopsNav = document.querySelector('[data-stops]');
  const progress = document.querySelector('[data-progress]');
  const autoLabel = document.querySelector('[data-auto-label]');
  const pauseButton = document.querySelector('[data-pause]');
  const present = document.querySelector('[data-present]');
  const hint = document.querySelector('[data-hint]');

  if (!stage || !lguImg || !citizenImg) return;

  const STOPS = [
    {
      short: 'Registry · Care',
      lgu: 'assets/references/lgu-registry.png',
      citizen: 'assets/references/citizen-care.png',
      lguName: 'Facilities master registry',
      citizenName: 'Care near you',
      lguCaption: 'The city’s single source of truth — verified records, a review queue, and live status.',
      citizenCaption: 'Verified facilities and the nearest ER.',
      lguPan: 0.62,
      citizenPan: 0.5,
    },
    {
      short: 'Record · Facility',
      lgu: 'assets/references/lgu-record.png',
      citizen: 'assets/references/citizen-facility.png',
      lguName: 'Facility record',
      citizenName: 'Facility detail',
      lguCaption: 'One record with provenance, capacity, and the officer’s last confirmation.',
      citizenCaption: 'ER status, services, and the exact entrance.',
      lguPan: 0.55,
      citizenPan: 0.55,
    },
    {
      short: 'DeepSearch · Map',
      lgu: 'assets/references/lgu-deepsearch.png',
      citizen: 'assets/references/citizen-map.png',
      lguName: 'DeepSearch discovery',
      citizenName: 'Health map',
      lguCaption: 'Discovery across facilities and assistance; candidates stay drafts.',
      citizenCaption: 'Pins mirror the record; routing lands at the gate.',
      lguPan: 0.52,
      citizenPan: 0.1,
    },
    {
      short: 'Assistance · Saved',
      lgu: 'assets/references/lgu-assistance.png',
      citizen: 'assets/references/citizen-saved.png',
      lguName: 'Assistance programmes',
      citizenName: 'Saved & offline',
      lguCaption: 'Programmes with a source, a ceiling, and a desk that owns them.',
      citizenCaption: 'Benefits and requirements, saved for the signal drop.',
      lguPan: 0.6,
      citizenPan: 0.5,
    },
    {
      short: 'Rules · Assistance',
      lgu: 'assets/references/lgu-settings.png',
      citizen: 'assets/references/citizen-assistance.png',
      lguName: 'Publication rules',
      citizenName: 'Civic assistance',
      lguCaption: 'Freshness, publication, and the rules that keep the record true.',
      citizenCaption: 'Benefits with a source and a real desk.',
      lguPan: 0.45,
      citizenPan: 0.5,
    },
    {
      short: 'Queue · SOS',
      lgu: 'assets/references/lgu-directory.png',
      citizen: 'assets/references/citizen-sos.png',
      lguName: 'Review queue',
      citizenName: 'SOS dispatch',
      lguCaption: 'The queue that catches drift before a resident does.',
      citizenCaption: '911 stays the call; a shortcut, not a case.',
      lguPan: 0.6,
      citizenPan: 0.5,
    },
  ];

  const state = {
    index: 0,
    paused: false,
    hovered: false,
    gateOpen: false,
    timer: 0,
    noFullscreen: new URLSearchParams(location.search).has('nofullscreen'),
  };

  /* ---- scale the 1440×810 board into the viewport ---------------------- */
  function fit() {
    const scale = Math.min(window.innerWidth / 1440, window.innerHeight / 810);
    body.style.transform = `translate(-50%, -50%) scale(${Math.max(0.2, scale)})`;
  }

  /* ---- screen panning -------------------------------------------------- */
  function panAmount(img, factor) {
    const viewport = img.parentElement;
    if (!viewport) return 0;
    const rendered = img.getBoundingClientRect().height;
    const max = Math.max(0, rendered - viewport.clientHeight);
    return Math.round(max * factor);
  }

  function startPan(img, factor) {
    const pan = panAmount(img, factor);
    img.style.setProperty('--pan', `-${pan}px`);
    img.classList.remove('is-panning');
    void img.offsetWidth;
    img.classList.add('is-panning');
  }

  function repan() {
    const stop = STOPS[state.index];
    startPan(lguImg, stop.lguPan);
    startPan(citizenImg, stop.citizenPan);
  }

  function setImage(img, src, alt, factor, key, instant) {
    if (img.dataset.key === key && img.getAttribute('src') === src) {
      if (instant) startPan(img, factor);
      return;
    }
    img.dataset.key = key;
    img.classList.remove('is-panning');
    img.style.opacity = '0';

    const swap = () => {
      if (img.dataset.key !== key) return;
      img.src = src;
      img.alt = alt;
      const done = () => {
        if (img.dataset.key !== key) return;
        img.style.opacity = '1';
        startPan(img, factor);
      };
      if (img.decode) {
        img.decode().then(done).catch(done);
      } else if (img.complete) {
        done();
      } else {
        img.onload = done;
      }
    };

    if (instant) swap();
    else window.setTimeout(swap, 190);
  }

  /* ---- copy / navigation ----------------------------------------------- */
  function buildStops() {
    STOPS.forEach((stop, i) => {
      const button = document.createElement('button');
      button.type = 'button';
      button.className = 'ref-stop';
      button.dataset.stop = String(i);
      button.innerHTML = `<span class="ref-stop-num">${String(i + 1).padStart(2, '0')}</span><span class="ref-stop-label">${stop.short}</span>`;
      button.addEventListener('click', () => {
        state.paused = true;
        syncPause();
        goTo(i, { force: true, instant: false });
      });
      stopsNav.appendChild(button);
    });
  }

  function render(index) {
    const stop = STOPS[index];
    counter.textContent = String(index + 1).padStart(2, '0');
    lguName.textContent = stop.lguName;
    citizenName.textContent = stop.citizenName;
    lguCaption.textContent = stop.lguCaption;
    citizenCaption.textContent = stop.citizenCaption;
    stopsNav.querySelectorAll('.ref-stop').forEach((button, i) => {
      button.classList.toggle('is-active', i === index);
    });
    setImage(lguImg, stop.lgu, `LGU reference — ${stop.lguName}`, stop.lguPan, `lgu-${index}`, false);
    setImage(citizenImg, stop.citizen, `Citizen reference — ${stop.citizenName}`, stop.citizenPan, `citizen-${index}`, false);
    document.title = `${stop.lguName} · ${stop.citizenName} — EmergenC references`;
  }

  function tourProgress() {
    body.classList.remove('is-touring');
    void progress.offsetWidth;
    if (!state.paused && !state.hovered) body.classList.add('is-touring');
  }

  function startTimer() {
    clearInterval(state.timer);
    state.timer = window.setInterval(() => {
      if (state.paused || state.hovered) return;
      goTo((state.index + 1) % STOPS.length, { auto: true });
    }, 9000);
  }

  function syncPause() {
    const paused = state.paused || state.hovered || state.gateOpen;
    body.classList.toggle('is-paused', paused);
    pauseButton.setAttribute('aria-label', pauseButton ? (state.paused ? 'Resume the tour' : 'Pause the tour') : '');
    if (autoLabel) autoLabel.textContent = paused ? 'Paused' : 'Auto tour · 9s';
    if (paused) {
      clearInterval(state.timer);
      state.timer = 0;
      body.classList.remove('is-touring');
    } else {
      tourProgress();
      startTimer();
    }
  }

  function goTo(index, options = {}) {
    const next = (index + STOPS.length) % STOPS.length;
    if (next === state.index && !options.force) return;
    state.index = next;
    render(next);
    if (!options.auto) hideHint();
    if (!state.paused && !state.hovered) {
      tourProgress();
      startTimer();
    }
  }

  /* ---- fullscreen ------------------------------------------------------ */
  function hidePresent() {
    present.hidden = true;
    state.gateOpen = false;
    syncPause();
  }
  function showPresent() {
    if (state.noFullscreen || document.fullscreenElement) return;
    present.hidden = false;
    state.gateOpen = true;
    syncPause();
  }

  async function enterFullscreen() {
    try {
      if (!document.fullscreenElement) await document.documentElement.requestFullscreen();
      hidePresent();
      return true;
    } catch (error) {
      showPresent();
      return false;
    }
  }

  function toggleFullscreen() {
    if (document.fullscreenElement) {
      document.exitFullscreen?.().catch(() => {});
    } else {
      enterFullscreen();
    }
  }

  /* ---- hint ------------------------------------------------------------ */
  let hintTimer = 0;
  function hideHint() {
    hint?.classList.add('is-hidden');
    clearTimeout(hintTimer);
  }

  /* ---- mode ------------------------------------------------------------ */
  function setMode(mode) {
    body.dataset.mode = mode;
    document.querySelectorAll('[data-mode-btn]').forEach((button) => {
      button.classList.toggle('is-active', button.dataset.modeBtn === mode);
    });
    window.setTimeout(repan, 80);
  }

  /* ---- events ---------------------------------------------------------- */
  pauseButton?.addEventListener('click', () => {
    state.paused = !state.paused;
    syncPause();
    hideHint();
  });

  document.querySelector('[data-fullscreen]')?.addEventListener('click', toggleFullscreen);
  document.querySelector('[data-present-go]')?.addEventListener('click', (event) => {
    event.stopPropagation();
    enterFullscreen();
    hidePresent();
  });
  document.querySelector('[data-present-skip]')?.addEventListener('click', (event) => {
    event.stopPropagation();
    hidePresent();
  });

  document.querySelectorAll('[data-mode-btn]').forEach((button) => {
    button.addEventListener('click', () => setMode(button.dataset.modeBtn));
  });

  stage.addEventListener('mouseenter', () => {
    state.hovered = true;
    syncPause();
  });
  stage.addEventListener('mouseleave', () => {
    state.hovered = false;
    syncPause();
  });

  document.addEventListener('keydown', (event) => {
    const key = event.key;
    if (key === 'ArrowRight') {
      event.preventDefault();
      goTo(state.index + 1, { force: true });
    } else if (key === 'ArrowLeft') {
      event.preventDefault();
      goTo(state.index - 1, { force: true });
    } else if (key === ' ') {
      event.preventDefault();
      state.paused = !state.paused;
      syncPause();
    } else if (key === 'f' || key === 'F') {
      toggleFullscreen();
    } else if (key === 'Home') {
      goTo(0, { force: true });
    } else if (key === 'End') {
      goTo(STOPS.length - 1, { force: true });
    }
    hideHint();
  });

  document.addEventListener('fullscreenchange', () => {
    if (document.fullscreenElement) hidePresent();
  });

  document.addEventListener('visibilitychange', () => {
    if (document.hidden) {
      clearInterval(state.timer);
      state.timer = 0;
    } else if (!state.paused && !state.hovered) {
      startTimer();
    }
  });

  window.addEventListener('resize', fit);

  /* ---- boot ------------------------------------------------------------ */
  buildStops();
  state.index = 0;
  counter.textContent = '01';
  stopsNav.querySelector('.ref-stop')?.classList.add('is-active');
  fit();

  /* Preload; the first pair is visible immediately. */
  STOPS.flatMap((stop) => [stop.lgu, stop.citizen]).forEach((src) => {
    const image = new Image();
    image.src = src;
  });

  const initial = STOPS[0];
  lguName.textContent = initial.lguName;
  citizenName.textContent = initial.citizenName;
  lguCaption.textContent = initial.lguCaption;
  citizenCaption.textContent = initial.citizenCaption;
  lguImg.dataset.key = 'lgu-0';
  citizenImg.dataset.key = 'citizen-0';

  if (document.readyState === 'complete') {
    repan();
  } else {
    window.addEventListener('load', repan, { once: true });
  }
  setTimeout(repan, 350);

  syncPause();

  hintTimer = window.setTimeout(hideHint, 8000);
  if (!state.noFullscreen) {
    window.setTimeout(enterFullscreen, 900);
  }

  window.refs = {
    go: (index) => goTo(index, { force: true }),
    next: () => goTo(state.index + 1, { force: true }),
    prev: () => goTo(state.index - 1, { force: true }),
    mode: setMode,
    get index() { return state.index; },
    get count() { return STOPS.length; },
  };
})();
