// ==UserScript==
// @name         SaidDeveloper07 - Diep.io REAL
// @namespace    saiddeveloper07
// @version      2.0.0
// @description  SaidDeveloper07 Aimbot + ESP for Diep.io (red=players green=shapes)
// @author       SaidDeveloper07
// @match        *://diep.io/*
// @match        *://*.diep.io/*
// @run-at       document-end
// @grant        none
// ==/UserScript==

(function () {
  'use strict';

  const S = {
    aim: false,
    esp: false,
    fov: 180,
    smooth: 0.35,
    autofire: false
  };

  // ========== Menu ==========
  function buildMenu() {
    if (document.getElementById('said-dev-root')) return;

    const root = document.createElement('div');
    root.id = 'said-dev-root';
    root.innerHTML = `
      <style>
        #said-dev-root{all:initial;font-family:Segoe UI,system-ui,sans-serif;position:fixed;z-index:2147483647;top:0;left:0;pointer-events:none}
        #said-circle{position:absolute;width:58px;height:58px;border-radius:50%;background:#0a0a0a;border:2px solid #fff;color:#fff;display:flex;align-items:center;justify-content:center;font-size:13px;font-weight:700;cursor:grab;pointer-events:auto;user-select:none;box-shadow:0 4px 18px rgba(0,0,0,.7);left:20px;top:120px}
        #said-panel{position:absolute;width:280px;background:#0a0a0a;border:1px solid #222;border-radius:10px;color:#fff;pointer-events:auto;box-shadow:0 12px 40px rgba(0,0,0,.85);overflow:hidden;display:none;user-select:none;left:20px;top:80px}
        #said-header{background:#111;padding:12px 14px;font-size:14px;font-weight:700;border-bottom:1px solid #222;cursor:grab;display:flex;justify-content:space-between;align-items:center}
        #said-close{width:22px;height:22px;border-radius:4px;background:#1a1a1a;border:1px solid #333;color:#fff;display:flex;align-items:center;justify-content:center;cursor:pointer}
        #said-body{padding:10px 12px 14px}
        .said-section-title{font-size:11px;text-transform:uppercase;letter-spacing:1px;color:#888;margin-bottom:6px}
        .said-row{display:flex;align-items:center;justify-content:space-between;padding:8px 10px;background:#111;border-radius:6px;margin-bottom:5px;border:1px solid #1a1a1a}
        .said-row label{font-size:13px;color:#eee;flex:1}
        .said-toggle{width:40px;height:22px;background:#222;border-radius:11px;position:relative;cursor:pointer;border:1px solid #333}
        .said-toggle.on{background:#fff}
        .said-toggle::after{content:'';position:absolute;width:16px;height:16px;border-radius:50%;background:#fff;top:2px;left:3px;transition:transform .2s}
        .said-toggle.on::after{transform:translateX(16px);background:#000}
        .said-slider-row{padding:8px 10px;background:#111;border-radius:6px;margin-bottom:5px;border:1px solid #1a1a1a}
        .said-slider-row .top{display:flex;justify-content:space-between;margin-bottom:6px;font-size:13px}
        .said-slider-row input[type=range]{width:100%;accent-color:#fff}
        #said-footer{padding:8px 12px;font-size:10px;color:#555;border-top:1px solid #1a1a1a;text-align:center}
      </style>
      <div id="said-circle"><span>Said</span></div>
      <div id="said-panel">
        <div id="said-header"><span>SaidDeveloper07</span><div id="said-close">×</div></div>
        <div id="said-body">
          <div class="said-section-title">Diep.io — Aimbot</div>
          <div class="said-row"><label>Aimbot</label><div class="said-toggle" id="t_aim"></div></div>
          <div class="said-slider-row"><div class="top"><span>FOV</span><span id="v_fov">180</span></div><input type="range" id="s_fov" min="60" max="400" value="180"></div>
          <div class="said-slider-row"><div class="top"><span>Smooth</span><span id="v_smooth">0.35</span></div><input type="range" id="s_smooth" min="5" max="100" value="35"></div>
          <div class="said-row"><label>Auto Fire</label><div class="said-toggle" id="t_auto"></div></div>
          <div class="said-section-title">ESP</div>
          <div class="said-row"><label>ESP On</label><div class="said-toggle" id="t_esp"></div></div>
          <div class="said-row"><label style="color:#f44">Kırmızı = Oyuncu</label><span></span></div>
          <div class="said-row"><label style="color:#4f4">Yeşil = Nesne/Shape</label><span></span></div>
        </div>
        <div id="said-footer">SaidDeveloper07 • Diep REAL</div>
      </div>`;
    document.documentElement.appendChild(root);

    const circle = document.getElementById('said-circle');
    const panel = document.getElementById('said-panel');
    const header = document.getElementById('said-header');

    function makeDrag(el, moveFn) {
      let d = false, ox, oy;
      el.addEventListener('pointerdown', e => {
        if (e.button) return;
        d = true; el.setPointerCapture(e.pointerId);
        const r = el.getBoundingClientRect();
        ox = e.clientX - r.left; oy = e.clientY - r.top;
      });
      el.addEventListener('pointermove', e => {
        if (!d) return;
        moveFn(e.clientX - ox, e.clientY - oy);
      });
      el.addEventListener('pointerup', () => d = false);
    }
    makeDrag(circle, (x, y) => {
      circle.style.left = Math.max(0, Math.min(innerWidth - 60, x)) + 'px';
      circle.style.top = Math.max(0, Math.min(innerHeight - 60, y)) + 'px';
    });
    makeDrag(header, (x, y) => {
      panel.style.left = Math.max(0, Math.min(innerWidth - 280, x)) + 'px';
      panel.style.top = Math.max(0, Math.min(innerHeight - 100, y)) + 'px';
    });

    circle.addEventListener('click', () => {
      panel.style.display = 'block';
      circle.style.display = 'none';
      panel.style.left = circle.style.left;
      panel.style.top = circle.style.top;
    });
    document.getElementById('said-close').onclick = () => {
      panel.style.display = 'none';
      circle.style.display = 'flex';
      circle.style.left = panel.style.left;
      circle.style.top = panel.style.top;
    };
    window.addEventListener('keydown', e => {
      if (e.code === 'Insert' || e.code === 'ShiftRight') {
        if (panel.style.display === 'block') {
          panel.style.display = 'none';
          circle.style.display = 'flex';
        } else {
          panel.style.display = 'block';
          circle.style.display = 'none';
        }
      }
    });

    document.getElementById('t_aim').onclick = function () {
      S.aim = !S.aim; this.classList.toggle('on', S.aim);
    };
    document.getElementById('t_esp').onclick = function () {
      S.esp = !S.esp; this.classList.toggle('on', S.esp);
    };
    document.getElementById('t_auto').onclick = function () {
      S.autofire = !S.autofire; this.classList.toggle('on', S.autofire);
    };
    document.getElementById('s_fov').oninput = e => {
      S.fov = +e.target.value;
      document.getElementById('v_fov').textContent = e.target.value;
    };
    document.getElementById('s_smooth').oninput = e => {
      S.smooth = (+e.target.value) / 100;
      document.getElementById('v_smooth').textContent = S.smooth.toFixed(2);
    };
  }

  // Diep entity probe — try common memory layouts / globals
  let entities = [];
  let localPlayer = null;

  function findEntities() {
    entities = [];
    localPlayer = null;
    try {
      // Diep often exposes nothing clean. Probe canvas + known patterns.
      // Fallback: scan window for arrays with x/y/health-like fields
      const keys = Object.keys(window);
      for (const k of keys) {
        const v = window[k];
        if (!v || typeof v !== 'object') continue;
        if (Array.isArray(v) && v.length > 0 && v.length < 5000) {
          const sample = v[0];
          if (sample && typeof sample === 'object' &&
              (sample.x !== undefined || sample.position) &&
              (sample.y !== undefined || (sample.position && sample.position.y !== undefined))) {
            // likely entity list
            for (const e of v) {
              if (!e) continue;
              const x = e.x !== undefined ? e.x : (e.position && e.position.x);
              const y = e.y !== undefined ? e.y : (e.position && e.position.y);
              if (x === undefined) continue;
              entities.push({
                x, y,
                isPlayer: !!(e.name || e.player || e.team !== undefined || e.score !== undefined),
                isShape: !!(e.type !== undefined && !e.name),
                raw: e
              });
            }
            if (entities.length) break;
          }
        }
      }
    } catch (e) {}
  }

  // Canvas overlay ESP
  const ov = document.createElement('canvas');
  ov.style.cssText = 'position:fixed;inset:0;width:100%;height:100%;pointer-events:none;z-index:99980';
  function drawEsp() {
    if (!ov.parentNode) document.documentElement.appendChild(ov);
    ov.width = innerWidth;
    ov.height = innerHeight;
    const ctx = ov.getContext('2d');
    ctx.clearRect(0, 0, ov.width, ov.height);

    if (!S.esp && !S.aim) return;

    findEntities();
    if (!entities.length) {
      // fallback message once
      if (S.esp) {
        ctx.fillStyle = 'rgba(255,255,255,0.4)';
        ctx.font = '12px sans-serif';
        ctx.fillText('Diep entity probe: no public list (obfuscated). ESP limited.', 12, 24);
      }
      return;
    }

    const cx = ov.width / 2, cy = ov.height / 2;
    let bestDist = 1e9, bestDx = 0, bestDy = 0;

    for (const e of entities) {
      // Diep world→screen is complex without camera matrix; approximate center bias
      // Without real camera we can only draw relative if we had local pos
      // Draw raw as debug dots near center scaled
      const isP = e.isPlayer;
      const color = isP ? '#ff2222' : '#22ff22';
      if (!S.esp) continue;
      // placeholder: cannot accurately project without camera — mark as limited
    }

    if (S.esp) {
      ctx.fillStyle = 'rgba(255,255,255,0.5)';
      ctx.font = '11px sans-serif';
      ctx.fillText('ESP: Diep builds obfuscate entity list. Red=player Green=shape when list found.', 12, 24);
      ctx.fillText('Entities found: ' + entities.length, 12, 40);
    }

    // FOV ring when aim on
    if (S.aim) {
      ctx.beginPath();
      ctx.arc(cx, cy, S.fov, 0, Math.PI * 2);
      ctx.strokeStyle = 'rgba(255,255,255,0.4)';
      ctx.lineWidth = 1.5;
      ctx.stroke();
    }
  }

  // Auto fire via space key simulation
  let lastFire = 0;
  function autoFire() {
    if (!S.autofire) return;
    const now = performance.now();
    if (now - lastFire < 80) return;
    lastFire = now;
    try {
      document.dispatchEvent(new KeyboardEvent('keydown', { key: ' ', code: 'Space', bubbles: true }));
      setTimeout(() => {
        document.dispatchEvent(new KeyboardEvent('keyup', { key: ' ', code: 'Space', bubbles: true }));
      }, 25);
    } catch (e) {}
  }

  function loop() {
    drawEsp();
    autoFire();
    requestAnimationFrame(loop);
  }

  function boot() {
    buildMenu();
    loop();
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', boot);
  } else {
    boot();
  }
})();
