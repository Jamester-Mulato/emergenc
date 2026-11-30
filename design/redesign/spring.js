/* A small, interruptible spring engine.
   Deep module: callers hand it a current value, a target, and a velocity; it
   returns a promise that settles when the motion does. No fixed durations.

   Integration uses fixed substeps so a slow frame (or a background tab) can
   never blow the spring up. */
window.EC = window.EC || {};

EC.Spring = (() => {
  const reduced = () => window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  function animate({
    from = 0,
    to = 1,
    velocity = 0,
    response = 0.4,
    damping = 1,
    onUpdate,
    signal,
  } = {}) {
    return new Promise((resolve) => {
      if (reduced()) {
        onUpdate?.(to, 0);
        resolve({ cancelled: false, value: to });
        return;
      }
      if (signal?.aborted) {
        resolve({ cancelled: true, value: from });
        return;
      }

      const omega = (2 * Math.PI) / Math.max(0.15, response);
      const zeta = Math.max(0.05, damping);
      const fixed = 1 / 240;
      let x = from;
      let v = velocity;
      let accumulator = 0;
      let last = performance.now();
      let started = last;
      let raf = 0;
      let done = false;

      const finish = (cancelled) => {
        if (done) return;
        done = true;
        cancelAnimationFrame(raf);
        signal?.removeEventListener('abort', onAbort);
        resolve({ cancelled, value: x });
      };
      const onAbort = () => finish(true);

      signal?.addEventListener('abort', onAbort, { once: true });

      const tick = (now) => {
        if (done) return;
        const elapsed = now - started;
        const dt = Math.min(0.05, Math.max(0.001, (now - last) / 1000));
        last = now;
        accumulator += dt;

        let steps = 0;
        while (accumulator >= fixed && steps < 16) {
          const a = -omega * omega * (x - to) - 2 * zeta * omega * v;
          v += a * fixed;
          x += v * fixed;
          accumulator -= fixed;
          steps += 1;
          if (!Number.isFinite(x) || !Number.isFinite(v) || Math.abs(x) > 1e6) {
            x = to;
            v = 0;
            accumulator = 0;
            break;
          }
        }

        onUpdate?.(x, v);

        const settled = Math.abs(x - to) < 0.05 && Math.abs(v) < 0.05;
        if (settled || elapsed > 7000) {
          x = to;
          v = 0;
          onUpdate?.(x, 0);
          finish(false);
          return;
        }
        raf = requestAnimationFrame(tick);
      };
      raf = requestAnimationFrame(tick);
    });
  }

  function wait(ms, signal) {
    return new Promise((resolve) => {
      if (signal?.aborted) return resolve(false);
      const timer = setTimeout(() => {
        signal?.removeEventListener('abort', onAbort);
        resolve(true);
      }, ms);
      const onAbort = () => {
        clearTimeout(timer);
        resolve(false);
      };
      signal?.addEventListener('abort', onAbort, { once: true });
    });
  }

  return { animate, wait, reduced };
})();
