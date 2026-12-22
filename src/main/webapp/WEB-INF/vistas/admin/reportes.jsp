<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<%@ include file="/WEB-INF/fragmentos/cabecera-admin.jspf" %>
<form class="filtros-admin mb-4" method="get" action="${ctx}/admin/reportes">
	<div class="row g-2 align-items-end">
		<div class="col-6 col-md-3"><label class="form-label small" for="desde">Desde</label><input class="form-control" id="desde" type="date" name="desde" value="${desde}" max="${hoy}"></div>
		<div class="col-6 col-md-3"><label class="form-label small" for="hasta">Hasta</label><input class="form-control" id="hasta" type="date" name="hasta" value="${hasta}" max="${hoy}"></div>
		<div class="col-md-2"><button class="btn btn-sf btn-sm w-100" type="submit" data-multiple><i class="bi bi-arrow-repeat"></i> Ver reporte</button></div>
		<div class="col-md-4 d-flex gap-2 justify-content-md-end flex-wrap">
			<a class="btn btn-outline-secondary btn-sm" href="${ctx}/admin/reportes?desde=${desde}&amp;hasta=${hasta}&amp;csv=ventas"><i class="bi bi-filetype-csv"></i> Ventas</a>
			<a class="btn btn-outline-secondary btn-sm" href="${ctx}/admin/reportes?desde=${desde}&amp;hasta=${hasta}&amp;csv=productos"><i class="bi bi-filetype-csv"></i> Productos</a>
			<a class="btn btn-outline-secondary btn-sm" href="${ctx}/admin/reportes?desde=${desde}&amp;hasta=${hasta}&amp;csv=pedidos"><i class="bi bi-filetype-csv"></i> Pedidos</a>
		</div>
	</div>
</form>
<div class="row g-3 mb-4">
	<div class="col-6 col-xl-3"><div class="stat-card"><span class="icono ic-verde"><i class="bi bi-cash-coin"></i></span><div><div class="valor fs-4"><c:out value="${sf:dinero(resumen.ventas)}"/></div><div class="etiqueta">Ventas (sin cancelados)</div></div></div></div>
	<div class="col-6 col-xl-3"><div class="stat-card"><span class="icono ic-granate"><i class="bi bi-receipt"></i></span><div><div class="valor">${resumen.pedidos}</div><div class="etiqueta">Pedidos en el periodo</div></div></div></div>
	<div class="col-6 col-xl-3"><div class="stat-card"><span class="icono ic-ambar"><i class="bi bi-graph-up"></i></span><div><div class="valor fs-4"><c:out value="${sf:dinero(resumen.ticketPromedio)}"/></div><div class="etiqueta">Ticket promedio</div></div></div></div>
	<div class="col-6 col-xl-3"><div class="stat-card"><span class="icono ic-rojo"><i class="bi bi-x-circle"></i></span><div><div class="valor">${resumen.cancelados}</div><div class="etiqueta">Cancelados · ${resumen.entregados} entregados</div></div></div></div>
</div>
<div class="row g-4 mb-4">
	<div class="col-lg-8"><div class="panel-caja h-100"><div class="cabecera"><h2>Ventas por día</h2></div><div class="cuerpo">
		<c:set var="gId" value="graf-diario"/><c:set var="gTipo" value="line"/><c:set var="gFilas" value="${ventasDiarias}"/><c:set var="gMonto" value="${true}"/><c:set var="gMoneda" value="true"/><c:set var="gHorizontal" value="false"/><c:set var="gTitulo" value="Ventas (S/)"/>
		<%@ include file="/WEB-INF/fragmentos/grafico.jspf" %></div></div></div>
	<div class="col-lg-4"><div class="panel-caja h-100"><div class="cabecera"><h2>Pedidos por modalidad</h2></div><div class="cuerpo">
		<c:set var="gId" value="graf-modalidad"/><c:set var="gTipo" value="doughnut"/><c:set var="gFilas" value="${porModalidad}"/><c:set var="gMonto" value="${false}"/><c:set var="gMoneda" value="false"/><c:set var="gTitulo" value="Pedidos"/>
		<%@ include file="/WEB-INF/fragmentos/grafico.jspf" %></div></div></div>
	<div class="col-lg-6"><div class="panel-caja h-100"><div class="cabecera"><h2>Ingresos por método de pago</h2></div><div class="cuerpo">
		<c:set var="gId" value="graf-metodo"/><c:set var="gTipo" value="doughnut"/><c:set var="gFilas" value="${porMetodo}"/><c:set var="gMonto" value="${true}"/><c:set var="gMoneda" value="true"/><c:set var="gTitulo" value="Monto (S/)"/>
		<%@ include file="/WEB-INF/fragmentos/grafico.jspf" %></div></div></div>
	<div class="col-lg-6"><div class="panel-caja h-100"><div class="cabecera"><h2>Ventas por categoría</h2></div><div class="cuerpo">
		<c:set var="gId" value="graf-categoria"/><c:set var="gTipo" value="bar"/><c:set var="gFilas" value="${porCategoria}"/><c:set var="gMonto" value="${true}"/><c:set var="gMoneda" value="true"/><c:set var="gHorizontal" value="true"/><c:set var="gTitulo" value="Monto (S/)"/>
		<%@ include file="/WEB-INF/fragmentos/grafico.jspf" %></div></div></div>
</div>
<div class="panel-caja"><div class="cabecera"><h2>Los 10 platos más vendidos</h2></div><div class="table-responsive"><table class="table tabla-admin">
	<thead><tr><th>#</th><th>Plato</th><th class="text-end">Unidades</th><th class="text-end">Monto</th></tr></thead><tbody>
	<c:forEach var="f" items="${topProductos}" varStatus="s"><tr><td>${s.count}</td><td><strong><c:out value="${f.etiqueta}"/></strong></td><td class="text-end">${f.cantidad}</td><td class="text-end fw-600"><sf:precio valor="${f.monto}"/></td></tr></c:forEach>
	<c:if test="${empty topProductos}"><tr><td colspan="4" class="tabla-vacia">Sin ventas en este periodo.</td></tr></c:if>
</tbody></table></div></div>
<%@ include file="/WEB-INF/fragmentos/pie-admin.jspf" %>
