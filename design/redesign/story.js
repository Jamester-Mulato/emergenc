/* The choreography. It only talks to the app and the cursor through their
   small interfaces: setCitizen, setLgu, caption, toast, and cursor.*. */
window.EC = window.EC || {};

EC.story = async function story({ app, cursor, signal }) {
  const alive = () => !signal.aborted;
  const wait = (ms) => EC.Spring.wait(ms, signal);
  const step = async (label, progress, pause = 520) => {
    if (!alive()) return false;
    app.caption(label, progress);
    await wait(pause);
    return alive();
  };
  const click = async (target, opts = {}) => {
    if (!alive()) return false;
    const r = await cursor.click(target, opts);
    if (r?.cancelled || !alive()) return false;
    await wait(opts.after ?? 260);
    return alive();
  };
  const type = async (target, text, opts = {}) => {
    if (!alive()) return false;
    const r = await cursor.type(target, text, opts);
    if (r?.cancelled || !alive()) return false;
    await wait(opts.after ?? 260);
    return alive();
  };

  cursor.show('Designer');
  cursor.label('Designer');
  app.caption('Ready when you are.', 0);
  await wait(500);
  if (!alive()) return;

  // 1 — the citizen surface assembles.
  await step('Arranging the citizen surface…', 0.04, 400);
  await cursor.dragTo('[data-float="care"]', '[data-surface="citizen"]', {
    signal,
    response: 0.52,
    damping: 0.92,
    onDrop: () => app.toast('Citizen surface arranged'),
  });
  if (!alive()) return;
  app.setCitizen('care', { animate: true });
  await wait(620);

  // 2 — search.
  await step('Search is one calm field.', 0.12);
  await type('input[data-action="care-search"]', 'district hospital', { speed: 38 });
  await wait(380);
  await click('[data-cursor="facility-cdh"]');
  await wait(540);

  // 3 — verified record.
  await step('A verified record, not a directory listing.', 0.2);
  await cursor.scrollTo('[data-action="open-route"]', 120);
  await wait(260);
  await click('[data-cursor="directions"]');
  await wait(620);

  // 4 — route.
  await step('Directions to the entrance, not just the building.', 0.28);
  await wait(520);
  await click('[data-action="back-facility"]');
  await wait(320);
  await click('[data-nav="citizen"][data-screen="care"]');
  await wait(380);
  await click('[data-cursor="nav-map"]');
  await wait(620);

  // 5 — map.
  await step('The map keeps the same record.', 0.36);
  await click('[data-cursor="map-pin-duay"]');
  await wait(520);
  await click('[data-cursor="map-pin-cdh"]');
  await wait(560);

  // 6 — assistance.
  await step('Assistance, with the source attached.', 0.44);
  await click('[data-cursor="nav-assistance"]');
  await wait(560);
  await click('[data-cursor="programme-malasakit"]');
  await wait(540);
  await cursor.scrollTo('[data-action="open-source"]', 180);
  await wait(420);

  // 7 — SOS.
  await step('SOS is a call, not a case.', 0.52);
  await click('[data-cursor="sos"]');
  await wait(700);
  await click('[data-cursor="call-911"]', { after: 420 });
  await wait(620);

  // 8 — CPR guidance.
  await step('CPR guidance stays readable under stress.', 0.6);
  await click('[data-cursor="guidance-cpr"]');
  await wait(700);
  await cursor.scrollTo('[data-action="call-911"]', 260);
  await wait(420);

  // 9 — the desk.
  await step('The desk side of the same record.', 0.68);
  cursor.label('City Health Officer');
  app.setMode('lgu');
  app.setLgu('login', { animate: true });
  await wait(520);
  await click('[data-cursor="lgu-email"]', { after: 120 });
  await click('[data-cursor="lgu-signin"]', { after: 520 });
  await wait(720);
  await click('[data-cursor="lgu-deepsearch"]', { after: 620 });

  // 10 — DeepSearch.
  await step('DeepSearch finds candidates. Officers decide.', 0.78);
  await type('input[data-cursor="lgu-query"]', 'Cabadbaran Medical Center', { speed: 34 });
  await wait(280);
  await click('[data-cursor="lgu-search"]', { after: 240 });
  await wait(1750);
  await click('[data-cursor="lgu-import"]', { after: 520 });
  await wait(620);
  await click('[data-action="open-lgu-facility"][data-id="cmc"]', { after: 520 }).catch?.(() => {});
  await wait(560);

  // 11 — publish.
  await step('Publish once. Both ends update.', 0.9);
  await click('[data-cursor="lgu-publish"]', { after: 520 });
  await wait(720);
  app.setMode('both');
  app.setCitizen('care', { animate: true });
  await wait(620);
  await cursor.dragTo('[data-float="publish"]', '[data-surface="citizen"]', {
    response: 0.52,
    damping: 0.92,
    onDrop: () => app.toast('Published record is live on the citizen app'),
  }).catch(() => {});
  await wait(520);

  // 12 — finale.
  await step('One record. Two calm surfaces.', 1, 700);
  cursor.label('Designer');
  await cursor.moveTo('[data-surface="citizen"]', { anchorX: 0.5, anchorY: 0.28, response: 0.5 });
  await wait(500);
  app.toast('The redesign is yours. Click any screen to explore.');
  await wait(900);
  cursor.hide();
};
