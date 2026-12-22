/* Boton "Imprimir comprobante" (sin manejadores en linea) */
(function () {
  'use strict';
  var b = document.getElementById('btn-imprimir');
  if (b) { b.addEventListener('click', function () { window.print(); }); }
})();
