<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<%@ include file="/WEB-INF/fragmentos/cabecera-admin.jspf" %>
<div class="row g-4">
	<div class="col-xl-8"><div class="panel-caja">
		<div class="cabecera"><h2>Envíos a domicilio</h2>
			<form class="d-flex gap-2 align-items-center" method="get" action="${ctx}/admin/delivery" data-auto-submit>
				<select class="form-select form-select-sm" name="zona" aria-label="Filtrar por zona"><option value="0">Todas las zonas</option><c:forEach var="z" items="${zonas}"><option value="${z.id}" ${fzona == z.id ? 'selected' : ''}><c:out value="${z.nombre}"/></option></c:forEach></select>
				<select class="form-select form-select-sm" name="ver" aria-label="Mostrar"><option value="activos">En curso</option><option value="todos" ${todos ? 'selected' : ''}>Todos</option></select>
			</form></div>
		<div class="table-responsive"><table class="table tabla-admin"><thead><tr><th>Pedido</th><th>Cliente</th><th>Dirección</th><th>Zona</th><th class="text-end">Envío</th><th>Estado</th></tr></thead><tbody>
			<c:forEach var="e" items="${envios}"><tr>
				<td><a class="fw-600" href="${ctx}/admin/pedidos?id=${e.idPedido}"><c:out value="${e.codigo}"/></a><div class="small text-gris"><c:out value="${sf:fechaHora(e.fechaPedido)}"/></div></td>
				<td><c:out value="${e.cliente}"/><div class="small text-gris"><i class="bi bi-telephone"></i> <c:out value="${e.telefono}"/></div></td>
				<td><c:out value="${e.direccion}"/><c:if test="${not empty e.referencia}"><div class="small text-gris"><c:out value="${e.referencia}"/></div></c:if></td>
				<td><c:out value="${e.zona}"/></td><td class="text-end"><sf:precio valor="${e.costoEnvio}"/></td><td><sf:estado valor="${e.estado}"/></td></tr></c:forEach>
			<c:if test="${empty envios}"><tr><td colspan="6" class="tabla-vacia"><i class="bi bi-bicycle"></i>No hay envíos para mostrar.</td></tr></c:if>
		</tbody></table></div></div></div>
	<div class="col-xl-4"><div class="panel-caja">
		<div class="cabecera"><h2>Zonas y tarifas</h2><a class="btn btn-sm btn-sf" href="${ctx}/admin/delivery?accion=nueva"><i class="bi bi-plus-lg"></i> Nueva</a></div>
		<div class="table-responsive"><table class="table tabla-admin"><tbody>
			<c:forEach var="z" items="${zonas}"><tr>
				<td><strong><c:out value="${z.nombre}"/></strong><div class="small text-gris">~${z.tiempoEstimadoMin} min</div></td>
				<td class="text-end fw-600"><sf:precio valor="${z.costoEnvio}"/></td>
				<td class="text-end"><form class="d-inline" action="${ctx}/admin/delivery" method="post"><%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="estado"><input type="hidden" name="id" value="${z.id}"><button class="badge-estado border-0 ${z.activa ? 'estado-entregado' : 'estado-inactivo'}" type="submit" title="Clic para cambiar">${z.activa ? 'Activa' : 'Inactiva'}</button></form></td>
				<td class="acciones"><a class="btn btn-icono btn-outline-secondary" href="${ctx}/admin/delivery?accion=editar&amp;id=${z.id}" aria-label="Editar zona"><i class="bi bi-pencil"></i></a>
					<form class="d-inline" action="${ctx}/admin/delivery" method="post" data-confirm="¿Eliminar la zona ${fn:escapeXml(z.nombre)}?"><%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="eliminar"><input type="hidden" name="id" value="${z.id}"><button class="btn btn-icono btn-outline-danger" type="submit" aria-label="Eliminar zona"><i class="bi bi-trash"></i></button></form></td></tr></c:forEach>
		</tbody></table></div></div></div>
</div>
<%@ include file="/WEB-INF/fragmentos/pie-admin.jspf" %>
