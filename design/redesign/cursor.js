/* The virtual pointer.
   Small interface: moveTo, click, dragTo, type, scrollTo, show, hide, cancel.
   Everything else (what to click, in what order) lives in story.js. */
window.EC = window.EC || {};

EC.Cursor = class Cursor {
  constructor(root, labelEl) {
    this.root = root;
    this.labelEl = labelEl;
    this.x = window.innerWidth * 0.72;
    this.y = window.innerHeight * 0.8;
    this.controller = null;
    this.visible = false;
    this._apply();
  }

  _apply() {
    this.root.style.transform = `translate3d(${this.x}px, ${this.y}px, 0)`;
  }

  _abort() {
    if (this.controller) this.controller.abort();
    this.controller = new AbortController();
    return this.controller.signal;
  }

  _resolve(target) {
    if (!target) return null;
    if (typeof target === 'string') return document.querySelector(target);
    return target;
  }

  _ensureVisible(el) {
    if (!el) return;
    let p = el.parentElement;
    while (p && p !== document.body) {
      const style = getComputedStyle(p);
      if (/(auto|scroll)/.test(style.overflowY) && p.scrollHeight > p.clientHeight + 2) {
        const er = el.getBoundingClientRect();
        const pr = p.getBoundingClientRect();
        const top = p.scrollTop + (er.top - pr.top) - pr.height / 2 + er.height / 2;
        p.scrollTo({ top, behavior: 'smooth' });
        return;
      }
      p = p.parentElement;
    }
    const r = el.getBoundingClientRect();
    if (r.top < 80 || r.bottom > window.innerHeight - 100) {
      el.scrollIntoView({ block: 'center', inline: 'nearest', behavior: 'smooth' });
    }
  }

  _point(target, opts = {}) {
    const el = this._resolve(target);
    if (!el) return null;
    this._ensureVisible(el);
    const r = el.getBoundingClientRect();
    const ox = opts.offsetX ?? 0;
    const oy = opts.offsetY ?? 0;
    return {
      el,
      x: r.left + r.width * (opts.anchorX ?? 0.5) + ox,
      y: r.top + r.height * (opts.anchorY ?? 0.5) + oy,
    };
  }

  show(label = 'Designer') {
    this.labelEl.textContent = label;
    this.visible = true;
    this.root.classList.add('is-visible');
  }

  hide() {
    this.visible = false;
    this.root.classList.remove('is-visible');
  }

  label(text) {
    this.labelEl.textContent = text;
  }

  async moveTo(target, opts = {}) {
    const point = this._point(target, opts);
    if (!point) return { cancelled: false, missing: true };
    const signal = this._abort();
    const fromX = this.x;
    const fromY = this.y;
    const response = opts.response ?? 0.38;
    const damping = opts.damping ?? 1;
    let vx = 0;
    let vy = 0;

    const first = EC.Spring.animate({
      from: 0,
      to: 1,
      response,
      damping,
      signal,
      onUpdate: (t, v) => {
        this.x = fromX + (point.x - fromX) * t;
        this.y = fromY + (point.y - fromY) * t;
        vx = v;
        this._apply();
      },
    });
    const result = await first;
    this.x = point.x;
    this.y = point.y;
    this._apply();
    return { ...result, point, vx, vy };
  }

  _ripple() {
    const r = document.createElement('span');
    r.className = 'cursor-ripple';
    this.root.appendChild(r);
    setTimeout(() => r.remove(), 650);
  }

  async click(target, opts = {}) {
    const point = this._point(target, opts);
    if (!point) return { cancelled: false, missing: true };
    if (opts.move !== false) {
      const moved = await this.moveTo(target, opts);
      if (moved.cancelled) return moved;
    }
    this.root.classList.add('is-clicking');
    this._ripple();
    await EC.Spring.wait(opts.delay ?? 110);
    this.root.classList.remove('is-clicking');
    if (opts.dispatch !== false && point.el) {
      point.el.click();
    }
    if (opts.action) opts.action();
    await EC.Spring.wait(opts.after ?? 80);
    return { cancelled: false, el: point.el };
  }

  async type(target, text, opts = {}) {
    const el = this._resolve(target);
    if (!el) return { cancelled: false, missing: true };
    await this.click(el, { move: opts.move ?? true, dispatch: false, delay: 80 });
    el.focus?.();
    if (opts.clear !== false) {
      el.value = '';
      el.dispatchEvent(new Event('input', { bubbles: true }));
    }
    if (EC.Spring.reduced()) {
      el.value = text;
      el.dispatchEvent(new Event('input', { bubbles: true }));
      return { cancelled: false };
    }
    for (const ch of text) {
      if (this.controller?.signal.aborted) return { cancelled: true };
      el.value += ch;
      el.dispatchEvent(new Event('input', { bubbles: true }));
      await EC.Spring.wait(opts.speed ?? 42);
    }
    return { cancelled: false };
  }

  async dragTo(source, target, opts = {}) {
    const src = this._resolve(source);
    const dst = this._resolve(target);
    if (!src || !dst) return { cancelled: false, missing: true };
    const srcRect = src.getBoundingClientRect();
    const dstRect = dst.getBoundingClientRect();
    const signal = this._abort();

    // Move the pointer to the grab point first.
    this.x = srcRect.left + srcRect.width / 2;
    this.y = srcRect.top + srcRect.height / 2;
    this._apply();

    const original = {
      position: src.style.position,
      left: src.style.left,
      top: src.style.top,
      width: src.style.width,
      height: src.style.height,
      zIndex: src.style.zIndex,
      transform: src.style.transform,
      opacity: src.style.opacity,
      pointerEvents: src.style.pointerEvents,
      animation: src.style.animation,
      transition: src.style.transition,
    };
    src.style.animation = 'none';
    src.style.transition = 'none';
    src.style.position = 'fixed';
    src.style.left = `${srcRect.left}px`;
    src.style.top = `${srcRect.top}px`;
    src.style.width = `${srcRect.width}px`;
    src.style.height = `${srcRect.height}px`;
    src.style.zIndex = '2200';
    src.style.transform = 'translate(0,0) scale(1)';
    src.style.pointerEvents = 'none';
    src.classList.add('is-dragging');

    const targetX = dstRect.left + dstRect.width / 2;
    const targetY = dstRect.top + dstRect.height / 2;
    const fromX = this.x;
    const fromY = this.y;

    const result = await EC.Spring.animate({
      from: 0,
      to: 1,
      response: opts.response ?? 0.5,
      damping: opts.damping ?? 0.92,
      signal,
      onUpdate: (t) => {
        this.x = fromX + (targetX - fromX) * t;
        this.y = fromY + (targetY - fromY) * t;
        const dx = this.x - (srcRect.left + srcRect.width / 2);
        const dy = this.y - (srcRect.top + srcRect.height / 2);
        const scale = 1 - 0.18 * t;
        src.style.transform = `translate(${dx}px, ${dy}px) scale(${scale})`;
        this._apply();
      },
    });

    if (!result.cancelled) {
      src.style.transition = 'opacity .22s ease, transform .22s ease';
      src.style.opacity = '0';
      src.style.transform += ' scale(.7)';
      await EC.Spring.wait(220);
      opts.onDrop?.();
      src.style.display = 'none';
    }

    src.style.position = original.position;
    src.style.left = original.left;
    src.style.top = original.top;
    src.style.width = original.width;
    src.style.height = original.height;
    src.style.zIndex = original.zIndex;
    src.style.transform = original.transform;
    src.style.opacity = original.opacity;
    src.style.pointerEvents = original.pointerEvents;
    src.style.animation = original.animation;
    src.style.transition = original.transition;
    src.classList.remove('is-dragging');

    return result;
  }

  async scrollTo(target, delta = 240) {
    const el = this._resolve(target);
    if (!el) return;
    let p = el;
    while (p && p !== document.body) {
      const style = getComputedStyle(p);
      if (/(auto|scroll)/.test(style.overflowY) && p.scrollHeight > p.clientHeight + 2) {
        p.scrollBy({ top: delta, behavior: 'smooth' });
        await EC.Spring.wait(420);
        return;
      }
      p = p.parentElement;
    }
    window.scrollBy({ top: delta, behavior: 'smooth' });
    await EC.Spring.wait(420);
  }

  cancel() {
    this.controller?.abort();
    this.root.classList.remove('is-clicking');
  }
};
