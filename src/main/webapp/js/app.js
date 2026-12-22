/* Sabor & Familia - comportamiento comun del sitio (sin scripts en linea: la politica de seguridad los bloquea) */
(function () {
  'use strict';

  var meta = function (n) { var m = document.querySelector('meta[name="' + n + '"]'); return m ? m.content : ''; };
  var SF = window.SF = { ctx: meta('ctx'), csrf: meta('csrf') };

  /* ---------- avisos flotantes ---------- */
  function zonaAvisos() {
    var z = document.querySelector('.toast-zona');
    if (!z) { z = document.createElement('div'); z.className = 'toast-zona'; z.setAttribute('aria-live', 'polite'); document.body.appendChild(z); }
    return z;
  }
  SF.aviso = function (texto, tipo) {
    var d = document.createElement('div');
    d.className = 'aviso-flotante' + (tipo === 'error' ? ' error' : '');
    d.setAttribute('role', tipo === 'error' ? 'alert' : 'status');
    var i = document.createElement('i'); i.className = 'bi ' + (tipo === 'error' ? 'bi-exclamation-octagon-fill' : 'bi-check-circle-fill');
    var s = document.createElement('div'); s.textContent = texto;
    d.appendChild(i); d.appendChild(s);
    zonaAvisos().appendChild(d);
    setTimeout(function () { d.style.transition = 'opacity .4s'; d.style.opacity = '0'; setTimeout(function () { d.remove(); }, 450); }, tipo === 'error' ? 7000 : 4500);
  };
  document.querySelectorAll('.aviso-flotante[data-auto-cerrar]').forEach(function (a) {
    setTimeout(function () { a.style.transition = 'opacity .4s'; a.style.opacity = '0'; setTimeout(function () { a.remove(); }, 450); }, a.classList.contains('error') ? 8000 : 5000);
  });

  /* ---------- imagen de respaldo si una foto no carga ---------- */
  document.addEventListener('error', function (e) {
    var img = e.target;
    if (img && img.tagName === 'IMG' && img.dataset.fallback && !img.dataset.fallbackUsado) {
      img.dataset.fallbackUsado = '1';
      img.src = img.dataset.fallback;
    }
  }, true);

  /* ---------- barra superior y boton "subir" ---------- */
  var nav = document.querySelector('.navbar-sf');
  var subir = document.querySelector('.boton-subir');
  function alScroll() {
    if (nav) { nav.classList.toggle('con-sombra', window.scrollY > 10); }
    if (subir) { subir.classList.toggle('visible', window.scrollY > 500); }
  }
  window.addEventListener('scroll', alScroll, { passive: true });
  alScroll();
  if (subir) { subir.addEventListener('click', function () { window.scrollTo({ top: 0, behavior: 'smooth' }); }); }

  /* ---------- confirmaciones, envio automatico y doble clic ---------- */
  document.addEventListener('submit', function (e) {
    var f = e.target;
    if (f.dataset && f.dataset.confirm && !f.dataset.confirmado) {
      if (!window.confirm(f.dataset.confirm)) { e.preventDefault(); return; }
    }
    if (!e.defaultPrevented && !f.classList.contains('js-agregar')) {
      var botones = f.querySelectorAll('button[type="submit"]:not([data-multiple])');
      setTimeout(function () { botones.forEach(function (b) { b.disabled = true; }); }, 0);
      setTimeout(function () { botones.forEach(function (b) { b.disabled = false; }); }, 6000);
    }
  });
  document.addEventListener('click', function (e) {
    var b = e.target.closest('button[data-confirm-boton]');
    if (b && !window.confirm('¿Seguro que quieres cancelar este pedido? Esta acción no se puede deshacer.')) { e.preventDefault(); }
  });
  document.querySelectorAll('select[data-cambia-envia]').forEach(function (s) {
    s.addEventListener('change', function () { s.form.requestSubmit(); });
  });
  document.querySelectorAll('form[data-auto-submit]').forEach(function (f) {
    f.querySelectorAll('select, input[type="date"], input[type="checkbox"], input[type="radio"]').forEach(function (c) {
      c.addEventListener('change', function () { f.requestSubmit(); });
    });
  });

  /* ---------- mostrar/ocultar contrasena ---------- */
  document.querySelectorAll('.ver-clave').forEach(function (b) {
    b.addEventListener('click', function () {
      var campo = b.parentElement.querySelector('input');
      var oculto = campo.type === 'password';
      campo.type = oculto ? 'text' : 'password';
      b.querySelector('i').className = 'bi ' + (oculto ? 'bi-eye-slash' : 'bi-eye');
      b.setAttribute('aria-label', oculto ? 'Ocultar contraseña' : 'Mostrar contraseña');
    });
  });

  /* ---------- selector de cantidad ---------- */
  document.addEventListener('click', function (e) {
    var b = e.target.closest('.selector-cantidad button');
    if (!b) { return; }
    var input = b.parentElement.querySelector('input');
    var min = parseInt(input.min || '1', 10), max = parseInt(input.max || '20', 10);
    var v = (parseInt(input.value, 10) || min) + parseInt(b.dataset.paso, 10);
    input.value = Math.max(min, Math.min(max, v));
    input.dispatchEvent(new Event('change', { bubbles: true }));
  });

  /* ---------- slider horizontal de platos ---------- */
  document.querySelectorAll('[data-slider]').forEach(function (s) {
    var pista = s.querySelector('.slider-pista');
    s.querySelectorAll('[data-dir]').forEach(function (b) {
      b.addEventListener('click', function () {
        pista.scrollBy({ left: parseInt(b.dataset.dir, 10) * (pista.clientWidth * 0.8), behavior: 'smooth' });
      });
    });
  });

  /* ---------- agregar al carrito sin recargar la pagina ---------- */
  function actualizarContador(n) {
    document.querySelectorAll('.boton-carrito .contador').forEach(function (c) {
      c.textContent = n; c.dataset.vacio = n > 0 ? 'false' : 'true';
    });
  }
  document.addEventListener('submit', function (e) {
    var f = e.target;
    if (!f.classList.contains('js-agregar')) { return; }
    e.preventDefault();
    var boton = f.querySelector('button[type="submit"]');
    if (boton) { boton.disabled = true; }
    fetch(f.action, { method: 'POST', body: new URLSearchParams(new FormData(f)), credentials: 'same-origin',
      headers: { 'X-CSRF-Token': SF.csrf, 'X-Requested-With': 'fetch', 'Content-Type': 'application/x-www-form-urlencoded' } })
      .then(function (r) { return r.json(); })
      .then(function (d) {
        SF.aviso(d.mensaje, d.ok ? 'ok' : 'error');
        if (d.ok) {
          actualizarContador(d.cantidad);
          var modal = f.closest('.modal');
          if (modal && window.bootstrap) { var inst = bootstrap.Modal.getInstance(modal); if (inst) { inst.hide(); } }
        }
      })
      .catch(function () { SF.aviso('No pudimos agregar el plato. Revisa tu conexión e inténtalo otra vez.', 'error'); })
      .finally(function () { if (boton) { boton.disabled = false; } });
  });

  /* ---------- recarga automatica de paneles (pedidos nuevos) ---------- */
  var auto = document.querySelector('[data-refresh]');
  if (auto) {
    var seg = parseInt(auto.dataset.refresh, 10) || 60;
    setTimeout(function recargar() {
      var a = document.activeElement;
      if (a && /^(INPUT|TEXTAREA|SELECT)$/.test(a.tagName)) { setTimeout(recargar, 15000); return; }
      window.location.reload();
    }, seg * 1000);
  }
})();
