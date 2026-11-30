/* The studio shell: state, navigation, gallery, story controls, and the small
   adapter between the screen renderers and the virtual cursor. */
(() => {
  const $ = (sel, root = document) => root.querySelector(sel);
  const $$ = (sel, root = document) => [...root.querySelectorAll(sel)];

  const SCREEN_META = {
    citizen: {
      care: { label: 'Care', icon: 'favorite', blurb: 'Search, verified cards, nearest ER.' },
      map: { label: 'Map', icon: 'map', blurb: 'Pins, route, entrance card.' },
      assistance: { label: 'Assistance', icon: 'volunteer_activism', blurb: 'Programmes with sources.' },
      you: { label: 'You', icon: 'person', blurb: 'Saved, alerts, offline privacy.' },
      facility: { label: 'Facility detail', icon: 'local_hospital', blurb: 'Verified record and entrance.' },
      route: { label: 'Directions', icon: 'directions', blurb: 'Road route to the entrance.' },
      programme: { label: 'Programme detail', icon: 'receipt_long', blurb: 'Benefit, eligibility, source.' },
      sos: { label: 'SOS', icon: 'emergency', blurb: 'Call 911 plus offline guidance.' },
      guidance: { label: 'CPR guidance', icon: 'ecg_heart', blurb: 'A–F sections and sources.' },
      saved: { label: 'Saved', icon: 'bookmark', blurb: 'Facilities and programmes.' },
      alerts: { label: 'Alerts', icon: 'notifications', blurb: 'Verified updates only.' },
    },
    lgu: {
      login: { label: 'LGU login', icon: 'login', blurb: 'Hosted Supabase session.' },
      facilities: { label: 'Facilities', icon: 'local_hospital', blurb: 'Directory and review queue.' },
      facility: { label: 'Facility record', icon: 'description', blurb: 'Verify, publish, keep history.' },
      deepsearch: { label: 'DeepSearch', icon: 'travel_explore', blurb: 'Candidates, never automatic.' },
      assistance: { label: 'Assistance', icon: 'volunteer_activism', blurb: 'Programmes and deadlines.' },
      programme: { label: 'Programme record', icon: 'receipt_long', blurb: 'Eligibility and source.' },
      assistanceSearch: { label: 'Assistance search', icon: 'travel_explore', blurb: 'Official programme discovery.' },
      settings: { label: 'Settings', icon: 'tune', blurb: 'Rules, freshness, workspace.' },
      duplicates: { label: 'Duplicates', icon: 'merge', blurb: 'Non-destructive merge review.' },
    },
  };

  const QUICK_RAIL = [
    ['citizen', 'care'], ['citizen', 'map'], ['citizen', 'assistance'], ['citizen', 'you'], ['citizen', 'sos'],
    ['lgu', 'facilities'], ['lgu', 'deepsearch'], ['lgu', 'assistance'], ['lgu', 'settings'],
  ];

  const state = {
    mode: 'both',
    citizen: 'care',
    lgu: 'login',
    lguAuthed: false,
    query: '',
    assistanceQuery: '',
    filter: 'all',
    selectedFacility: 'cdh',
    selectedProgramme: 'malasakit',
    guidanceId: 'cpr',
    deepState: 'idle',
    deepQuery: '',
    publishedNew: false,
    story: { playing: false, controller: null, progress: 0 },
  };

  const els = {
    studio: $('#studio'),
    devices: $('[data-devices]'),
    citizen: $('[data-citizen]'),
    lgu: $('[data-lgu]'),
    rail: $('[data-rail]'),
    caption: $('[data-story-caption]'),
    progress: $('[data-story-progress]'),
    playLabel: $('[data-play-label]'),
    playIcon: $('[data-play-icon]'),
    gallery: $('[data-gallery]'),
    galleryBody: $('[data-gallery-body]'),
    hud: $('[data-story-hud]'),
    hudText: $('[data-story-hud-text]'),
    hudProgress: $('[data-story-hud-progress]'),
    toast: $('[data-toast]'),
    cursor: $('[data-cursor]'),
    cursorLabel: $('[data-cursor-label]'),
  };

  const cursor = new EC.Cursor(els.cursor, els.cursorLabel);
  let toastTimer = 0;

  // ------------------------------------------------------------------
  // Render
  // ------------------------------------------------------------------

  function renderMode() {
    els.devices.dataset.mode = state.mode;
    $$('.seg [data-mode]').forEach((b) => {
      const active = b.dataset.mode === state.mode;
      b.classList.toggle('is-active', active);
      b.setAttribute('aria-selected', String(active));
    });
  }

  function renderCitizen() {
    const fn = EC.screens.citizen[state.citizen] || EC.screens.citizen.care;
    els.citizen.innerHTML = fn(state);
    requestAnimationFrame(scrollPhoneTop);
  }

  function renderLgu() {
    const screen = state.lgu === 'login' || state.lguAuthed ? state.lgu : 'login';
    const fn = EC.screens.lgu[screen] || EC.screens.lgu.login;
    els.lgu.innerHTML = fn(state);
    requestAnimationFrame(scrollLguTop);
  }

  function renderRail() {
    els.rail.innerHTML = QUICK_RAIL.map(([surface, screen]) => {
      const meta = SCREEN_META[surface][screen];
      const active = (surface === 'citizen' && state.citizen === screen) || (surface === 'lgu' && state.lgu === screen);
      return `<button type="button" class="rail-chip ${active ? 'is-active' : ''}" data-rail-surface="${surface}" data-rail-screen="${screen}">
        <span class="material-icons" aria-hidden="true">${meta.icon}</span>${meta.label}
      </button>`;
    }).join('');
  }

  function renderPlay() {
    const playing = state.story.playing;
    els.playLabel.textContent = playing ? 'Pause story' : 'Play the story';
    els.playIcon.textContent = playing ? 'pause' : 'play_arrow';
  }

  function renderGallery() {
    if (!els.galleryBody) return;
    const group = (surface, title, subtitle) => `
      <section class="gallery-group">
        <h3><span class="material-icons" aria-hidden="true">${surface === 'citizen' ? 'phone_iphone' : 'desktop_windows'}</span>${title} <span class="muted" style="font-weight:500">· ${subtitle}</span></h3>
        <div class="gallery-grid">
          ${Object.entries(SCREEN_META[surface]).map(([screen, meta]) => `
            <button type="button" class="gallery-card" data-gallery-surface="${surface}" data-gallery-screen="${screen}">
              <span class="gc-icon"><span class="material-icons" aria-hidden="true">${meta.icon}</span></span>
              <b>${meta.label}</b>
              <small>${meta.blurb}</small>
            </button>`).join('')}
        </div>
      </section>`;
    els.galleryBody.innerHTML =
      group('citizen', 'Citizen app', 'Care, Map, Assistance, You, SOS and supporting surfaces') +
      group('lgu', 'LGU console', 'Facilities, Assistance, Settings, DeepSearch and review');
  }

  function render() {
    renderMode();
    renderCitizen();
    renderLgu();
    renderRail();
    renderPlay();
    renderGallery();
  }

  function scrollPhoneTop() {
    const s = $('.p-scroll', els.citizen);
    if (s) s.scrollTop = 0;
  }

  function scrollLguTop() {
    const s = $('.lgu-main', els.lgu);
    if (s) s.scrollTop = 0;
  }

  // ------------------------------------------------------------------
  // Public verbs used by the story and by the UI
  // ------------------------------------------------------------------

  function caption(text, progress = state.story.progress) {
    state.story.progress = progress;
    els.caption.textContent = text;
    els.progress.style.width = `${Math.round(progress * 100)}%`;
    if (els.hudText) els.hudText.textContent = text;
    if (els.hudProgress) els.hudProgress.style.width = `${Math.round(progress * 100)}%`;
  }

  function showHud() {
    els.hud?.classList.add('is-visible');
  }

  function hideHud() {
    els.hud?.classList.remove('is-visible');
  }

  function toast(message) {
    clearTimeout(toastTimer);
    els.toast.textContent = message;
    els.toast.classList.add('is-visible');
    toastTimer = setTimeout(() => els.toast.classList.remove('is-visible'), 3200);
  }

  function setMode(mode) {
    state.mode = mode;
    renderMode();
  }

  function setCitizen(screen, opts = {}) {
    state.citizen = screen;
    renderCitizen();
    renderRail();
    if (opts.animate) {
      // The renderer already adds the entry animation; this is a hook for
      // future screen-level transitions.
    }
  }

  function setLgu(screen, opts = {}) {
    state.lgu = screen;
    renderLgu();
    renderRail();
  }

  function navigateCitizen(screen) {
    if (state.mode === 'lgu') setMode('citizen');
    setCitizen(screen);
  }

  function navigateLgu(screen) {
    if (state.mode === 'citizen') setMode('lgu');
    if (screen !== 'login' && !state.lguAuthed) {
      state.lguAuthed = true;
      toast('Demo workspace — no account was created.');
    }
    setLgu(screen);
  }

  function navigateSurface(surface, screen) {
    if (surface === 'citizen') navigateCitizen(screen);
    else navigateLgu(screen);
  }

  function filterCare() {
    const q = state.query.toLowerCase().trim();
    $$('[data-care-list] .p-card').forEach((card) => {
      const name = card.dataset.name || '';
      card.style.display = !q || name.includes(q) ? '' : 'none';
    });
  }

  function filterAssistance() {
    const q = state.assistanceQuery.toLowerCase().trim();
    $$('.p-scroll .p-card[data-name]').forEach((card) => {
      if (!card.closest('[data-care-list]')) {
        const name = card.dataset.name || '';
        card.style.display = !q || name.includes(q) ? '' : 'none';
      }
    });
  }

  // ------------------------------------------------------------------
  // Story
  // ------------------------------------------------------------------

  function resetFloating() {
    $$('.floating-card').forEach((el) => {
      el.style.display = '';
      el.style.opacity = '';
      el.style.transform = '';
      el.style.position = '';
      el.style.left = '';
      el.style.top = '';
      el.style.width = '';
      el.style.height = '';
      el.style.zIndex = '';
      el.style.pointerEvents = '';
    });
  }

  function resetStory() {
    stopStory();
    state.mode = 'both';
    state.citizen = 'care';
    state.lgu = 'login';
    state.lguAuthed = false;
    state.query = '';
    state.assistanceQuery = '';
    state.filter = 'all';
    state.selectedFacility = 'cdh';
    state.selectedProgramme = 'malasakit';
    state.guidanceId = 'cpr';
    state.deepState = 'idle';
    state.deepQuery = '';
    state.publishedNew = false;
    resetFloating();
    hideHud();
    caption('Ready when you are.', 0);
    render();
  }

  function stopStory(reason) {
    if (!state.story.playing) return;
    state.story.controller?.abort();
    cursor.cancel();
    cursor.hide();
    state.story.playing = false;
    state.story.controller = null;
    hideHud();
    renderPlay();
    if (reason) toast(reason);
  }

  async function startStory() {
    if (EC.Spring.reduced()) {
      state.mode = 'both';
      state.lguAuthed = true;
      state.lgu = 'facilities';
      state.citizen = 'care';
      caption('Reduced motion: the screens are ready to explore.', 1);
      render();
      toast('Story skipped because reduced motion is on.');
      return;
    }
    if (state.story.playing) {
      stopStory('Story paused.');
      return;
    }
    resetStory();
    showHud();
    state.story.playing = true;
    state.story.controller = new AbortController();
    renderPlay();
    try {
      await EC.story({
        app: { caption, toast, setCitizen, setLgu, setMode },
        cursor,
        signal: state.story.controller.signal,
      });
    } catch (error) {
      // A user interruption aborts the story; that is expected.
      if (!state.story.controller?.signal.aborted) console.warn(error);
    } finally {
      if (state.story.playing) {
        state.story.playing = false;
        state.story.controller = null;
        hideHud();
        renderPlay();
        cursor.hide();
      }
    }
  }

  // ------------------------------------------------------------------
  // Events
  // ------------------------------------------------------------------

  function handleAction(el) {
    const action = el.dataset.action;
    switch (action) {
      case 'play':
        startStory();
        break;
      case 'gallery':
        openGallery();
        break;
      case 'close-gallery':
        closeGallery();
        break;
      case 'float-care':
      case 'float-publish':
        startStory();
        break;
      case 'lgu-sign-in':
        state.lguAuthed = true;
        setLgu('facilities');
        toast('Signed in to the hosted Supabase session.');
        break;
      case 'open-deepsearch':
        state.lguAuthed = true;
        setLgu('deepsearch');
        if (state.deepState !== 'imported') state.deepState = 'results';
        setLgu('deepsearch');
        break;
      case 'deep-search': {
        const input = $('input[data-action="deep-query"]', els.lgu);
        state.deepQuery = input?.value || state.deepQuery || 'Cabadbaran Medical Center';
        state.deepState = 'running';
        renderLgu();
        toast('Searching the web. Nothing is published.');
        setTimeout(() => {
          if (state.lgu !== 'deepsearch') return;
          state.deepState = 'results';
          renderLgu();
          toast('2 candidates found. Review before importing.');
        }, 1600);
        break;
      }
      case 'import-candidate':
        state.deepState = 'imported';
        state.selectedFacility = 'cmc';
        renderLgu();
        toast('Draft created. Verification is still required.');
        break;
      case 'open-lgu-facility':
        state.lguAuthed = true;
        state.selectedFacility = el.dataset.id || 'cmc';
        setLgu('facility');
        break;
      case 'publish-facility':
        state.publishedNew = true;
        state.citizen = 'care';
        state.lgu = 'facilities';
        render();
        toast('Published. The citizen view now shows the record.');
        break;
      case 'approve-facility':
        toast('Approved for publication. Publish when ready.');
        break;
      case 'publish-programme':
        toast('Programme published. The citizen view will update.');
        break;
      case 'approve-programme':
        toast('Programme approved for publication.');
        break;
      case 'duplicates':
        state.lguAuthed = true;
        setLgu('duplicates');
        break;
      case 'merge-records':
        toast('Merge preview only; nothing was changed.');
        setLgu('facilities');
        break;
      case 'open-assistance-search':
        state.lguAuthed = true;
        setLgu('assistanceSearch');
        break;
      case 'open-lgu-programme':
        state.lguAuthed = true;
        state.selectedProgramme = el.dataset.id || 'malasakit';
        setLgu('programme');
        break;
      case 'add-facility':
      case 'add-programme':
        toast('The record editor would open here.');
        break;
      case 'save-settings':
        toast('Settings saved.');
        break;
      case 'open-sos':
        setCitizen('sos');
        break;
      case 'call-911':
        toast('Dialer would open for 911. EmergenC does not place the call.');
        break;
      case 'call':
        toast('Dialer would open for the verified contact.');
        break;
      case 'save':
        toast('Saved on this device.');
        break;
      case 'open-source':
        toast('The official source would open in your browser.');
        break;
      case 'start-route':
        toast('Route started in the map.');
        break;
      case 'back-facility':
        setCitizen('facility');
        break;
      case 'back-sos':
        setCitizen('sos');
        break;
      case 'open-guidance':
        state.guidanceId = el.dataset.id || 'cpr';
        setCitizen('guidance');
        break;
      case 'open-facility':
        state.selectedFacility = el.dataset.id || 'cdh';
        setCitizen('facility');
        break;
      case 'open-route':
        state.selectedFacility = el.dataset.id || 'cdh';
        setCitizen('route');
        break;
      case 'open-programme':
        state.selectedProgramme = el.dataset.id || 'malasakit';
        setCitizen('programme');
        break;
      case 'select-facility':
        state.selectedFacility = el.dataset.id || 'cdh';
        renderCitizen();
        break;
      case 'care-filter':
        state.filter = el.dataset.filter || 'all';
        renderCitizen();
        break;
      default:
        break;
    }
  }

  function openGallery() {
    renderGallery();
    els.gallery.hidden = false;
    $('[data-action="close-gallery"]', els.gallery)?.focus();
  }

  function closeGallery() {
    els.gallery.hidden = true;
  }

  els.studio.addEventListener('click', (event) => {
    const modeEl = event.target.closest('.seg [data-mode]');
    if (modeEl) {
      setMode(modeEl.dataset.mode);
      return;
    }

    const galleryCard = event.target.closest('[data-gallery-surface]');
    if (galleryCard) {
      closeGallery();
      const surface = galleryCard.dataset.gallerySurface;
      const screen = galleryCard.dataset.galleryScreen;
      if (surface === 'lgu' && screen !== 'login') state.lguAuthed = true;
      setMode(surface);
      navigateSurface(surface, screen);
      return;
    }

    const rail = event.target.closest('[data-rail-surface]');
    if (rail) {
      const surface = rail.dataset.railSurface;
      const screen = rail.dataset.railScreen;
      if (surface === 'lgu' && screen !== 'login') state.lguAuthed = true;
      if (state.mode !== 'both') setMode(surface);
      navigateSurface(surface, screen);
      return;
    }

    const lguNav = event.target.closest('[data-lgu-nav]');
    if (lguNav) {
      navigateLgu(lguNav.dataset.lguNav);
      return;
    }

    const nav = event.target.closest('[data-nav]');
    if (nav && nav.dataset.nav === 'citizen') {
      navigateCitizen(nav.dataset.screen);
      return;
    }

    const actionEl = event.target.closest('[data-action]');
    if (actionEl) {
      handleAction(actionEl);
      return;
    }

    if (event.target === els.gallery) closeGallery();
  });

  els.studio.addEventListener('input', (event) => {
    const t = event.target;
    if (t.matches('input[data-action="care-search"]')) {
      state.query = t.value;
      filterCare();
    } else if (t.matches('input[data-action="assistance-search"]')) {
      state.assistanceQuery = t.value;
      filterAssistance();
    } else if (t.matches('input[data-action="deep-query"]')) {
      state.deepQuery = t.value;
    }
  });

  // Taking over is a first-class action: any pointer down on the stage stops
  // the choreography, and the interface stays where it is.
  $('.stage').addEventListener('pointerdown', () => {
    if (state.story.playing) stopStory('You took over. Story paused.');
  }, { capture: true });

  document.addEventListener('keydown', (event) => {
    if (event.key === 'Escape') {
      if (!els.gallery.hidden) {
        closeGallery();
      } else if (state.citizen === 'sos') {
        setCitizen('care');
      }
    }
    if (event.key === ' ' && event.target === document.body) {
      event.preventDefault();
      startStory();
    }
  });

  // Boot.
  render();
  cursor.hide();
  caption('Ready when you are.', 0);

  // Expose a tiny debugging surface for design review.
  window.EC.app = {
    state,
    render,
    startStory,
    stopStory,
    setMode,
    setCitizen,
    setLgu,
  };
})();
