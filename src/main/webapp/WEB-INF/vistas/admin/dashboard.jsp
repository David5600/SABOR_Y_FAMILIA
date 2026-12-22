<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<%@ include file="/WEB-INF/fragmentos/cabecera-admin.jspf" %>
<div class="row g-3 mb-4">
	<div class="col-6 col-xl-3"><a class="stat-card" href="${ctx}/admin/usuarios"><span class="icono ic-azul"><i class="bi bi-people"></i></span><div><div class="valor">${resumen.totalUsuarios}</div><div class="etiqueta">Clientes registrados</div></div></a></div>
	<div class="col-6 col-xl-3"><a class="stat-card" href="${ctx}/admin/trabajadores"><span class="icono ic-morado"><i class="bi bi-person-badge"></i></span><div><div class="valor">${resumen.totalTrabajadores}</div><div class="etiqueta">Trabajadores</div></div></a></div>
	<div class="col-6 col-xl-3"><a class="stat-card" href="${ctx}/admin/pedidos"><span class="icono ic-granate"><i class="bi bi-receipt"></i></span><div><div class="valor">${resumen.pedidosHoy}</div><div class="etiqueta">Pedidos de hoy</div></div></a></div>
	<div class="col-6 col-xl-3"><a class="stat-card" href="${ctx}/admin/pedidos?estado=PENDIENTE"><span class="icono ic-ambar"><i class="bi bi-hourglass-split"></i></span><div><div class="valor">${resumen.pedidosPendientes}</div><div class="etiqueta">Pedidos pendientes</div></div></a></div>
	<div class="col-6 col-xl-3"><a class="stat-card" href="${ctx}/admin/pedidos"><span class="icono ic-turquesa"><i class="bi bi-fire"></i></span><div><div class="valor">${resumen.pedidosEnCurso}</div><div class="etiqueta">Pedidos en curso</div></div></a></div>
	<div class="col-6 col-xl-3"><a class="stat-card" href="${ctx}/admin/pedidos?estado=ENTREGADO"><span class="icono ic-verde"><i class="bi bi-check2-all"></i></span><div><div class="valor">${resumen.pedidosCompletados}</div><div class="etiqueta">Pedidos completados</div></div></a></div>
	<div class="col-6 col-xl-3"><a class="stat-card" href="${ctx}/admin/pagos"><span class="icono ic-verde"><i class="bi bi-cash-stack"></i></span><div><div class="valor fs-4"><c:out value="${sf:dinero(resumen.ingresos)}"/></div><div class="etiqueta">Ingresos registrados · hoy <c:out value="${sf:dinero(resumen.ingresosHoy)}"/></div></div></a></div>
	<div class="col-6 col-xl-3"><a class="stat-card" href="${ctx}/admin/platos"><span class="icono ic-granate"><i class="bi bi-egg-fried"></i></span><div><div class="valor">${resumen.productosDisponibles}</div><div class="etiqueta">Productos disponibles</div></div></a></div>
	<div class="col-6 col-xl-3"><a class="stat-card" href="${ctx}/admin/inventario?bajo=1"><span class="icono ic-rojo"><i class="bi bi-exclamation-triangle"></i></span><div><div class="valor">${resumen.productosPocoStock}</div><div class="etiqueta">Con poca existencia</div></div></a></div>
	<div class="col-6 col-xl-3"><div class="stat-card"><span class="icono ic-azul"><i class="bi bi-wifi"></i></span><div><div class="valor">${conectados}</div><div class="etiqueta">Sesiones abiertas ahora</div></div></div></div>
</div>

<div class="row g-4 mb-4">
	<div class="col-lg-8"><div class="panel-caja h-100"><div class="cabecera"><h2>Ventas de los últimos 7 días</h2><a class="btn btn-sm btn-outline-secondary" href="${ctx}/admin/reportes">Ver reportes</a></div><div class="cuerpo">
		<c:set var="gId" value="graf-ventas"/><c:set var="gTipo" value="bar"/><c:set var="gFilas" value="${ventas7}"/><c:set var="gMonto" value="${true}"/><c:set var="gMoneda" value="true"/><c:set var="gHorizontal" value="false"/><c:set var="gTitulo" value="Ventas (S/)"/>
		<%@ include file="/WEB-INF/fragmentos/grafico.jspf" %></div></div></div>
	<div class="col-lg-4"><div class="panel-caja h-100"><div class="cabecera"><h2>Pedidos por modalidad (30 días)</h2></div><div class="cuerpo">
		<c:set var="gId" value="graf-modalidad"/><c:set var="gTipo" value="doughnut"/><c:set var="gFilas" value="${porModalidad}"/><c:set var="gMonto" value="${false}"/><c:set var="gMoneda" value="false"/><c:set var="gTitulo" value="Pedidos"/>
		<%@ include file="/WEB-INF/fragmentos/grafico.jspf" %></div></div></div>
</div>

<div class="row g-4">
	<div class="col-xl-8"><div class="panel-caja"><div class="cabecera"><h2>Pedidos recientes</h2><a class="btn btn-sm btn-outline-secondary" href="${ctx}/admin/pedidos">Ver todos</a></div>
		<div class="table-responsive"><table class="table tabla-admin"><thead><tr><th>Pedido</th><th>Cliente</th><th>Modalidad</th><th class="text-end">Total</th><th>Estado</th></tr></thead><tbody>
			<c:forEach var="p" items="${recientes}"><tr><td><a class="fw-600" href="${ctx}/admin/pedidos?id=${p.id}"><c:out value="${p.codigo}"/></a><div class="small text-gris"><c:out value="${sf:fechaHora(p.fechaPedido)}"/></div></td><td><c:out value="${p.cliente}"/></td><td><c:out value="${sf:etiquetaModalidad(p.modalidad)}"/></td><td class="text-end"><sf:precio valor="${p.total}"/></td><td><sf:estado valor="${p.estado}"/></td></tr></c:forEach>
			<c:if test="${empty recientes}"><tr><td colspan="5" class="tabla-vacia">Todavía no hay pedidos.</td></tr></c:if>
		</tbody></table></div></div></div>
	<div class="col-xl-4"><div class="panel-caja"><div class="cabecera"><h2>Productos con poca existencia</h2><a class="btn btn-sm btn-outline-secondary" href="${ctx}/admin/inventario?bajo=1">Inventario</a></div>
		<div class="table-responsive"><table class="table tabla-admin"><tbody>
			<c:forEach var="i" items="${pocoStock}"><tr><td><strong><c:out value="${i.nombre}"/></strong><div class="small text-gris"><c:out value="${i.categoria}"/></div></td><td class="text-end"><span class="badge-estado estado-cancelado">${i.stockActual} / mín. ${i.stockMinimo}</span></td></tr></c:forEach>
			<c:if test="${empty pocoStock}"><tr><td class="tabla-vacia"><i class="bi bi-check2-circle"></i>Todo el inventario está por encima del mínimo.</td></tr></c:if>
		</tbody></table></div></div></div>
</div>
<%@ include file="/WEB-INF/fragmentos/pie-admin.jspf" %>
