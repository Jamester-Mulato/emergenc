(() => {
  const $ = (sel, root = document) => root.querySelector(sel);
  const $$ = (sel, root = document) => Array.from(root.querySelectorAll(sel));

  const toastEl = $('[data-toast-el]');
  let toastTimer;
  function toast(message) {
    if (!toastEl || !message) return;
    toastEl.textContent = message;
    toastEl.classList.add('is-visible');
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => toastEl.classList.remove('is-visible'), 1900);
  }

  /* ---------- Citizen screen navigation ---------- */
  const mainScreens = new Set(['care', 'map', 'saved', 'you']);
  const screenChips = $$('.screen-chip');
  const tabbar = $('[data-tabbar]');

  function setScreen(name) {
    const target = $(`[data-screen="${name}"]`);
    if (!target) return;
    $$('.screen').forEach((screen) => screen.classList.toggle('is-active', screen === target));
    screenChips.forEach((chip) => chip.classList.toggle('is-active', chip.dataset.go === name));
    $$('.tab').forEach((tab) => tab.classList.toggle('is-active', tab.dataset.go === name));
    if (tabbar) tabbar.classList.toggle('is-hidden', target.dataset.nav !== 'true');
    target.scrollTop = 0;
    if (name === 'sos') target.classList.add('is-dark');
  }

  $$('[data-go]').forEach((el) => {
    el.addEventListener('click', (event) => {
      event.preventDefault();
      setScreen(el.dataset.go);
      if (el.dataset.paneTarget) {
        const segment = $(`[data-segment="${el.dataset.paneTarget}"]`);
        if (segment) segment.click();
      }
    });
  });

  /* ---------- Toast triggers ---------- */
  $$('[data-toast]').forEach((el) => {
    el.addEventListener('click', (event) => {
      if (el.closest('[data-go]')) return;
      event.preventDefault();
      toast(el.dataset.toast);
    });
  });

  /* ---------- Switches ---------- */
  $$('[data-toggle]').forEach((el) => {
    el.addEventListener('click', () => {
      el.classList.toggle('off');
      toast(el.classList.contains('off') ? 'Turned off.' : 'Turned on.');
    });
  });

  /* ---------- Single-select chips ---------- */
  $$('[data-select]').forEach((el) => {
    el.addEventListener('click', () => {
      const group = el.closest('.cluster-grid, .symptom-row, .filter-chips, .need-chips, .saved-filter');
      if (!group) return;
      $$('[data-select]', group).forEach((item) => item.classList.remove('is-active'));
      el.classList.add('is-active');
    });
  });

  /* ---------- Saved segments ---------- */
  $$('[data-segment]').forEach((el) => {
    el.addEventListener('click', () => {
      $$('[data-segment]').forEach((item) => item.classList.toggle('is-active', item === el));
      const pane = el.dataset.segment;
      $$('[data-pane]').forEach((item) => {
        item.hidden = item.dataset.pane !== pane;
      });
    });
  });

  /* ---------- LGU panel navigation ---------- */
  function setPanel(name) {
    const target = $(`[data-panel-view="${name}"]`);
    if (!target) return;
    $$('[data-panel-view]').forEach((view) => view.classList.toggle('is-active', view === target));
    $$('.rail-link[data-panel]').forEach((link) => link.classList.toggle('is-active', link.dataset.panel === name));
    const title = target.dataset.title || name;
    const crumb = $('[data-crumb]');
    if (crumb) crumb.textContent = title;
    window.scrollTo({ top: 0, behavior: 'smooth' });
    closeLogin();
  }

  $$('[data-panel]').forEach((el) => {
    el.addEventListener('click', (event) => {
      event.preventDefault();
      setPanel(el.dataset.panel);
    });
  });

  /* ---------- LGU inner tabs ---------- */
  $$('[data-subtab]').forEach((el) => {
    el.addEventListener('click', () => {
      const scope = el.closest('[data-subtabs]');
      if (!scope) return;
      $$('[data-subtab]', scope).forEach((item) => item.classList.toggle('is-active', item === el));
      const name = el.dataset.subtab;
      $$('[data-subview]', scope).forEach((view) => {
        view.hidden = view.dataset.subview !== name;
      });
    });
  });

  $$('.tab-btn:not([data-subtab])').forEach((el) => {
    el.addEventListener('click', () => {
      const scope = el.closest('.tabs');
      if (!scope) return;
      $$('.tab-btn', scope).forEach((item) => item.classList.toggle('is-active', item === el));
    });
  });

  /* ---------- LGU report selection ---------- */
  $$('[data-case-row]').forEach((row) => {
    row.addEventListener('click', () => {
      $$('[data-case-row]').forEach((item) => item.classList.toggle('is-selected', item === row));
      const id = $('[data-detail-id]');
      const title = $('[data-detail-title]');
      if (id && row.dataset.caseId) id.textContent = row.dataset.caseId;
      if (title && row.dataset.caseTitle) title.textContent = row.dataset.caseTitle;
      toast('Case selected. Detail panel updated.');
    });
  });

  /* ---------- LGU facility editor sections ---------- */
  $$('[data-add-section]').forEach((el) => {
    el.addEventListener('click', () => {
      const list = el.closest('.editor-section')?.querySelector('.section-editor-list');
      if (!list) return;
      const row = list.querySelector('.section-editor-row')?.cloneNode(true);
      if (!row) return;
      row.querySelectorAll('input, textarea').forEach((input) => { input.value = ''; });
      list.appendChild(row);
      toast('Information section added. Fill in the label and details.');
    });
  });

  $$('[data-remove-section]').forEach((el) => {
    el.addEventListener('click', () => {
      const row = el.closest('.section-editor-row');
      if (row) row.remove();
      toast('Section removed.');
    });
  });

  /* ---------- Login ---------- */
  const login = $('.login-screen');
  function openLogin() {
    if (!login) return;
    login.classList.add('is-active');
    document.body.style.overflow = 'hidden';
  }
  function closeLogin() {
    if (!login) return;
    login.classList.remove('is-active');
    document.body.style.overflow = '';
  }
  $$('[data-login]').forEach((el) => el.addEventListener('click', openLogin));
  $$('[data-login-submit]').forEach((el) => el.addEventListener('click', () => {
    closeLogin();
    setPanel('overview');
    toast('Signed in to the information desk (sample).');
  }));
  $$('[data-logout]').forEach((el) => el.addEventListener('click', () => {
    openLogin();
    toast('Signed out (sample).');
  }));

  /* ---------- LGU crisis action ---------- */
  $$('[data-crisis]').forEach((el) => {
    el.addEventListener('click', () => {
      const active = el.dataset.crisis === 'activate';
      const badge = $('[data-crisis-badge]');
      if (badge) {
        badge.textContent = active ? 'EOC active' : 'EOC standby';
        badge.className = active ? 'pill pill-lime' : 'pill pill-neutral';
      }
      toast(active ? 'EOC activated. Command staff notified.' : 'EOC standing down.');
    });
  });

  /* ---------- Role selection ---------- */
  $$('[data-role]').forEach((el) => {
    el.addEventListener('click', () => {
      $$('[data-role]').forEach((item) => item.classList.toggle('is-active', item === el));
      const role = $('[data-selected-role]');
      if (role) role.textContent = el.dataset.role;
    });
  });

  /* ---------- Facility operator navigation ---------- */
  function setOpView(name) {
    const target = $(`[data-op-view="${name}"]`);
    if (!target) return;
    $$('[data-op-view]').forEach((view) => view.classList.toggle('is-active', view === target));
    $$('[data-op-tab]').forEach((tab) => tab.classList.toggle('is-active', tab.dataset.opTab === name));
    window.scrollTo({ top: 0, behavior: 'smooth' });
  }

  $$('[data-op-tab]').forEach((el) => {
    el.addEventListener('click', (event) => {
      event.preventDefault();
      setOpView(el.dataset.opTab);
    });
  });

  function formatOpTime(date) {
    return date.toLocaleTimeString('en-PH', { hour: '2-digit', minute: '2-digit', hour12: false });
  }

  function formatOpDate(date) {
    return date.toLocaleDateString('en-PH', { weekday: 'long', day: 'numeric', month: 'long' });
  }

  function setOpFreshness(minutesAgo, ttl) {
    const remaining = Math.max(ttl - minutesAgo, 0);
    const until = new Date(Date.now() + remaining * 60000);
    const label = $('[data-op-freshness-label]');
    const sub = $('[data-op-freshness-sub]');
    const bar = $('[data-op-freshness-bar]');
    const remainingEl = $('[data-op-remaining]');
    const meta = $('[data-op-preview-meta]');
    const ago = minutesAgo === 0 ? 'just now' : `${minutesAgo} min ago`;
    if (label) label.textContent = minutesAgo === 0 ? 'Confirmed just now' : `Confirmed ${minutesAgo} minutes ago`;
    if (sub) sub.textContent = remaining > 0 ? `Live until ${formatOpTime(until)} · then citizens see “call to confirm”` : 'Expired · citizens see “call to confirm”';
    if (bar) bar.style.width = `${Math.round((remaining / ttl) * 100)}%`;
    if (remainingEl) remainingEl.textContent = remaining > 0 ? `${remaining} min left` : 'Expired';
    if (meta) meta.textContent = `Confirmed ${ago} · expires ${formatOpTime(until)}`;
  }

  const opTone = {
    Open: { pill: 'pill pill-green', preview: '', icon: 'check_circle' },
    Divert: { pill: 'pill pill-amber', preview: 'is-amber', icon: 'alt_route' },
    Limited: { pill: 'pill pill-amber', preview: 'is-amber', icon: 'error' },
    Closed: { pill: 'pill pill-red', preview: 'is-red', icon: 'cancel' },
    Unknown: { pill: 'pill pill-neutral', preview: 'is-neutral', icon: 'help' }
  };

  function renderOpStatus(status) {
    const tone = opTone[status] || opTone.Unknown;
    const badge = $('[data-op-status-badge]');
    const preview = $('[data-op-preview-status]');
    if (badge) {
      badge.textContent = status;
      badge.className = tone.pill;
    }
    if (preview) {
      preview.className = `op-preview-status ${tone.preview}`.trim();
      preview.innerHTML = `<span class="material-icons" style="font-size:13px">${tone.icon}</span><span>ER · ${status}</span>`;
    }
  }

  $$('[data-op-status]').forEach((el) => {
    el.addEventListener('click', () => {
      $$('[data-op-status]').forEach((choice) => choice.classList.toggle('is-active', choice === el));
      renderOpStatus(el.dataset.opStatus);
      toast(`${el.dataset.opStatus} selected. Confirm status now to publish.`);
    });
  });

  const opNote = $('[data-op-note]');
  if (opNote) {
    opNote.addEventListener('input', () => {
      const preview = $('[data-op-preview-note]');
      if (preview) preview.textContent = opNote.value || 'No public note from the operator.';
    });
  }

  $$('[data-op-confirm]').forEach((el) => {
    el.addEventListener('click', () => {
      const active = $('[data-op-status].is-active');
      const status = active?.dataset.opStatus || 'Unknown';
      renderOpStatus(status);
      setOpFreshness(0, 45);
      const live = $('[data-op-live-label]');
      if (live) live.textContent = `ER ${status.toLowerCase()} · confirmed just now`;
      const meta = $('[data-op-preview-meta]');
      if (meta) {
        const until = new Date(Date.now() + 45 * 60000);
        meta.textContent = `Confirmed just now · expires ${formatOpTime(until)}`;
      }
      toast(`Status published: ER ${status.toLowerCase()}. Live for 45 minutes.`);
    });
  });

  const opBedToggle = $('[data-op-bed-toggle]');
  if (opBedToggle) {
    opBedToggle.addEventListener('click', () => {
      const turningOn = opBedToggle.classList.contains('off');
      opBedToggle.classList.toggle('off');
      const input = $('[data-op-bed-input]');
      if (input) {
        input.disabled = !turningOn;
        input.value = turningOn ? '4' : 'Not published';
      }
      toast(turningOn ? 'Bed count will be published with the next confirmation.' : 'Bed count unpublished. Citizens see “Not reported.”');
    });
  }

  $$('[data-op-login]').forEach((el) => el.addEventListener('click', openLogin));
  $$('[data-op-login-submit]').forEach((el) => el.addEventListener('click', () => {
    closeLogin();
    setOpView('status');
    toast('Signed in as Maria Santos · Cabadbaran District Hospital.');
  }));

  $$('.op-filter button').forEach((el) => {
    el.addEventListener('click', () => {
      $$('.op-filter button').forEach((item) => item.classList.toggle('is-active', item === el));
    });
  });

  /* ---------- Escape ---------- */
  document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape') {
      if (login && login.classList.contains('is-active')) {
        closeLogin();
      } else if (document.body.classList.contains('citizen-page')) {
        const active = $('.screen.is-active');
        if (active && active.dataset.nav === 'false') setScreen('care');
      }
    }
  });

  /* ---------- Initial state ---------- */
  if (document.body.classList.contains('citizen-page')) setScreen('care');
  if (document.body.classList.contains('lgu-page')) {
    const startWithLogin = login && login.classList.contains('is-active');
    setPanel('overview');
    if (startWithLogin) openLogin();
  }
  if (document.body.classList.contains('operator-page')) {
    const nowEl = $('[data-op-now]');
    if (nowEl) nowEl.textContent = `${formatOpDate(new Date())} · ${formatOpTime(new Date())}`;
    setOpView('status');
    setOpFreshness(2, 45);
  }
})();
