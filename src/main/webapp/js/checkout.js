/* Confirmacion del pedido: cada modalidad muestra sus propios datos y el total se recalcula al instante */
(function () {
  'use strict';
  var form = document.getElementById('form-checkout');
  if (!form) { return; }

  var subtotal = parseFloat(form.dataset.subtotal);
  var descuento = 0;
  var dinero = function (n) { return 'S/ ' + n.toFixed(2).replace(/\B(?=(\d{3})+(?!\d))/g, ','); };

  function marcado(nombre) { var c = form.querySelector('input[name="' + nombre + '"]:checked'); return c ? c.value : ''; }

  function costoEnvio() {
    if (marcado('modalidad') !== 'DELIVERY') { return 0; }
    var op = form.querySelector('#idZona').selectedOptions[0];
    return op && op.dataset.costo ? parseFloat(op.dataset.costo) : 0;
  }

  function recalcular() {
    var envio = costoEnvio();
    var total = Math.max(0, subtotal - descuento + envio);
    document.getElementById('res-envio-fila').hidden = marcado('modalidad') !== 'DELIVERY';
    document.getElementById('res-envio').textContent = dinero(envio);
    document.getElementById('res-descuento-fila').hidden = descuento <= 0;
    document.getElementById('res-descuento').textContent = '- ' + dinero(descuento);
    document.getElementById('res-total').textContent = dinero(total);
  }

  function cambiarModalidad() {
    var m = marcado('modalidad');
    form.querySelectorAll('.bloque-modalidad').forEach(function (b) {
      var activo = b.dataset.modalidad === m;
      b.hidden = !activo;
      b.querySelectorAll('input, select, textarea').forEach(function (c) {
        c.disabled = !activo;
        if (c.dataset.requeridoEnModalidad) { c.required = activo; }
      });
    });
    recalcular();
  }

  function cambiarPago() {
    var p = marcado('metodoPago');
    form.querySelectorAll('.bloque-pago').forEach(function (b) {
      var activo = b.dataset.pago === p || (b.dataset.pago === 'CELULAR' && (p === 'YAPE' || p === 'PLIN'));
      b.hidden = !activo;
      b.querySelectorAll('input').forEach(function (c) { c.disabled = !activo; c.required = activo; });
    });
    var etiqueta = document.getElementById('etiqueta-celular');
    if (etiqueta) { etiqueta.textContent = p === 'PLIN' ? 'Celular con Plin' : 'Celular con Yape'; }
  }

  form.querySelectorAll('input[name="modalidad"]').forEach(function (r) { r.addEventListener('change', cambiarModalidad); });
  form.querySelectorAll('input[name="metodoPago"]').forEach(function (r) { r.addEventListener('change', cambiarPago); });
  form.querySelector('#idZona').addEventListener('change', recalcular);
  cambiarModalidad(); cambiarPago();

  /* ----- cupon ----- */
  var campoCupon = document.getElementById('cupon');
  var msg = document.getElementById('cupon-msg');
  document.getElementById('btn-cupon').addEventListener('click', function () {
    var codigo = campoCupon.value.trim();
    if (!codigo) { descuento = 0; msg.textContent = ''; recalcular(); return; }
    var datos = new URLSearchParams(); datos.set('accion', 'cupon'); datos.set('cupon', codigo);
    fetch(form.action, { method: 'POST', body: datos, credentials: 'same-origin',
      headers: { 'X-CSRF-Token': SF.csrf, 'X-Requested-With': 'fetch', 'Content-Type': 'application/x-www-form-urlencoded' } })
      .then(function (r) { return r.json(); })
      .then(function (d) {
        descuento = d.ok ? d.descuento : 0;
        msg.textContent = d.mensaje; msg.className = 'form-text ' + (d.ok ? 'text-success' : 'text-danger');
        recalcular();
      })
      .catch(function () { msg.textContent = 'No pudimos validar el cupón ahora.'; msg.className = 'form-text text-danger'; });
  });
  campoCupon.addEventListener('input', function () { descuento = 0; msg.textContent = ''; recalcular(); });

  /* ----- pago simulado: breve pantalla de "procesando" antes de enviar ----- */
  var enviado = false;
  form.addEventListener('submit', function (e) {
    var metodo = marcado('metodoPago');
    if (enviado || metodo === 'EFECTIVO' || !form.checkValidity()) { return; }
    e.preventDefault();
    var sup = document.getElementById('pago-procesando');
    document.getElementById('pago-metodo').textContent = { TARJETA: 'tarjeta', YAPE: 'Yape', PLIN: 'Plin' }[metodo];
    sup.classList.add('visible');
    setTimeout(function () { enviado = true; form.submit(); }, 1700);
  });
})();
