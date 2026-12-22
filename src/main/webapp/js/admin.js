/* Panel de administracion: menu lateral, graficos, vista previa de fotos y filtro de tablas */
(function () {
  'use strict';

  /* ----- menu lateral en pantallas pequenas ----- */
  var lateral = document.querySelector('.admin-lateral');
  var cortina = document.querySelector('.admin-cortina');
  var boton = document.getElementById('btn-menu-admin');
  function alternar(abrir) {
    lateral.classList.toggle('abierto', abrir);
    cortina.classList.toggle('visible', abrir);
  }
  if (boton && lateral) {
    boton.addEventListener('click', function () { alternar(!lateral.classList.contains('abierto')); });
    cortina.addEventListener('click', function () { alternar(false); });
  }

  /* ----- vista previa de la foto antes de subirla ----- */
  document.querySelectorAll('input[type="file"][data-preview]').forEach(function (inp) {
    inp.addEventListener('change', function () {
      var destino = document.getElementById(inp.dataset.preview);
      var f = inp.files && inp.files[0];
      if (!f || !destino) { return; }
      if (f.size > 3 * 1024 * 1024) { alert('La imagen supera los 3 MB permitidos.'); inp.value = ''; return; }
      var lector = new FileReader();
      lector.onload = function (e) { destino.src = e.target.result; };
      lector.readAsDataURL(f);
    });
  });

  /* ----- filtro rapido sobre la tabla visible ----- */
  document.querySelectorAll('input[data-filtro-tabla]').forEach(function (inp) {
    var tabla = document.querySelector(inp.dataset.filtroTabla);
    if (!tabla) { return; }
    inp.addEventListener('input', function () {
      var q = inp.value.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '');
      tabla.querySelectorAll('tbody tr').forEach(function (tr) {
        var t = tr.textContent.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '');
        tr.hidden = q && t.indexOf(q) === -1;
      });
    });
  });

  /* ----- graficos (Chart.js incluido en js/vendor) ----- */
  if (!window.Chart) { return; }
  var colores = ['#8e1b1b', '#e0a030', '#2e7d4f', '#1e7f9c', '#7d3c98', '#d4668f', '#b8860b', '#6b8e23'];
  Chart.defaults.font.family = 'Poppins, system-ui, sans-serif';
  Chart.defaults.color = '#6f625a';
  document.querySelectorAll('canvas[data-chart]').forEach(function (c) {
    var etiquetas = c.dataset.labels ? c.dataset.labels.split('|') : [];
    var valores = c.dataset.values ? c.dataset.values.split(',').map(Number) : [];
    var tipo = c.dataset.chart;
    var moneda = c.dataset.moneda === 'true';
    var circular = tipo === 'doughnut';
    new Chart(c, {
      type: tipo,
      data: { labels: etiquetas, datasets: [{
        label: c.dataset.titulo || '', data: valores,
        backgroundColor: circular ? colores : (tipo === 'line' ? 'rgba(142,27,27,.12)' : '#8e1b1b'),
        borderColor: circular ? '#fff' : '#8e1b1b', borderWidth: circular ? 3 : 2,
        borderRadius: tipo === 'bar' ? 8 : 0, fill: tipo === 'line', tension: .35, pointRadius: tipo === 'line' ? 4 : 0
      }] },
      options: {
        responsive: true, maintainAspectRatio: false, indexAxis: c.dataset.horizontal === 'true' ? 'y' : 'x',
        plugins: { legend: { display: circular, position: 'bottom' },
          tooltip: { callbacks: { label: function (ctx) { var v = ctx.raw;
            return ' ' + (circular ? ctx.label + ': ' : '') + (moneda ? 'S/ ' + Number(v).toFixed(2) : v); } } } },
        scales: circular ? {} : { y: { beginAtZero: true, grid: { color: '#f0e8da' } }, x: { grid: { display: false } } }
      }
    });
  });
})();
