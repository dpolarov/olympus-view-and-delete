/* Decorative, local-only background for the project landing page. */
(() => {
  'use strict';
  const canvas = document.getElementById('site-particles');
  const ctx = canvas && canvas.getContext('2d');
  if (!ctx) return;

  const reduced = window.matchMedia('(prefers-reduced-motion: reduce)');
  const coarse = window.matchMedia('(pointer: coarse)');
  const pointer = { x: 0, y: 0, active: false };
  let width = 0, height = 0, particles = [], frame = 0, previous = 0;

  function resize() {
    width = window.innerWidth;
    height = window.innerHeight;
    const dpr = Math.min(window.devicePixelRatio || 1, 2);
    canvas.width = Math.round(width * dpr);
    canvas.height = Math.round(height * dpr);
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    const count = Math.min(coarse.matches ? 40 : 180,
      Math.max(20, Math.round(width * height / 8500)));
    particles = Array.from({ length: count }, () => ({
      x: Math.random() * width,
      y: Math.random() * height,
      vx: (Math.random() - 0.5) * 12,
      vy: -3 - Math.random() * 9,
      dx: 0, dy: 0,
      radius: 0.65 + Math.random() * 0.95,
      alpha: 0.12 + Math.random() * 0.22,
      coral: Math.random() < 0.16
    }));
  }

  function draw(now) {
    if (previous && now - previous < (coarse.matches ? 32 : 16)) { frame = requestAnimationFrame(draw); return; }
    const dt = previous ? Math.min((now - previous) / 1000, 0.05) : 0;
    previous = now;
    ctx.clearRect(0, 0, width, height);
    const reach = 135;
    for (const p of particles) {
      let fx = 0, fy = 0, highlight = 0;
      if (pointer.active) {
        const x = p.x - pointer.x, y = p.y - pointer.y;
        const distance = Math.hypot(x, y);
        if (distance > 0.01 && distance < reach) {
          highlight = 1 - distance / reach;
          const force = highlight * highlight * 105;
          fx = x / distance * force;
          fy = y / distance * force;
        }
      }
      const easing = 1 - Math.exp(-dt * 5);
      p.dx += (fx - p.dx) * easing;
      p.dy += (fy - p.dy) * easing;
      p.x += (p.vx + p.dx) * dt;
      p.y += (p.vy + p.dy) * dt;
      if (p.x < -4) p.x = width + 4;
      if (p.x > width + 4) p.x = -4;
      if (p.y < -4) p.y = height + 4;
      if (p.y > height + 4) p.y = -4;
      ctx.globalAlpha = Math.min(0.65, p.alpha + highlight * 0.3);
      ctx.fillStyle = p.coral ? '#eb7780' : '#a7b0af';
      ctx.beginPath();
      ctx.arc(p.x, p.y, p.radius + highlight * 0.35, 0, Math.PI * 2);
      ctx.fill();
    }
    ctx.globalAlpha = 1;
    frame = requestAnimationFrame(draw);
  }

  function sync() {
    if (frame) cancelAnimationFrame(frame);
    frame = 0;
    previous = 0;
    pointer.active = false;
    const enabled = !reduced.matches;
    document.body.classList.toggle('particles-enabled', enabled);
    if (!enabled) {
      ctx.clearRect(0, 0, width, height);
      return;
    }
    if (!document.hidden) {
      if (!particles.length) resize();
      frame = requestAnimationFrame(draw);
    }
  }

  window.addEventListener('pointermove', event => {
    if (event.pointerType !== 'mouse' && event.pointerType !== 'pen') return;
    pointer.x = event.clientX;
    pointer.y = event.clientY;
    pointer.active = true;
  }, { passive: true });
  document.documentElement.addEventListener('pointerleave', () => {
    pointer.active = false;
  });
  window.addEventListener('blur', () => { pointer.active = false; });
  window.addEventListener('resize', () => {
    if (!reduced.matches) resize();
  }, { passive: true });
  document.addEventListener('visibilitychange', sync);
  reduced.addEventListener('change', () => {
    if (!reduced.matches) resize();
    sync();
  });
  coarse.addEventListener('change', () => {
    if (!reduced.matches) resize();
  });
  if (document.readyState === 'complete') sync();
  else window.addEventListener('load', sync, { once: true });
})();
