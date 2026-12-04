/* DeepSearch — shared facilities + assistance discovery modal. */
(() => {
  const $ = (sel) => document.querySelector(sel);
  const modal = $('[data-ds-modal]');
  const run = $('[data-ds-run]');
  const query = $('[data-ds-query]');
  const results = $('[data-ds-results]');
  const empty = $('[data-ds-empty]');
  const progress = $('[data-ds-progress] span');
  const log = $('[data-ds-log]');
  const status = $('[data-ds-status]');
  if (!run || !modal) return;

  let running = false;
  const toastEl = $('[data-toast-el]');
  let toastTimer;
  function toast(message) {
    if (!toastEl) return;
    toastEl.textContent = message;
    toastEl.classList.add('is-visible');
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => toastEl.classList.remove('is-visible'), 2200);
  }

  const lines = [
    'GET doh.gov.ph/nhfr/v2/search?municipality=Cabadbaran — 200 OK',
    '4 facility nodes inside Cabadbaran + 2km buffer',
    'Normalizing barangay names against PSA geocode table…',
    'LGU assistance registry: 2 published programmes matched',
    'PhilHealth provider registry: 2 accredited matches',
    'OpenStreetMap cross-check: gate coordinate drift 18m',
    'Rule 41-B gate: candidates enter the draft queue only',
  ];

  function addLine(text) {
    if (!log) return;
    const p = document.createElement('p');
    const t = new Date().toLocaleTimeString('en-PH', { hour: '2-digit', minute: '2-digit', second: '2-digit', hour12: false });
    p.innerHTML = `<span class="ds-log-time">${t}</span> ${text}`;
    log.appendChild(p);
    log.scrollTop = log.scrollHeight;
  }

  function reset() {
    if (!results) return;
    results.classList.remove('is-ready');
    results.querySelectorAll('tbody tr').forEach((row) => {
      row.hidden = true;
      const button = row.querySelector('[data-ds-import]');
      if (button) {
        button.classList.remove('is-done');
        button.textContent = 'Import draft';
        button.disabled = false;
      }
    });
    if (empty) empty.hidden = false;
    if (log) log.innerHTML = '';
    if (progress) progress.style.width = '0%';
    if (status) status.innerHTML = '<i></i> Ready to crawl';
  }

  function showRows(q) {
    if (!results) return;
    if (empty) empty.hidden = true;
    const term = q.trim().toLowerCase();
    let count = 0;
    let facility = 0;
    let assistance = 0;
    results.querySelectorAll('tbody tr').forEach((row) => {
      const match = !term || row.textContent.toLowerCase().includes(term);
      row.hidden = !match;
      if (match) {
        count += 1;
        if (row.dataset.dsKind === 'assistance') assistance += 1;
        else facility += 1;
      }
    });
    results.classList.add('is-ready');
    if (status) status.innerHTML = `<i></i> ${facility} ${facility === 1 ? 'facility' : 'facilities'} · ${assistance} assistance`;
  }

  function openModal() {
    modal.hidden = false;
    modal.style.display = '';
    document.body.style.overflow = 'hidden';
    reset();
    if (query) {
      query.value = '';
      setTimeout(() => query.focus(), 260);
    }
  }
  function closeModal() {
    modal.hidden = true;
    modal.style.display = 'none';
    document.body.style.overflow = '';
  }

  document.querySelectorAll('[data-ds-open]').forEach((button) => button.addEventListener('click', openModal));
  document.querySelectorAll('[data-ds-close]').forEach((button) => button.addEventListener('click', closeModal));
  document.addEventListener('keydown', (event) => {
    if (event.key === 'Escape' && !modal.hidden) closeModal();
  });

  run.addEventListener('click', () => {
    if (running) return;
    running = true;
    run.disabled = true;
    run.textContent = 'Searching…';
    reset();
    if (status) status.innerHTML = '<i></i> Crawling 24 sources';
    let step = 0;
    const timer = setInterval(() => {
      if (progress) progress.style.width = `${Math.min(90, (step + 1) * 13)}%`;
      if (step < lines.length) addLine(lines[step]);
      step += 1;
    }, 240);
    setTimeout(() => {
      clearInterval(timer);
      if (progress) progress.style.width = '100%';
      addLine('Search complete — facilities and assistance indexed');
      showRows(query.value || '');
      running = false;
      run.disabled = false;
      run.textContent = 'Run again';
      toast('DeepSearch complete — review the candidates');
    }, 1700);
  });

  document.querySelectorAll('[data-ds-import]').forEach((button) => {
    button.addEventListener('click', () => {
      button.classList.add('is-done');
      button.textContent = 'Draft imported';
      button.disabled = true;
      const row = button.closest('tr');
      const pill = row?.querySelector('[data-ds-review]');
      if (pill) { pill.className = 'pill pill-green'; pill.textContent = 'Draft'; }
      toast('Candidate imported as a draft. Verification required.');
    });
  });

  document.querySelectorAll('[data-ds-open-programme]').forEach((button) => {
    button.addEventListener('click', () => {
      toast('Programme preview opened from the assistance registry.');
      closeModal();
    });
  });
})();
