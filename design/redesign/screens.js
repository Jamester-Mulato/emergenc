/* Screen renderers. Each function returns HTML for one screen.
   They are pure: state in, markup out. app.js owns navigation and actions. */
window.EC = window.EC || {};

EC.screens = (() => {
  const d = EC.data;

  const icon = (name, cls = '') => `<span class="material-icons ${cls}" aria-hidden="true">${name}</span>`;
  const pill = (text, tone = 'green', ic = '') => `<span class="pill pill-${tone}">${ic ? icon(ic) : ''}${text}</span>`;
  const lguStatus = (text, tone = 'green') => `<span class="lgu-status-pill ${tone}">${text}</span>`;
  const facility = (id) => d.facilities.find((f) => f.id === id) || d.facilities[0];
  const programme = (id) => d.programmes.find((p) => p.id === id) || d.programmes[0];
  const guidance = (id) => d.guidance.find((g) => g.id === id) || d.guidance[10];

  const statusBar = () => `
    <div class="p-status">
      <span class="p-time">9:41</span>
      <span class="p-island" aria-hidden="true"></span>
      <span class="p-status-icons">
        ${icon('signal_cellular_alt')}
        ${icon('wifi')}
        ${icon('battery_full')}
      </span>
    </div>`;

  const nav = (active = 'care') => `
    <nav class="p-nav" aria-label="Citizen">
      <button type="button" class="p-nav-item ${active === 'care' ? 'is-active' : ''}" data-nav="citizen" data-screen="care" data-cursor="nav-care">
        ${icon('favorite')}<span>Care</span>
      </button>
      <button type="button" class="p-nav-item ${active === 'map' ? 'is-active' : ''}" data-nav="citizen" data-screen="map" data-cursor="nav-map">
        ${icon('map')}<span>Map</span>
      </button>
      <button type="button" class="p-nav-item ${active === 'assistance' ? 'is-active' : ''}" data-nav="citizen" data-screen="assistance" data-cursor="nav-assistance">
        ${icon('volunteer_activism')}<span>Assistance</span>
      </button>
      <button type="button" class="p-nav-item ${active === 'you' ? 'is-active' : ''}" data-nav="citizen" data-screen="you" data-cursor="nav-you">
        ${icon('person')}<span>You</span>
      </button>
    </nav>`;

  const sosButton = () => `
    <button type="button" class="p-sos" data-action="open-sos" data-cursor="sos" aria-label="Open emergency guidance">
      ${icon('emergency')}
    </button>`;

  const facilityCard = (f) => `
    <button type="button" class="p-card" data-action="open-facility" data-id="${f.id}" data-cursor="facility-${f.id}" data-name="${f.name.toLowerCase()}">
      <span class="p-card-icon ${f.accent === 'blue' ? 'blue' : f.accent === 'amber' ? 'amber' : ''}">${icon(f.type.includes('hospital') ? 'local_hospital' : f.type.includes('Birthing') ? 'pregnant_woman' : 'health_and_safety')}</span>
      <span class="p-card-body">
        <span class="p-card-title">${f.name}</span>
        <span class="p-card-sub">${f.type} · ${f.address}</span>
        <span class="p-card-meta">
          ${pill(f.distance, 'gray', 'near_me')}
          ${f.open24 ? pill('Open 24/7', 'green', 'schedule') : pill('See hours', 'gray', 'schedule')}
          ${f.verification === 'Verified' ? pill('Verified', 'lime', 'verified') : pill(f.verification, 'amber', 'pending')}
        </span>
      </span>
      ${icon('chevron_right', 'p-chevron')}
    </button>`;

  const assistanceCard = (p) => `
    <button type="button" class="p-card" data-action="open-programme" data-id="${p.id}" data-cursor="programme-${p.id}" data-name="${p.name.toLowerCase()}">
      <span class="p-card-icon ${p.categoryTone === 'blue' ? 'blue' : p.categoryTone === 'amber' ? 'amber' : ''}">${icon(p.category === 'Dialysis' ? 'water_drop' : p.category === 'Financial aid' ? 'payments' : 'receipt_long')}</span>
      <span class="p-card-body">
        <span class="p-card-title">${p.name}</span>
        <span class="p-card-sub">${p.agency} · ${p.category}</span>
        <span class="p-card-meta">
          ${pill(p.deadline ? `Deadline ${p.deadline}` : d.labels.noDeadline, p.deadline ? 'amber' : 'gray', 'event')}
          ${p.verification === 'Verified' ? pill('Verified', 'lime', 'verified') : pill(p.verification, 'amber', 'pending')}
        </span>
      </span>
      ${icon('chevron_right', 'p-chevron')}
    </button>`;

  const citizen = {
    care(state) {
      const q = (state.query || '').toLowerCase().trim();
      let list = d.facilities.filter((f) => f.publication === 'Published' || (state.publishedNew && f.id === 'cmc'));
      if (q) list = list.filter((f) => `${f.name} ${f.type} ${f.address} ${f.services.map((s) => s.name).join(' ')}`.toLowerCase().includes(q));
      if (state.filter === 'emergency') list = list.filter((f) => f.open24 || f.er !== 'No emergency room');
      if (state.filter === 'open') list = list.filter((f) => f.open24);
      if (state.publishedNew) {
        const cmc = d.facilities.find((f) => f.id === 'cmc');
        if (cmc && !list.some((f) => f.id === 'cmc')) list = [cmc, ...list];
      }
      const hero = facility('cdh');
      return `
        ${statusBar()}
        <div class="p-scroll screen-enter">
          <header class="p-header">
            <div>
              <div class="p-eyebrow">${d.city}</div>
              <h1 class="p-title">Care near you</h1>
              <p class="p-sub">Verified facilities, services and entrances.</p>
            </div>
            <span class="p-avatar">JD</span>
          </header>

          <label class="p-search" data-cursor="care-search">
            ${icon('search')}
            <input type="search" value="${state.query || ''}" placeholder="Search name, service, barangay…" data-action="care-search" aria-label="Search facilities">
            <span class="p-search-filter">${icon('tune')}</span>
          </label>

          <div class="p-filters" role="group" aria-label="Filters">
            <button type="button" class="p-chip ${state.filter === 'all' ? 'is-active' : ''}" data-action="care-filter" data-filter="all">${icon('apps')} All</button>
            <button type="button" class="p-chip ${state.filter === 'emergency' ? 'is-active' : ''}" data-action="care-filter" data-filter="emergency">${icon('emergency')} Emergency</button>
            <button type="button" class="p-chip ${state.filter === 'open' ? 'is-active' : ''}" data-action="care-filter" data-filter="open">${icon('schedule')} Open 24/7</button>
            <button type="button" class="p-chip" data-action="care-filter" data-filter="verified">${icon('verified')} Verified</button>
          </div>

          <article class="p-hero" data-cursor="hero-er">
            <div class="p-hero-map"></div>
            <div class="p-hero-content">
              <span class="p-hero-badge">${icon('near_me')} Nearest emergency room</span>
              <h2 class="p-hero-title">${hero.name}</h2>
              <div class="p-hero-meta">${pill(hero.distance, 'lime', 'near_me')} ${pill(hero.drive, 'gray', 'directions_car')} ${pill(hero.er, 'green', 'schedule')}</div>
              <div class="p-hero-actions">
                <button type="button" class="p-hero-action primary" data-action="open-route" data-id="${hero.id}" data-cursor="hero-directions">${icon('directions')} Directions</button>
                <button type="button" class="p-hero-action" data-action="open-facility" data-id="${hero.id}">${icon('info')} Details</button>
              </div>
            </div>
          </article>

          <section class="p-section">
            <div class="p-section-head">
              <h2 class="p-section-title">${q ? `Results for “${state.query}”` : 'Verified facilities'}</h2>
              <span class="p-link">${list.length} nearby ${icon('arrow_forward')}</span>
            </div>
            <div data-care-list>
              ${list.map(facilityCard).join('') || `<div class="p-info-card"><p class="p-card-sub">No published facility matches that search.</p></div>`}
            </div>
          </section>

          <section class="p-section">
            <div class="p-section-head">
              <h2 class="p-section-title">Assistance</h2>
              <button type="button" class="p-link" data-nav="citizen" data-screen="assistance">All programmes ${icon('arrow_forward')}</button>
            </div>
            <button type="button" class="p-assist-card" data-action="open-programme" data-id="malasakit" data-cursor="programme-malasakit">
              <span class="p-assist-icon">${icon('volunteer_activism')}</span>
              <span><b>Malasakit Center</b><small>Hospital bill assistance · verify eligibility</small></span>
              ${icon('chevron_right', 'p-chevron')}
            </button>
          </section>
        </div>
        ${sosButton()}
        ${nav('care')}`;
    },

    map(state) {
      const selected = facility(state.selectedFacility || 'cdh');
      return `
        ${statusBar()}
        <div class="p-map screen-enter">
          <svg class="p-map-svg" viewBox="0 0 320 620" preserveAspectRatio="none" aria-hidden="true">
            <rect width="320" height="620" fill="#E8EFE8"/>
            <path d="M-20 130 C60 120 90 190 150 190 S250 150 340 175" fill="none" stroke="#FFFFFF" stroke-width="22" opacity=".9"/>
            <path d="M-20 130 C60 120 90 190 150 190 S250 150 340 175" fill="none" stroke="#D7E5D9" stroke-width="1"/>
            <path d="M40 -20 C50 100 90 220 80 360 S50 520 70 660" fill="none" stroke="#FFFFFF" stroke-width="18" opacity=".8"/>
            <path d="M250 -20 C230 120 260 250 240 380 S220 520 230 660" fill="none" stroke="#FFFFFF" stroke-width="14" opacity=".75"/>
            <path d="M-20 420 C70 400 110 450 180 440 S280 400 340 430" fill="none" stroke="#FFFFFF" stroke-width="18" opacity=".8"/>
            <path d="M-10 90 C90 80 110 60 180 80 S280 110 330 95" fill="none" stroke="#BFD9E8" stroke-width="10" opacity=".7"/>
            <circle cx="228" cy="212" r="34" fill="#DDF0DF"/>
            <circle cx="70" cy="300" r="26" fill="#E5F2E3"/>
            <path d="M0 0 H320 V620 H0 Z" fill="url(#fade)" opacity=".05"/>
          </svg>
          <div class="p-map-top">
            <div class="p-map-search">${icon('search')} Search this area</div>
            <button type="button" class="p-map-btn" aria-label="Map filters">${icon('tune')}</button>
          </div>
          ${[
            ['cdh', 57, 34, 'local_hospital'],
            ['duay', 39, 47, 'local_hospital'],
            ['cho', 51, 61, 'health_and_safety'],
            ['santiago', 68, 54, 'pregnant_woman'],
            ['rhu', 22, 71, 'health_and_safety'],
          ].map(([id, x, y, ic]) => `
            <button type="button" class="p-map-pin ${selected.id === id ? 'is-selected' : ''}" style="left:${x}%;top:${y}%" data-action="select-facility" data-id="${id}" data-cursor="map-pin-${id}" aria-label="${facility(id).name}">
              ${icon(ic)}
            </button>`).join('')}
          <div class="p-map-controls">
            <button type="button" class="p-map-btn" aria-label="Recenter map">${icon('my_location')}</button>
            <button type="button" class="p-map-btn" aria-label="Map layers">${icon('layers')}</button>
          </div>
          <div class="p-map-card pop-in">
            <div class="p-card">
              <span class="p-card-icon">${icon('local_hospital')}</span>
              <span class="p-card-body">
                <span class="p-card-title">${selected.name}</span>
                <span class="p-card-sub">${selected.type} · ${selected.distance} · ${selected.drive}</span>
                <span class="p-card-meta">${pill(selected.er, selected.erTone === 'green' ? 'green' : 'amber', 'schedule')} ${pill('Verified', 'lime', 'verified')}</span>
              </span>
              <button type="button" class="p-round-btn" data-action="open-route" data-id="${selected.id}" data-cursor="map-directions" aria-label="Directions">${icon('directions')}</button>
            </div>
          </div>
        </div>
        ${sosButton()}
        ${nav('map')}`;
    },

    assistance(state) {
      const q = (state.query || '').toLowerCase();
      const list = d.programmes.filter((p) => p.publication === 'Published' && (!q || `${p.name} ${p.agency} ${p.category}`.toLowerCase().includes(q)));
      return `
        ${statusBar()}
        <div class="p-scroll screen-enter">
          <header class="p-header">
            <div>
              <div class="p-eyebrow">${d.city}</div>
              <h1 class="p-title">Assistance</h1>
              <p class="p-sub">Official programmes, with the source attached.</p>
            </div>
            <span class="p-avatar">${icon('volunteer_activism')}</span>
          </header>
          <label class="p-search">
            ${icon('search')}
            <input type="search" value="${state.query || ''}" placeholder="Search programme or agency…" data-action="assistance-search" aria-label="Search assistance">
            <span class="p-search-filter">${icon('tune')}</span>
          </label>
          <div class="p-filters">
            <button type="button" class="p-chip is-active">All</button>
            <button type="button" class="p-chip">Medical bills</button>
            <button type="button" class="p-chip">Financial aid</button>
            <button type="button" class="p-chip">Dialysis</button>
          </div>
          <section class="p-section">
            <div class="p-section-head">
              <h2 class="p-section-title">${list.length} published programmes</h2>
              <span class="p-link">Updated ${icon('schedule')}</span>
            </div>
            ${list.map(assistanceCard).join('') || `<div class="p-info-card"><p class="p-card-sub">No programme matches that search.</p></div>`}
          </section>
          <div class="p-disclaimer">${icon('info')} A published programme is not an approval. Eligibility and amounts are assessed by the issuing agency.</div>
        </div>
        ${sosButton()}
        ${nav('assistance')}`;
    },

    programme(state) {
      const p = programme(state.selectedProgramme || 'malasakit');
      return `
        ${statusBar()}
        <div class="p-scroll screen-enter">
          <div style="display:flex;align-items:center;justify-content:space-between;padding:8px 0 12px">
            <button type="button" class="p-round-btn" data-nav="citizen" data-screen="assistance" aria-label="Back">${icon('arrow_back')}</button>
            <span class="p-eyebrow">Assistance detail</span>
            <button type="button" class="p-round-btn" aria-label="Share">${icon('ios_share')}</button>
          </div>
          <div class="p-section-head" style="margin-top:0">
            <div>
              <div class="p-eyebrow">${p.agency}</div>
              <h1 class="p-detail-title" style="margin-top:5px">${p.name}</h1>
            </div>
          </div>
          <div class="p-card-meta" style="margin-top:8px">
            ${pill(p.category, p.categoryTone, 'sell')}
            ${p.verification === 'Verified' ? pill('Verified', 'lime', 'verified') : pill(p.verification, 'amber', 'pending')}
            ${pill(p.deadline ? `Deadline ${p.deadline}` : d.labels.noDeadline, p.deadline ? 'amber' : 'gray', 'event')}
          </div>
          <div class="p-info-card">
            <div class="p-info-title">Benefit</div>
            <p class="p-service-note" style="font-size:8.5px;line-height:1.55;margin-top:4px">${p.benefit}</p>
          </div>
          <div class="p-info-card">
            <div class="p-info-title">Who can apply</div>
            <p class="p-service-note" style="font-size:8.5px;line-height:1.55;margin-top:4px">${p.eligibility}</p>
          </div>
          <div class="p-info-card">
            <div class="p-info-title">Requirements</div>
            ${p.requirements.map((r) => `<div class="p-service-row"><span class="p-service-name">${r}</span>${icon('check_circle', 'muted')}</div>`).join('')}
          </div>
          <div class="p-info-card">
            <div class="p-info-title">Coverage</div>
            <p class="p-service-note" style="font-size:8.5px;line-height:1.55;margin-top:4px">${p.coverage}</p>
            <div class="p-service-row"><span class="p-service-name">Application</span><span class="p-service-note">${p.contact}</span></div>
            <div class="p-service-row"><span class="p-service-name">Last verified</span><span class="p-service-note">${p.verified}</span></div>
          </div>
          <div class="p-info-card">
            <div class="p-info-title">Official source</div>
            <div class="p-source-row">${icon('link')}<span><b>${p.source}</b><small>${p.sourceUrl} · retrieved ${p.verified}</small></span></div>
          </div>
          <div class="p-disclaimer">${icon('info')} Publication does not guarantee approval. The issuing agency assesses eligibility, amount, and deadline.</div>
          <button type="button" class="p-911" style="background:var(--forest);margin-top:12px" data-action="open-source">${icon('open_in_new')} Open official source</button>
        </div>
        ${sosButton()}
        ${nav('assistance')}`;
    },

    you(state) {
      return `
        ${statusBar()}
        <div class="p-scroll screen-enter">
          <div class="p-profile-head">
            <span class="p-profile-avatar">JD</span>
            <div>
              <div class="p-profile-name">Juan Dela Cruz</div>
              <div class="p-profile-sub">Cabadbaran City · saved on this device</div>
              <div class="p-card-meta" style="margin-top:5px">${pill('Offline ready', 'green', 'cloud_done')} ${pill('No account needed', 'gray', 'lock')}</div>
            </div>
          </div>
          <div class="p-stats">
            <div class="p-stat"><b>4</b><span>Saved</span></div>
            <div class="p-stat"><b>3</b><span>Alerts</span></div>
            <div class="p-stat"><b>1.2k</b><span>Records</span></div>
          </div>
          <div class="p-menu">
            <button type="button" class="p-menu-row" data-nav="citizen" data-screen="saved" data-cursor="you-saved">${icon('bookmark')}<b>Saved</b><small>4 items</small>${icon('chevron_right', 'p-chevron')}</button>
            <button type="button" class="p-menu-row" data-nav="citizen" data-screen="alerts">${icon('notifications')}<b>Alerts</b><small>3 updates</small>${icon('chevron_right', 'p-chevron')}</button>
            <button type="button" class="p-menu-row">${icon('cloud_download')}<b>Offline &amp; privacy</b><small>On</small>${icon('chevron_right', 'p-chevron')}</button>
            <button type="button" class="p-menu-row">${icon('palette')}<b>Appearance</b><small>System</small>${icon('chevron_right', 'p-chevron')}</button>
            <button type="button" class="p-menu-row">${icon('help')}<b>Help &amp; about</b><small>v1.0</small>${icon('chevron_right', 'p-chevron')}</button>
          </div>
          <div class="p-disclaimer" style="margin-top:12px">${icon('lock')} Profile and saved items live on this device. There is no citizen account, and no location is shared without asking.</div>
        </div>
        ${sosButton()}
        ${nav('you')}`;
    },

    saved(state) {
      return `
        ${statusBar()}
        <div class="p-scroll screen-enter">
          <div style="display:flex;align-items:center;justify-content:space-between;padding:8px 0 12px">
            <button type="button" class="p-round-btn" data-nav="citizen" data-screen="you" aria-label="Back">${icon('arrow_back')}</button>
            <span class="p-eyebrow">Saved</span>
            <span style="width:30px"></span>
          </div>
          <h1 class="p-title" style="font-size:22px">Saved for later</h1>
          <div class="p-saved-tabs">
            <button type="button" class="p-chip is-active">Facilities</button>
            <button type="button" class="p-chip">Programmes</button>
            <button type="button" class="p-chip">Contacts</button>
          </div>
          ${[facility('cdh'), facility('cho'), facility('duay')].map(facilityCard).join('')}
          <div class="p-info-card" style="margin-top:10px">
            <div class="p-info-title">Saved programme</div>
            <div style="margin-top:6px">${assistanceCard(programme('malasakit'))}</div>
          </div>
        </div>
        ${sosButton()}
        ${nav('you')}`;
    },

    alerts(state) {
      return `
        ${statusBar()}
        <div class="p-scroll screen-enter">
          <div style="display:flex;align-items:center;justify-content:space-between;padding:8px 0 12px">
            <button type="button" class="p-round-btn" data-nav="citizen" data-screen="you" aria-label="Back">${icon('arrow_back')}</button>
            <span class="p-eyebrow">Alerts</span>
            <span style="width:30px"></span>
          </div>
          <h1 class="p-title" style="font-size:22px">Verified updates</h1>
          <p class="p-sub">Only records the City Health Office has published.</p>
          <div class="p-info-card" style="margin-top:12px">
            ${d.activity.map((a) => `<div class="p-alert-row"><span class="p-alert-dot"></span><span><b>${a.action} · ${a.detail.split(' · ')[0]}</b><small>${a.detail.split(' · ')[1] || ''} · ${a.when}</small></span></div>`).join('')}
          </div>
        </div>
        ${sosButton()}
        ${nav('you')}`;
    },

    facility(state) {
      const f = facility(state.selectedFacility || 'cdh');
      return `
        ${statusBar()}
        <div class="p-scroll screen-enter">
          <div class="p-detail-hero">
            <div class="p-detail-top">
              <button type="button" class="p-round-btn" data-nav="citizen" data-screen="care" aria-label="Back">${icon('arrow_back')}</button>
              <div style="display:flex;gap:6px">
                <button type="button" class="p-round-btn" aria-label="Save">${icon('bookmark')}</button>
                <button type="button" class="p-round-btn" aria-label="Share">${icon('ios_share')}</button>
              </div>
            </div>
            <span class="p-detail-pin">${icon('local_hospital')}</span>
          </div>
          <div class="p-detail-body">
            <div class="p-card-meta">${pill(f.verification === 'Verified' ? 'LGU verified' : f.verification, f.verification === 'Verified' ? 'lime' : 'amber', 'verified')} ${pill(f.publication, f.publication === 'Published' ? 'green' : 'amber', 'public')}</div>
            <h1 class="p-detail-title" style="margin-top:6px">${f.name}</h1>
            <div class="p-detail-meta"><span>${f.type} · ${f.ownership}</span><span>${f.address}</span><span>${f.distance} · ${f.drive}</span></div>
            <div class="p-quick-actions">
              <button type="button" class="p-quick primary" data-action="open-route" data-id="${f.id}" data-cursor="directions">${icon('directions')} Directions</button>
              <button type="button" class="p-quick" data-action="call" data-cursor="call">${icon('call')} Call</button>
              <button type="button" class="p-quick" data-action="save">${icon('bookmark')} Save</button>
            </div>
            <div class="p-info-card">
              <div class="p-info-head"><div class="p-info-title">Emergency &amp; hours</div>${pill(f.er, f.erTone === 'green' ? 'green' : f.erTone === 'amber' ? 'amber' : 'gray', 'schedule')}</div>
              <p class="p-service-note" style="font-size:8px;line-height:1.5;margin-top:5px">Last verified ${f.verified} by the City Health Office.</p>
            </div>
            <div class="p-info-card">
              <div class="p-info-head"><div class="p-info-title">Services</div><span class="p-link">Source ${icon('open_in_new')}</span></div>
              ${f.services.map((s) => `<div class="p-service-row"><span><span class="p-service-name">${s.name}</span><span class="p-service-note">${s.status}</span></span>${pill(s.status.includes('24/7') ? 'Open' : s.tone === 'amber' ? 'Limited' : 'Listed', s.tone === 'green' ? 'green' : s.tone === 'amber' ? 'amber' : 'gray')}</div>`).join('')}
            </div>
            <div class="p-info-card">
              <div class="p-info-title">Contact &amp; entrance</div>
              <div class="p-service-row"><span><span class="p-service-name">${f.phone || d.labels.notPublished}</span><span class="p-service-note">${f.phoneLabel}</span></span>${f.phone ? icon('call', 'muted') : ''}</div>
              <p class="p-service-note" style="font-size:8px;line-height:1.5;margin-top:5px">${f.entrance}</p>
            </div>
            <div class="p-info-card">
              <div class="p-info-title">Sources</div>
              <div class="p-source-row">${icon('link')}<span><b>${f.source}</b><small>${f.sourceUrl} · retrieved ${f.verified}</small></span></div>
            </div>
            <div class="p-disclaimer">${icon('info')} Publication does not guarantee admission, treatment, or service availability. Call ahead when you can.</div>
          </div>
        </div>
        ${sosButton()}`;
    },

    route(state) {
      const f = facility(state.selectedFacility || 'cdh');
      return `
        ${statusBar()}
        <div class="p-scroll screen-enter">
          <div class="p-route-map">
            <svg viewBox="0 0 320 218" preserveAspectRatio="none" aria-hidden="true">
              <rect width="320" height="218" fill="#E8EFE8"/>
              <path d="M-10 160 C60 150 90 100 150 104 S250 150 330 120" fill="none" stroke="#FFFFFF" stroke-width="20" opacity=".9"/>
              <path d="M30 -10 C50 60 70 120 60 228" fill="none" stroke="#FFFFFF" stroke-width="14" opacity=".7"/>
              <path d="M250 -10 C230 60 250 130 240 228" fill="none" stroke="#FFFFFF" stroke-width="12" opacity=".7"/>
              <path d="M46 178 C80 150 112 120 154 108 S222 112 262 92" fill="none" stroke="#0A6B3D" stroke-width="5" stroke-linecap="round" stroke-dasharray="1 10"/>
              <circle cx="46" cy="178" r="7" fill="#0A6B3D" stroke="white" stroke-width="3"/>
              <circle cx="262" cy="92" r="7" fill="#C7F26A" stroke="white" stroke-width="3"/>
            </svg>
            <button type="button" class="p-round-btn" style="position:absolute;left:12px;top:12px" data-action="back-facility" aria-label="Back">${icon('arrow_back')}</button>
          </div>
          <div style="padding-top:12px">
            <div class="p-card-meta">${pill('1.2 km', 'green', 'near_me')} ${pill('6 min drive', 'gray', 'directions_car')} ${pill('Entrance route', 'lime', 'flag')}</div>
            <h1 class="p-detail-title" style="margin-top:6px">To the entrance</h1>
            <p class="p-sub">${f.name} · ${f.address}</p>
            <div class="p-route-steps">
              <div class="p-route-step">${icon('north')}<span><b>Head north on Rizal Street</b><small>450 m · continue past the plaza</small></span></div>
              <div class="p-route-step">${icon('turn_right')}<span><b>Turn right at the north gate</b><small>220 m · follow the green canopy</small></span></div>
              <div class="p-route-step">${icon('local_parking')}<span><b>Park at the ER drop-off</b><small>Use the short-stay bay, not the main lot</small></span></div>
              <div class="p-route-step">${icon('emergency')}<span><b>Enter the emergency door</b><small>${f.entrance}</small></span></div>
            </div>
            <div class="p-disclaimer">${icon('info')} Route is illustrative. Follow traffic signs and the dispatcher.</div>
            <button type="button" class="p-911" style="background:var(--emerald);margin-top:12px" data-action="start-route">${icon('navigation')} Start route</button>
          </div>
        </div>
        ${sosButton()}`;
    },

    sos(state) {
      const er = facility('cdh');
      return `
        <div class="p-sos-screen screen-enter">
          ${statusBar()}
          <div class="p-scroll" style="padding-bottom:20px">
            <div class="p-sos-head">
              <div style="display:flex;align-items:center;justify-content:space-between">
                <button type="button" class="p-round-btn" data-nav="citizen" data-screen="care" aria-label="Close SOS">${icon('close')}</button>
                <span class="p-guide-pill" style="background:var(--red-soft);color:var(--red)">${icon('warning')} Emergency</span>
                <span style="width:30px"></span>
              </div>
              <div class="p-sos-hero">
                <div class="p-sos-kicker">Call first</div>
                <h1 class="p-sos-title">Emergency?<br>Call 911.</h1>
                <p class="p-sos-copy">EmergenC does not receive the call, dispatch anyone, or track a response. Call 911, then use the guidance below.</p>
                <button type="button" class="p-911" data-action="call-911" data-cursor="call-911">${icon('call')} Call 911 now</button>
                <div class="p-sos-note">Opens your phone dialer after confirmation.</div>
              </div>
            </div>
            <div class="p-info-card">
              <div class="p-info-head"><div class="p-info-title">Nearest published ER</div>${pill(er.distance, 'green', 'near_me')}</div>
              <div class="p-card" style="margin-top:6px;border:0;padding:0;box-shadow:none">
                <span class="p-card-icon red">${icon('local_hospital')}</span>
                <span class="p-card-body"><span class="p-card-title">${er.name}</span><span class="p-card-sub">${er.er} · ${er.address}</span></span>
                <button type="button" class="p-round-btn" data-action="open-route" data-id="${er.id}" aria-label="Directions">${icon('directions')}</button>
              </div>
            </div>
            <div class="p-section">
              <div class="p-section-head"><h2 class="p-section-title">Guided first aid</h2><span class="p-link">Offline ${icon('cloud_done')}</span></div>
              <div class="p-guidance-grid">
                ${d.guidance.map((g) => `<button type="button" class="p-guidance-tile" data-action="open-guidance" data-id="${g.id}" data-cursor="guidance-${g.id}"><span class="material-icons">${g.icon}</span><span><b>${g.title}</b><small>${g.sub}</small></span></button>`).join('')}
              </div>
            </div>
            <div class="p-info-card">
              <div class="p-info-head"><div class="p-info-title">Approved video</div>${pill('Offline ready', 'gray', 'download')}</div>
              <p class="p-service-note" style="font-size:8px;line-height:1.5;margin-top:5px">No approved offline video published yet. Written guidance works without internet.</p>
            </div>
          </div>
        </div>`;
    },

    guidance(state) {
      const isCpr = (state.guidanceId || 'cpr') === 'cpr';
      const c = d.cpr;
      const g = guidance(state.guidanceId || 'cpr');
      return `
        ${statusBar()}
        <div class="p-scroll screen-enter">
          <div style="display:flex;align-items:center;justify-content:space-between;padding:8px 0 6px">
            <button type="button" class="p-round-btn" data-action="back-sos" aria-label="Back to SOS">${icon('arrow_back')}</button>
            <span class="p-eyebrow">${isCpr ? 'CPR guidance' : 'First aid'}</span>
            <button type="button" class="p-round-btn" data-action="call-911" aria-label="Call 911">${icon('call')}</button>
          </div>
          <div class="p-guide-head">
            <span class="p-guide-pill">${icon('verified')} ${isCpr ? c.review : 'Reviewed'} · ${isCpr ? c.version : '1.0'}</span>
            <h1 class="p-guide-title">${isCpr ? c.title : g.title}</h1>
            <p class="p-guide-sub">${isCpr ? 'Adult, child, infant, and AED. Call 911 first.' : g.sub + '. Call 911 first.'}</p>
          </div>
          ${isCpr ? `
            <div class="p-age-grid">
              ${c.ages.map((a) => `<div class="p-age-card"><b>${a.name}</b><span>${a.detail}</span></div>`).join('')}
            </div>
          ` : ''}
          ${isCpr ? c.sections.map((s) => `
            <div class="p-guide-section">
              <span class="p-guide-letter">${s.letter}</span>
              <div class="p-guide-body"><h3>${s.title}</h3><p>${s.body}</p></div>
            </div>`).join('') : `
            <div class="p-guide-section"><span class="p-guide-letter">A</span><div class="p-guide-body"><h3>Recognize the emergency</h3><p>Look for the signs described by the City Health Office and call 911 if the person is in danger.</p></div></div>
            <div class="p-guide-section"><span class="p-guide-letter">B</span><div class="p-guide-body"><h3>What to do</h3><p>Keep the person safe, stay with them, and follow the dispatcher's instructions.</p></div></div>
            <div class="p-guide-section"><span class="p-guide-letter">C</span><div class="p-guide-body"><h3>What NOT to do</h3><p>Do not give food or drink to an unresponsive person. Do not move them unless they are in immediate danger.</p></div></div>
            <div class="p-guide-section"><span class="p-guide-letter">D</span><div class="p-guide-body"><h3>What to tell responders</h3><p>Your exact location, landmark, floor or room, and what you observe.</p></div></div>
            <div class="p-guide-section"><span class="p-guide-letter">E</span><div class="p-guide-body"><h3>Visual demonstration</h3><p>No approved visual is published yet. This is a text cue, not a demonstration.</p></div></div>
            <div class="p-guide-section"><span class="p-guide-letter">F</span><div class="p-guide-body"><h3>Emergency call shortcut</h3><p>Call 911 now. EmergenC does not dispatch or track.</p></div></div>`}
          <button type="button" class="p-911" style="background:var(--red);margin-top:12px" data-action="call-911" data-cursor="guide-call">${icon('call')} Call 911 now</button>
          <div class="p-info-card">
            <div class="p-info-title">Sources</div>
            <div class="p-source-row">${icon('link')}<span><b>Philippine Red Cross</b><small>First aid guidance · retrieved 2026-11-30</small></span></div>
            <div class="p-source-row">${icon('link')}<span><b>DOH Philippines</b><small>Emergency care guidance · retrieved 2026-11-30</small></span></div>
            <div class="p-source-row">${icon('link')}<span><b>ILCOR / American Red Cross</b><small>CPR and AED guidance · retrieved 2026-11-30</small></span></div>
          </div>
          <div class="p-disclaimer">${icon('info')} Reviewed by the City Health Officer. This is not a substitute for practical training.</div>
        </div>`;
    },
  };

  const lguRail = (state, active) => `
    <aside class="lgu-rail">
      <div class="lgu-brand">
        <img src="../assets/brand/emergenc_app_icon.svg" alt="">
        <div><strong>EmergenC</strong><small>For LGUs</small></div>
      </div>
      <div class="lgu-city"><b>${d.city}</b><span>City Health Office</span></div>
      <nav class="lgu-nav" aria-label="LGU">
        <button type="button" class="lgu-nav-item ${active === 'facilities' ? 'is-active' : ''}" data-lgu-nav="facilities" data-cursor="lgu-nav-facilities">${icon('local_hospital')} Facilities</button>
        <button type="button" class="lgu-nav-item ${active === 'assistance' ? 'is-active' : ''}" data-lgu-nav="assistance" data-cursor="lgu-nav-assistance">${icon('volunteer_activism')} Assistance</button>
        <button type="button" class="lgu-nav-item ${active === 'settings' ? 'is-active' : ''}" data-lgu-nav="settings" data-cursor="lgu-nav-settings">${icon('tune')} Settings</button>
      </nav>
      <div class="lgu-status"><b>${icon('cloud_done')} Connected to Supabase</b><span>Hosted project · last sync 2m ago</span></div>
      <div class="lgu-user"><span class="lgu-avatar">MS</span><div><b>Dr. Maria Santos</b><span>City Health Officer</span></div></div>
    </aside>`;

  const lguShell = (state, active, title, crumb, sub, actions, content) => `
    <div class="lgu screen-enter">
      ${lguRail(state, active)}
      <main class="lgu-main">
        <div class="lgu-top">
          <div>
            <div class="lgu-breadcrumb">${crumb}</div>
            <h1 class="lgu-title">${title}</h1>
            <div class="lgu-sub">${sub}</div>
          </div>
          <div class="lgu-actions">${actions || ''}</div>
        </div>
        <div class="lgu-content">${content}</div>
      </main>
    </div>`;

  const lgu = {
    login(state) {
      return `
        <div class="lgu-login screen-enter">
          <div class="lgu-login-hero">
            <div class="lgu-login-brand"><img src="../assets/brand/emergenc_app_icon.svg" alt=""><div><b>EmergenC</b><span>For LGUs</span></div></div>
            <div>
              <h2>Verified information starts here.</h2>
              <p>The City Health Office discovers, verifies, and publishes healthcare facilities and assistance programmes. Facility operators keep their own operational information current.</p>
              <div class="lgu-pill-row"><span class="pill pill-lime">${icon('cloud_done')} Hosted Supabase session</span><span class="pill pill-gray">${icon('block')} No dispatch or case management</span></div>
            </div>
          </div>
          <div class="lgu-login-card">
            <h3>LGU sign in</h3>
            <p>Use your City Health Office email and password.</p>
            <div class="lgu-field-input"><label>Email</label><input type="email" value="cho@cabadbaran.gov.ph" data-cursor="lgu-email" aria-label="Email"></div>
            <div class="lgu-field-input"><label>Password</label><input type="password" value="••••••••••" data-cursor="lgu-password" aria-label="Password"></div>
            <button type="button" class="lgu-signin" data-action="lgu-sign-in" data-cursor="lgu-signin">${icon('login')} Sign in</button>
            <button type="button" class="lgu-demo-link" data-action="lgu-sign-in">Continue to demo workspace</button>
          </div>
        </div>`;
    },

    facilities(state) {
      const rows = d.facilities;
      return lguShell(
        state,
        'facilities',
        'Facilities',
        'LGU / Facilities',
        `${rows.filter((f) => f.publication === 'Published').length} published · ${rows.filter((f) => f.verification === 'Needs review').length} need review · ${d.city}`,
        `<button type="button" class="lgu-btn" data-action="duplicates">${icon('merge')} Duplicates</button><button type="button" class="lgu-btn primary" data-action="add-facility">${icon('add')} Add facility</button>`,
        `
          <div class="lgu-metrics">
            <div class="lgu-metric"><span>Facilities</span><b>${rows.length}</b><small>+2 this month</small></div>
            <div class="lgu-metric"><span>Published</span><b>${rows.filter((f) => f.publication === 'Published').length}</b><small>Live on citizen app</small></div>
            <div class="lgu-metric"><span>Needs review</span><b>${rows.filter((f) => f.verification === 'Needs review').length}</b><small>Action needed</small></div>
            <div class="lgu-metric"><span>Freshness</span><b>96%</b><small>Within TTL</small></div>
          </div>
          <button type="button" class="lgu-deepsearch-banner" data-action="open-deepsearch" data-cursor="lgu-deepsearch">
            <span class="ds-icon">${icon('travel_explore')}</span>
            <span><b>Facility DeepSearch</b><small>Find candidates on the web, then verify them yourself.</small></span>
            <span class="lgu-btn lime">${icon('search')} Search</span>
          </button>
          <div class="lgu-toolbar">
            <label class="lgu-search">${icon('search')}<input type="search" placeholder="Search name, address, or service…" data-action="lgu-search" aria-label="Search facilities"></label>
            <button type="button" class="lgu-filter">${icon('expand_more')} All types</button>
            <button type="button" class="lgu-filter">${icon('expand_more')} All ownership</button>
            <button type="button" class="lgu-filter">${icon('expand_more')} All verification</button>
            <button type="button" class="lgu-filter">${icon('expand_more')} All publication</button>
          </div>
          <div class="lgu-table">
            <div class="lgu-table-head"><span>Facility</span><span>Type</span><span>Verification</span><span>Publication</span><span>Last verified</span></div>
            ${rows.map((f) => `
              <button type="button" class="lgu-table-row ${state.selectedFacility === f.id ? 'is-selected' : ''}" data-action="open-lgu-facility" data-id="${f.id}" data-cursor="lgu-facility-${f.id}">
                <span class="lgu-name"><span class="lgu-name-icon">${icon(f.type.includes('hospital') ? 'local_hospital' : f.type.includes('Birthing') ? 'pregnant_woman' : 'health_and_safety')}</span><span><b>${f.name}</b><span>${f.address}</span></span></span>
                <span>${f.type}</span>
                <span>${lguStatus(f.verification, f.verification === 'Verified' ? 'green' : 'amber')}</span>
                <span>${lguStatus(f.publication, f.publication === 'Published' ? 'green' : f.publication === 'Needs review' ? 'amber' : 'gray')}</span>
                <span class="tnum">${f.verified}</span>
              </button>`).join('')}
          </div>
          <div class="lgu-card" style="margin-top:9px">
            <div class="lgu-card-head"><div><div class="lgu-card-title">Review queue</div><div class="lgu-card-sub">Records that need an officer before they can publish.</div></div><span class="lgu-status-pill amber">2 items</span></div>
            <div class="lgu-review">
              <button type="button" class="lgu-review-item" data-action="open-lgu-facility" data-id="cmc">${icon('pending')}<b>Cabadbaran Medical Center · conflicting entrance notes</b><span>Review</span></button>
              <button type="button" class="lgu-review-item" data-action="duplicates">${icon('merge')}<b>Possible duplicate · CDH and CDH (CDH)</b><span>Merge</span></button>
            </div>
          </div>`);
    },

    facility(state) {
      const f = facility(state.selectedFacility || 'cmc');
      return lguShell(
        state,
        'facilities',
        f.name,
        'LGU / Facilities / Record',
        `${f.type} · ${f.address}`,
        `<button type="button" class="lgu-btn" data-lgu-nav="facilities">${icon('arrow_back')} Back</button><button type="button" class="lgu-btn" data-action="approve-facility" data-cursor="lgu-approve">${icon('verified')} Approve</button><button type="button" class="lgu-btn primary" data-action="publish-facility" data-cursor="lgu-publish">${icon('public')} Publish</button>`,
        `
          <div class="lgu-card">
            <div class="lgu-card-head">
              <div style="display:flex;align-items:center;gap:6px">${lguStatus(f.verification, f.verification === 'Verified' ? 'green' : 'amber')}${lguStatus(f.publication, f.publication === 'Published' ? 'green' : 'amber')}<span class="lgu-status-pill gray">Last verified ${f.verified}</span></div>
              <span class="lgu-card-sub">Edited by ${d.officer.name}</span>
            </div>
            <div class="lgu-tabs"><button type="button" class="lgu-tab is-active">Overview</button><button type="button" class="lgu-tab">Services</button><button type="button" class="lgu-tab">Sources</button><button type="button" class="lgu-tab">History</button></div>
            <div class="lgu-detail-grid">
              <div class="lgu-field"><div class="lgu-label">Official name</div><div class="lgu-value">${f.name}</div></div>
              <div class="lgu-field"><div class="lgu-label">Facility type</div><div class="lgu-value">${f.type}</div></div>
              <div class="lgu-field"><div class="lgu-label">Ownership</div><div class="lgu-value">${f.ownership}</div></div>
              <div class="lgu-field"><div class="lgu-label">Address</div><div class="lgu-value">${f.address}</div></div>
              <div class="lgu-field"><div class="lgu-label">Emergency availability</div><div class="lgu-value">${f.er}</div></div>
              <div class="lgu-field"><div class="lgu-label">Contact</div><div class="lgu-value">${f.phone || d.labels.notPublished}</div></div>
              <div class="lgu-field"><div class="lgu-label">Entrance note</div><div class="lgu-value">${f.entrance}</div></div>
              <div class="lgu-field"><div class="lgu-label">Published snapshot</div><div class="lgu-value">${f.publication === 'Published' ? `Approved ${f.verified} · visible to citizens` : 'Last approved version stays public while edits are re-verified.'}</div></div>
            </div>
          </div>
          <div class="lgu-detail-grid">
            <div class="lgu-card">
              <div class="lgu-card-title">Sources</div>
              <div class="lgu-source">${icon('verified')}<span><b>${f.source}</b><span>${f.sourceUrl} · retrieved ${f.verified} · reliability: official</span></span></div>
              <div class="lgu-source">${icon('link')}<span><b>Facility submission</b><span>Operator update · hours and entrance note</span></span></div>
              <div class="lgu-source">${icon('travel_explore')}<span><b>DeepSearch candidate</b><span>Provider: OpenCode Go · model deepseek-v4.1-flash</span></span></div>
            </div>
            <div class="lgu-card">
              <div class="lgu-card-title">History</div>
              <div class="lgu-timeline">
                ${d.activity.slice(0, 4).map((a) => `<div class="lgu-timeline-item"><span class="lgu-timeline-dot"></span><div><b>${a.action}</b><span>${a.detail} · ${a.when}</span></div></div>`).join('')}
              </div>
            </div>
          </div>`);
    },

    deepsearch(state) {
      const running = state.deepState === 'running';
      const imported = state.deepState === 'imported';
      return lguShell(
        state,
        'facilities',
        'Facility DeepSearch',
        'LGU / Facilities / DeepSearch',
        'Find candidates on the web. Nothing is saved or published until an officer reviews it.',
        `<button type="button" class="lgu-btn" data-lgu-nav="facilities">${icon('arrow_back')} Back to facilities</button><span class="lgu-status-pill green">${icon('cloud_done')} OpenCode Go</span>`,
        `
          <div class="lgu-deep">
            <div class="lgu-deep-form">
              <h3>What are you looking for?</h3>
              <p>Use a facility name, a service, or a barangay. The extractor leaves unknown fields empty; it never invents contacts or coordinates.</p>
              <div class="lgu-deep-query"><label>Query</label><input type="search" value="${state.deepQuery || ''}" placeholder="e.g. Cabadbaran Medical Center" data-action="deep-query" data-cursor="lgu-query" aria-label="DeepSearch query"></div>
              <div class="lgu-deep-query"><label>Location</label><input type="text" value="Cabadbaran City" aria-label="DeepSearch location"></div>
              <button type="button" class="lgu-deep-run" data-action="deep-search" data-cursor="lgu-search">${icon('travel_explore')} ${running ? 'Searching…' : 'Search the web'}</button>
              ${running ? `<div class="lgu-progress"><span></span></div><div class="lgu-card-sub" style="margin-top:5px">Searching, extracting, checking sources…</div>` : ''}
              <div class="lgu-card-sub" style="margin-top:8px">Provider: Tavily search · OpenCode Go extraction · candidates only</div>
            </div>
            <div>
              <div class="lgu-card-head" style="margin-bottom:5px"><div><div class="lgu-card-title">Candidates</div><div class="lgu-card-sub">${imported ? '1 imported as a draft. It still needs verification.' : running ? 'Waiting for the extractor…' : '2 candidates from 6 sources'}</div></div>${imported ? lguStatus('Imported', 'green') : lguStatus('Unpublished', 'amber')}</div>
              ${imported ? `
                <div class="lgu-card" style="border-color:#BFE3CC;background:#F4FBF6">
                  <div class="lgu-card-head"><div style="display:flex;align-items:center;gap:6px"><span class="lgu-name-icon">${icon('check')}</span><div><div class="lgu-card-title">Cabadbaran Medical Center</div><div class="lgu-card-sub">Draft created · verification pending</div></div></div><span class="lgu-status-pill green">Imported</span></div>
                  <div class="lgu-candidate-meta">${lguStatus('Needs review', 'amber')}${lguStatus('Unpublished', 'gray')}${lguStatus('2 missing fields', 'amber')}</div>
                  <div class="lgu-candidate-actions"><button type="button" class="lgu-btn primary" data-action="open-lgu-facility" data-id="cmc">${icon('edit')} Review draft</button></div>
                </div>` : (running ? `
                  <div class="lgu-card"><div class="lgu-empty">${icon('travel_explore')}<b>Reading the web</b><span>Tavily is searching; OpenCode Go is extracting structured fields.</span></div></div>
                ` : d.deepCandidates.map((c) => `
                  <div class="lgu-candidate" data-cursor="lgu-candidate-${c.id}">
                    <div class="lgu-candidate-top"><div><b>${c.name}</b><small>${c.type} · ${c.address}</small></div><span class="lgu-source-chip">${icon('link')} ${c.confidence}</span></div>
                    <div class="lgu-candidate-meta">${lguStatus(c.sourceType, 'gray')}${c.missing.length ? lguStatus(`${c.missing.length} missing`, 'amber') : ''}${c.conflicts.length ? lguStatus('Conflict', 'red') : ''}</div>
                    <div class="lgu-card-sub" style="margin-top:4px">Source: ${c.source} · ${c.missing.length ? `Missing: ${c.missing.join(', ')}` : 'Fields complete'}</div>
                    <div class="lgu-candidate-actions">
                      <button type="button" class="lgu-btn primary" data-action="import-candidate" data-id="${c.id}" data-cursor="lgu-import">${icon('add')} Import as draft</button>
                      <button type="button" class="lgu-btn">${icon('open_in_new')} Source</button>
                    </div>
                  </div>`).join(''))}
            </div>
          </div>
          <div class="lgu-card" style="margin-top:9px">
            <div class="lgu-card-head"><div><div class="lgu-card-title">Review guardrails</div><div class="lgu-card-sub">What the extractor will never do.</div></div></div>
            <div class="lgu-detail-grid">
              <div class="lgu-field"><div class="lgu-label">Never invents</div><div class="lgu-value">Contacts, coordinates, amounts, deadlines, eligibility, services.</div></div>
              <div class="lgu-field"><div class="lgu-label">Always returns</div><div class="lgu-value">Sources, missing fields, conflicts, and a draft status.</div></div>
            </div>
          </div>`);
    },

    assistance(state) {
      const rows = d.programmes;
      return lguShell(
        state,
        'assistance',
        'Assistance',
        'LGU / Assistance',
        `${rows.filter((p) => p.publication === 'Published').length} published · ${rows.filter((p) => p.publication === 'Needs review').length} need review · ${d.city}`,
        `<button type="button" class="lgu-btn" data-action="open-assistance-search">${icon('travel_explore')} DeepSearch</button><button type="button" class="lgu-btn primary" data-action="add-programme">${icon('add')} Add programme</button>`,
        `
          <div class="lgu-metrics">
            <div class="lgu-metric"><span>Programmes</span><b>${rows.length}</b><small>+1 this month</small></div>
            <div class="lgu-metric"><span>Published</span><b>${rows.filter((p) => p.publication === 'Published').length}</b><small>Live on citizen app</small></div>
            <div class="lgu-metric"><span>Expiring soon</span><b>1</b><small>Within 30 days</small></div>
            <div class="lgu-metric"><span>Freshness</span><b>94%</b><small>Within TTL</small></div>
          </div>
          <button type="button" class="lgu-deepsearch-banner" data-action="open-assistance-search" data-cursor="lgu-assistance-deepsearch">
            <span class="ds-icon">${icon('travel_explore')}</span>
            <span><b>Assistance DeepSearch</b><small>Find programmes on official sites, then verify eligibility and deadlines.</small></span>
            <span class="lgu-btn lime">${icon('search')} Search</span>
          </button>
          <div class="lgu-toolbar">
            <label class="lgu-search">${icon('search')}<input type="search" placeholder="Search programme, agency, or category…" aria-label="Search assistance"></label>
            <button type="button" class="lgu-filter">${icon('expand_more')} All categories</button>
            <button type="button" class="lgu-filter">${icon('expand_more')} All publication</button>
            <button type="button" class="lgu-filter">${icon('expand_more')} All deadlines</button>
          </div>
          <div class="lgu-table">
            <div class="lgu-table-head"><span>Programme</span><span>Agency</span><span>Category</span><span>Deadline</span><span>Status</span></div>
            ${rows.map((p) => `
              <button type="button" class="lgu-table-row" data-action="open-lgu-programme" data-id="${p.id}" data-cursor="lgu-programme-${p.id}">
                <span class="lgu-name"><span class="lgu-name-icon">${icon('volunteer_activism')}</span><span><b>${p.name}</b><span>${p.benefit}</span></span></span>
                <span>${p.agency}</span>
                <span>${p.category}</span>
                <span>${p.deadline || d.labels.noDeadline}</span>
                <span>${lguStatus(p.publication, p.publication === 'Published' ? 'green' : 'amber')}</span>
              </button>`).join('')}
          </div>
          <div class="lgu-card" style="margin-top:9px">
            <div class="lgu-card-head"><div><div class="lgu-card-title">Review queue</div><div class="lgu-card-sub">Programmes that need an officer before they can publish.</div></div><span class="lgu-status-pill amber">1 item</span></div>
            <div class="lgu-review"><button type="button" class="lgu-review-item" data-action="open-lgu-programme" data-id="city-medical">${icon('pending')}<b>Cabadbaran City medical assistance · amount not published</b><span>Review</span></button></div>
          </div>`);
    },

    programme(state) {
      const p = programme(state.selectedProgramme || 'city-medical');
      return lguShell(
        state,
        'assistance',
        p.name,
        'LGU / Assistance / Programme',
        `${p.agency} · ${p.category}`,
        `<button type="button" class="lgu-btn" data-lgu-nav="assistance">${icon('arrow_back')} Back</button><button type="button" class="lgu-btn" data-action="approve-programme">${icon('verified')} Approve</button><button type="button" class="lgu-btn primary" data-action="publish-programme" data-cursor="lgu-publish-programme">${icon('public')} Publish</button>`,
        `
          <div class="lgu-card">
            <div class="lgu-card-head"><div style="display:flex;align-items:center;gap:6px">${lguStatus(p.verification, p.verification === 'Verified' ? 'green' : 'amber')}${lguStatus(p.publication, p.publication === 'Published' ? 'green' : 'amber')}<span class="lgu-status-pill gray">Last verified ${p.verified}</span></div></div>
            <div class="lgu-tabs"><button type="button" class="lgu-tab is-active">Overview</button><button type="button" class="lgu-tab">Eligibility</button><button type="button" class="lgu-tab">Sources</button><button type="button" class="lgu-tab">History</button></div>
            <div class="lgu-detail-grid">
              <div class="lgu-field"><div class="lgu-label">Programme</div><div class="lgu-value">${p.name}</div></div>
              <div class="lgu-field"><div class="lgu-label">Issuing agency</div><div class="lgu-value">${p.agency}</div></div>
              <div class="lgu-field"><div class="lgu-label">Benefit</div><div class="lgu-value">${p.benefit}</div></div>
              <div class="lgu-field"><div class="lgu-label">Deadline</div><div class="lgu-value">${p.deadline || d.labels.noDeadline}</div></div>
              <div class="lgu-field"><div class="lgu-label">Eligibility</div><div class="lgu-value">${p.eligibility}</div></div>
              <div class="lgu-field"><div class="lgu-label">Coverage</div><div class="lgu-value">${p.coverage}</div></div>
              <div class="lgu-field"><div class="lgu-label">Requirements</div><div class="lgu-value">${p.requirements.join(' · ')}</div></div>
              <div class="lgu-field"><div class="lgu-label">Contact</div><div class="lgu-value">${p.contact}</div></div>
            </div>
          </div>
          <div class="lgu-detail-grid">
            <div class="lgu-card"><div class="lgu-card-title">Sources</div><div class="lgu-source">${icon('verified')}<span><b>${p.source}</b><span>${p.sourceUrl} · retrieved ${p.verified}</span></span></div></div>
            <div class="lgu-card"><div class="lgu-card-title">Citizen-facing disclaimer</div><div class="lgu-value" style="margin-top:5px">Publication does not guarantee approval. The issuing agency assesses eligibility, amount, and deadline.</div></div>
          </div>`);
    },

    assistanceSearch(state) {
      return lguShell(
        state,
        'assistance',
        'Assistance DeepSearch',
        'LGU / Assistance / DeepSearch',
        'Find official programmes. The extractor leaves amounts and deadlines empty when the source does not state them.',
        `<button type="button" class="lgu-btn" data-lgu-nav="assistance">${icon('arrow_back')} Back to assistance</button><span class="lgu-status-pill green">${icon('cloud_done')} OpenCode Go</span>`,
        `
          <div class="lgu-deep">
            <div class="lgu-deep-form">
              <h3>What programme are you looking for?</h3>
              <p>Search official agency sites. Nothing is saved or published until an officer reviews it.</p>
              <div class="lgu-deep-query"><label>Query</label><input type="search" value="medical assistance Cabadbaran" aria-label="Assistance query"></div>
              <div class="lgu-deep-query"><label>Location</label><input type="text" value="Cabadbaran City" aria-label="Assistance location"></div>
              <button type="button" class="lgu-deep-run" data-action="assistance-deep-search">${icon('travel_explore')} Search the web</button>
              <div class="lgu-card-sub" style="margin-top:8px">Provider: Tavily search · OpenCode Go extraction · candidates only</div>
            </div>
            <div>
              <div class="lgu-card-head" style="margin-bottom:5px"><div><div class="lgu-card-title">Candidates</div><div class="lgu-card-sub">2 candidates from official sources</div></div>${lguStatus('Unpublished', 'amber')}</div>
              <div class="lgu-candidate"><div class="lgu-candidate-top"><div><b>Cabadbaran City medical assistance</b><small>City Government of Cabadbaran</small></div><span class="lgu-source-chip">${icon('link')} High</span></div><div class="lgu-candidate-meta">${lguStatus('Official government publication', 'gray')}${lguStatus('Amount missing', 'amber')}${lguStatus('Deadline published', 'green')}</div><div class="lgu-candidate-actions"><button type="button" class="lgu-btn primary" data-action="open-lgu-programme" data-id="city-medical">${icon('edit')} Review candidate</button></div></div>
              <div class="lgu-candidate"><div class="lgu-candidate-top"><div><b>DSWD AICS — Cabadbaran field office</b><small>DSWD</small></div><span class="lgu-source-chip">${icon('link')} Medium</span></div><div class="lgu-candidate-meta">${lguStatus('Official agency website', 'gray')}${lguStatus('Contact missing', 'amber')}</div><div class="lgu-candidate-actions"><button type="button" class="lgu-btn">${icon('open_in_new')} Source</button></div></div>
            </div>
          </div>`);
    },

    settings(state) {
      return lguShell(
        state,
        'settings',
        'Settings',
        'LGU / Settings',
        'Workspace identity, publication rules, freshness, and map configuration.',
        `<button type="button" class="lgu-btn primary" data-action="save-settings">${icon('save')} Save changes</button>`,
        `
          <div class="lgu-settings">
            <div class="lgu-card">
              <div class="lgu-card-title">Publication rules</div>
              <div class="lgu-setting-row"><div><b>Require a second reviewer</b><span>For records with conflicting sources</span></div><span class="lgu-toggle"></span></div>
              <div class="lgu-setting-row"><div><b>Keep last approved snapshot public</b><span>While edits are re-verified</span></div><span class="lgu-toggle"></span></div>
              <div class="lgu-setting-row"><div><b>Withdraw instead of delete</b><span>Preserve sources and history</span></div><span class="lgu-toggle"></span></div>
            </div>
            <div class="lgu-card">
              <div class="lgu-card-title">Freshness</div>
              <div class="lgu-setting-row"><div><b>Facility review TTL</b><span>Re-verify after this period</span></div><span class="lgu-status-pill gray">180 days</span></div>
              <div class="lgu-setting-row"><div><b>Assistance review TTL</b><span>Re-verify after this period</span></div><span class="lgu-status-pill gray">90 days</span></div>
              <div class="lgu-setting-row"><div><b>Expire past deadlines</b><span>Remove from the citizen view</span></div><span class="lgu-toggle"></span></div>
            </div>
            <div class="lgu-card">
              <div class="lgu-card-title">Map &amp; routing</div>
              <div class="lgu-setting-row"><div><b>Map provider</b><span>Mapbox public token</span></div><span class="lgu-status-pill green">Connected</span></div>
              <div class="lgu-setting-row"><div><b>Route to entrance</b><span>Use the entrance pin when present</span></div><span class="lgu-toggle"></span></div>
              <div class="lgu-setting-row"><div><b>Sample map label</b><span>Label illustrative maps in demo mode</span></div><span class="lgu-toggle"></span></div>
            </div>
            <div class="lgu-card">
              <div class="lgu-card-title">Workspace</div>
              <div class="lgu-setting-row"><div><b>City Health Office</b><span>${d.officer.email}</span></div><span class="lgu-status-pill green">Admin</span></div>
              <div class="lgu-setting-row"><div><b>Hosted Supabase</b><span>Project cjrabslpoylzxnivwbkf</span></div><span class="lgu-status-pill green">Connected</span></div>
              <div class="lgu-setting-row"><div><b>Offline media</b><span>Approved videos and checksums</span></div><span class="lgu-status-pill amber">0 approved</span></div>
            </div>
          </div>`);
    },

    duplicates(state) {
      return lguShell(
        state,
        'facilities',
        'Duplicate review',
        'LGU / Facilities / Duplicates',
        'Merge keeps sources and history. The surviving record becomes the published identity.',
        `<button type="button" class="lgu-btn" data-lgu-nav="facilities">${icon('arrow_back')} Back</button><button type="button" class="lgu-btn primary" data-action="merge-records" data-cursor="lgu-merge">${icon('merge')} Merge records</button>`,
        `
          <div class="lgu-card">
            <div class="lgu-card-head"><div><div class="lgu-card-title">Possible duplicate</div><div class="lgu-card-sub">Normalized name, address, and coordinates match.</div></div><span class="lgu-status-pill amber">Similarity 94%</span></div>
            <div class="lgu-duplicate">
              ${d.duplicates.map((x, i) => `<div class="lgu-dup-card"><h4>${x.name}</h4><p>${x.address}</p><p>${x.source} · ${x.fields}</p><span class="lgu-dup-score">${icon('verified')} ${i === 0 ? 'Keep this record' : 'Merge into the left'}</span></div>`).join('')}
            </div>
            <div class="lgu-detail-grid">
              <div class="lgu-field"><div class="lgu-label">Surviving record</div><div class="lgu-value">Cabadbaran District Hospital · published identity</div></div>
              <div class="lgu-field"><div class="lgu-label">What happens</div><div class="lgu-value">Sources and history are copied, the duplicate is withdrawn, and the published snapshot stays stable.</div></div>
            </div>
          </div>`);
    },
  };

  return { citizen, lgu };
})();
