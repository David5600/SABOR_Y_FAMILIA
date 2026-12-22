/* Carrito: al cambiar una cantidad se actualiza solo, sin pulsar un boton */
(function () {
  'use strict';
  document.querySelectorAll('form.js-cantidad').forEach(function (f) {
    var t;
    f.querySelector('input[name="cantidad"]').addEventListener('change', function () {
      clearTimeout(t);
      t = setTimeout(function () { f.requestSubmit(); }, 450);
    });
  });
})();
