/* EmergenC — Ignite Venture Milestone deck controller */
(() => {
  const deck = document.querySelector('[data-deck]');
  const stage = document.querySelector('[data-stage]');
  const slides = [...document.querySelectorAll('.slide')];
  const counter = document.querySelector('[data-counter]');
  const sectionLabel = document.querySelector('[data-section-label]');
  const progress = document.querySelector('[data-progress]');
  const notesDrawer = document.querySelector('[data-notes-drawer]');
  const notesBody = document.querySelector('[data-notes-body]');
  const overview = document.querySelector('[data-overview-panel]');
  const overviewGrid = document.querySelector('[data-overview-grid]');
  const hint = document.querySelector('[data-hint]');

  if (!stage || !slides.length) return;

  const state = { index: 0, notes: false, overview: false };
  const pad = (n) => String(n).padStart(2, '0');
  const reduced = () => window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  /* ---- scale the 1440×810 stage into the viewport ---------------------- */
  function fit() {
    const paddingX = window.innerWidth < 700 ? 15 : 34;
    const paddingY = window.innerHeight < 760 ? 22 : 62;
    const scale = Math.min(
      (window.innerWidth - paddingX) / 1440,
      (window.innerHeight - paddingY) / 810
    );
    stage.style.transform = `scale(${Math.max(scale, 0.2)})`;
  }

  /* ---- navigation ------------------------------------------------------ */
  function render() {
    const slide = slides[state.index];
    slides.forEach((item, i) => item.classList.toggle('is-active', i === state.index));

    counter.textContent = pad(state.index + 1);
    sectionLabel.textContent = slide.dataset.section || '';
    progress.style.width = `${((state.index + 1) / slides.length) * 100}%`;
    document.title = `${pad(state.index + 1)} · ${slide.dataset.title || 'EmergenC'} — Ignite Venture Milestone`;

    const notes = slide.querySelector('.notes');
    notesBody.textContent = notes ? notes.textContent.trim() : 'No notes for this slide.';

    const url = new URL(window.location.href);
    url.hash = String(state.index + 1);
    history.replaceState(null, '', url);

    overviewGrid.querySelectorAll('.ov-item').forEach((item, i) => {
      item.classList.toggle('is-current', i === state.index);
    });
  }

  function go(index, opts = {}) {
    const next = Math.max(0, Math.min(slides.length - 1, index));
    if (next === state.index && !opts.force) return;
    state.index = next;
    render();
    hideHint();
  }
  const next = () => go(state.index + 1);
  const prev = () => go(state.index - 1);

  /* ---- speaker notes --------------------------------------------------- */
  function setNotes(open) {
    state.notes = open;
    notesDrawer.hidden = !open;
    document.querySelector('[data-notes]')?.classList.toggle('is-on', open);
  }
  const toggleNotes = () => setNotes(!state.notes);

  /* ---- index / overview ------------------------------------------------ */
  function buildOverview() {
    if (!overviewGrid) return;
    overviewGrid.innerHTML = '';
    slides.forEach((slide, i) => {
      const button = document.createElement('button');
      button.type = 'button';
      button.className = 'ov-item';
      button.innerHTML = `<span class="ov-num">${pad(i + 1)}</span><span class="ov-body"><span>${slide.dataset.section || ''}</span><b>${slide.dataset.title || ''}</b></span>`;
      button.addEventListener('click', () => {
        setOverview(false);
        go(i);
      });
      overviewGrid.appendChild(button);
    });
  }
  function setOverview(open) {
    state.overview = open;
    overview.hidden = !open;
    if (open) {
      setNotes(false);
      overviewGrid.querySelectorAll('.ov-item').forEach((item, i) => {
        item.classList.toggle('is-current', i === state.index);
      });
    }
  }
  const toggleOverview = () => setOverview(!state.overview);

  /* ---- fullscreen ------------------------------------------------------ */
  function toggleFullscreen() {
    if (!document.fullscreenElement) {
      document.documentElement.requestFullscreen?.().catch(() => {});
    } else {
      document.exitFullscreen?.().catch(() => {});
    }
  }

  /* ---- hint ------------------------------------------------------------ */
  let hintTimer = 0;
  function hideHint() {
    hint.classList.add('is-hidden');
    clearTimeout(hintTimer);
  }
  function scheduleHint() {
    hintTimer = window.setTimeout(hideHint, 7000);
  }

  /* ---- events ---------------------------------------------------------- */
  document.querySelector('[data-next]')?.addEventListener('click', next);
  document.querySelector('[data-prev]')?.addEventListener('click', prev);
  document.querySelector('[data-notes]')?.addEventListener('click', toggleNotes);
  document.querySelector('[data-notes-close]')?.addEventListener('click', () => setNotes(false));
  document.querySelector('[data-overview]')?.addEventListener('click', toggleOverview);
  document.querySelector('[data-overview-close]')?.addEventListener('click', () => setOverview(false));
  document.querySelector('[data-fullscreen]')?.addEventListener('click', toggleFullscreen);

  overview?.addEventListener('click', (event) => {
    if (event.target === overview) setOverview(false);
  });

  document.addEventListener('keydown', (event) => {
    const key = event.key;
    if (key === 'Escape') {
      if (!overview.hidden) { setOverview(false); return; }
      if (!notesDrawer.hidden) { setNotes(false); return; }
      if (document.fullscreenElement) document.exitFullscreen?.().catch(() => {});
      return;
    }
    if (key === 'n' || key === 'N') { toggleNotes(); return; }
    if (key === 'o' || key === 'O') { toggleOverview(); return; }
    if (key === 'f' || key === 'F') { toggleFullscreen(); return; }
    if (!overview.hidden) return;
    if (['ArrowRight', 'ArrowDown', 'PageDown', ' '].includes(key)) {
      event.preventDefault();
      next();
    } else if (['ArrowLeft', 'ArrowUp', 'PageUp'].includes(key)) {
      event.preventDefault();
      prev();
    } else if (key === 'Home') {
      event.preventDefault();
      go(0);
    } else if (key === 'End') {
      event.preventDefault();
      go(slides.length - 1);
    }
  });

  /* swipe */
  let touchX = null;
  document.addEventListener('touchstart', (event) => { touchX = event.touches[0]?.clientX ?? null; }, { passive: true });
  document.addEventListener('touchend', (event) => {
    if (touchX === null) return;
    const delta = (event.changedTouches[0]?.clientX ?? touchX) - touchX;
    if (Math.abs(delta) > 48) (delta < 0 ? next : prev)();
    touchX = null;
  }, { passive: true });

  window.addEventListener('resize', fit);
  window.addEventListener('hashchange', () => {
    const index = Number(window.location.hash.slice(1)) - 1;
    if (Number.isFinite(index)) go(index);
  });

  /* ---- boot ------------------------------------------------------------ */
  buildOverview();
  fit();
  const fromHash = Number(window.location.hash.slice(1)) - 1;
  state.index = Number.isFinite(fromHash) && fromHash >= 0 ? Math.min(fromHash, slides.length - 1) : 0;
  render();
  scheduleHint();

  /* small hook for previews and printing */
  window.deck = {
    go,
    next,
    prev,
    get index() { return state.index; },
    get count() { return slides.length; },
    fit,
    notes: setNotes,
    overview: setOverview,
  };
})();
