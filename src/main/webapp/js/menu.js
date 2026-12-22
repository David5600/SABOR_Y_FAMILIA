/* Carta: busqueda inmediata y ventana de detalle de cada plato */
(function () {
  'use strict';

  function normalizar(t) { return (t || '').toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, ''); }

  /* ----- filtro inmediato mientras se escribe ----- */
  var buscador = document.getElementById('buscador');
  if (buscador) {
    var items = Array.prototype.slice.call(document.querySelectorAll('.plato-item'));
    var grupos = Array.prototype.slice.call(document.querySelectorAll('.grupo-menu'));
    var vacio = document.getElementById('sin-resultados-vivo');
    buscador.addEventListener('input', function () {
      var q = normalizar(buscador.value.trim());
      var visibles = 0;
      items.forEach(function (it) {
        var coincide = !q || normalizar(it.dataset.nombre).indexOf(q) !== -1;
        it.hidden = !coincide;
        if (coincide) { visibles++; }
      });
      grupos.forEach(function (g) { g.hidden = !g.querySelector('.plato-item:not([hidden])'); });
      if (vacio) { vacio.hidden = visibles !== 0; }
    });
  }

  /* ----- ventana modal del plato ----- */
  var modalEl = document.getElementById('modalPlato');
  if (!modalEl) { return; }
  var ctx = (window.SF && SF.ctx) || '';
  var el = function (id) { return document.getElementById(id); };
  var peticion = 0;

  function rutaImagen(ruta) { return /^https:\/\//i.test(ruta || '') ? ruta : ctx + '/' + (ruta || '').replace(/^\/+/, ''); }

  function pintarCarrusel(fotos, nombre) {
    var cont = el('modal-galeria');
    cont.textContent = '';
    if (!fotos.length) { fotos = ['img/placeholder.svg']; }
    var car = document.createElement('div');
    car.className = 'carousel slide h-100'; car.id = 'carruselPlato';
    var inner = document.createElement('div'); inner.className = 'carousel-inner h-100';
    fotos.forEach(function (ruta, i) {
      var item = document.createElement('div'); item.className = 'carousel-item' + (i === 0 ? ' active' : '');
      var img = document.createElement('img'); img.src = rutaImagen(ruta); img.alt = nombre + ' (foto ' + (i + 1) + ')';
      img.dataset.fallback = ctx + '/img/placeholder.svg';
      item.appendChild(img); inner.appendChild(item);
    });
    car.appendChild(inner);
    if (fotos.length > 1) {
      [['prev', 'bi-chevron-left', 'Anterior'], ['next', 'bi-chevron-right', 'Siguiente']].forEach(function (c) {
        var b = document.createElement('button');
        b.className = 'carousel-control-' + c[0]; b.type = 'button'; b.dataset.bsTarget = '#carruselPlato'; b.dataset.bsSlide = c[0];
        var s = document.createElement('span'); s.className = 'visually-hidden'; s.textContent = c[2];
        var i = document.createElement('i'); i.className = 'bi ' + c[1]; i.style.cssText = 'font-size:1.6rem;color:#fff;text-shadow:0 2px 8px rgba(0,0,0,.6)';
        b.appendChild(i); b.appendChild(s); car.appendChild(b);
      });
      var ind = document.createElement('div'); ind.className = 'carousel-indicators';
      fotos.forEach(function (_, i) {
        var b = document.createElement('button'); b.type = 'button'; b.dataset.bsTarget = '#carruselPlato'; b.dataset.bsSlideTo = i;
        if (i === 0) { b.className = 'active'; b.setAttribute('aria-current', 'true'); }
        b.setAttribute('aria-label', 'Foto ' + (i + 1)); ind.appendChild(b);
      });
      car.appendChild(ind);
    }
    cont.appendChild(car);
    if (fotos.length > 1 && window.bootstrap) { new bootstrap.Carousel(car, { interval: 4000, ride: 'carousel' }); }
  }

  modalEl.addEventListener('show.bs.modal', function (ev) {
    var b = ev.relatedTarget;
    if (!b) { return; }
    var d = b.dataset;
    el('modal-nombre').textContent = d.nombre;
    el('modal-categoria').textContent = d.categoria;
    el('modal-descripcion').textContent = d.descripcion || 'Plato de la casa.';
    el('modal-precio').textContent = d.precio;
    el('modal-id').value = d.id;
    var cantidad = el('modal-cantidad');
    var disponible = d.disponible === 'true';
    var stock = d.stock ? parseInt(d.stock, 10) : null;
    cantidad.value = 1; cantidad.max = stock ? Math.min(20, stock) : 20;
    var estado = el('modal-disponibilidad');
    estado.className = 'badge-estado ' + (disponible ? 'estado-entregado' : 'estado-cancelado');
    estado.textContent = disponible ? 'Disponible' : 'No disponible por ahora';
    el('modal-stock').textContent = (disponible && stock !== null && stock <= 8) ? '¡Solo quedan ' + stock + '!' : '';
    el('modal-agregar').disabled = !disponible;
    el('modal-controles').hidden = !disponible;
    pintarCarrusel([d.imagen], d.nombre);                 // primero la foto principal (instantaneo)
    var mia = ++peticion;
    fetch(ctx + '/menu/galeria?id=' + encodeURIComponent(d.id), { credentials: 'same-origin' })
      .then(function (r) { return r.json(); })
      .then(function (g) { if (mia === peticion && g.fotos && g.fotos.length > 1) { pintarCarrusel(g.fotos, d.nombre); } })
      .catch(function () { /* se queda con la foto principal */ });
  });
})();
