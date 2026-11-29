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
  if (document.body.classList.contains('lgu-page')) setPanel('overview');
})();
