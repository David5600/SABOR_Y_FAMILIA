<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<%@ include file="/WEB-INF/fragmentos/cabecera-admin.jspf" %>
<form class="filtros-admin mb-3" method="get" action="${ctx}/admin/pedidos" data-auto-submit>
	<div class="row g-2 align-items-end">
		<div class="col-6 col-md-2"><label class="form-label small" for="estado">Estado</label><select class="form-select" id="estado" name="estado"><option value="">Todos</option><c:forEach var="e" items="${estados}"><option value="${e.codigo}" ${festado == e.codigo ? 'selected' : ''}><c:out value="${e.etiqueta}"/></option></c:forEach></select></div>
		<div class="col-6 col-md-2"><label class="form-label small" for="modalidad">Modalidad</label><select class="form-select" id="modalidad" name="modalidad"><option value="">Todas</option><c:forEach var="m" items="${modalidades}"><option value="${m.codigo}" ${fmodalidad == m.codigo ? 'selected' : ''}><c:out value="${m.etiqueta}"/></option></c:forEach></select></div>
		<div class="col-6 col-md-2"><label class="form-label small" for="desde">Desde</label><input class="form-control" id="desde" type="date" name="desde" value="${fdesde}"></div>
		<div class="col-6 col-md-2"><label class="form-label small" for="hasta">Hasta</label><input class="form-control" id="hasta" type="date" name="hasta" value="${fhasta}"></div>
		<div class="col-md-2"><label class="form-label small" for="q">Código o cliente</label><input class="form-control" id="q" name="q" maxlength="80" value="<c:out value='${q}'/>"></div>
		<div class="col-md-2 d-flex gap-2"><button class="btn btn-sf btn-sm flex-grow-1" type="submit" data-multiple><i class="bi bi-search"></i> Filtrar</button><a class="btn btn-outline-secondary btn-sm" href="${ctx}/admin/pedidos" aria-label="Limpiar"><i class="bi bi-x-lg"></i></a></div>
	</div>
</form>
<div class="panel-caja"><div class="table-responsive"><table class="table tabla-admin">
	<thead><tr><th>Pedido</th><th>Cliente</th><th>Modalidad</th><th class="text-center">Platos</th><th>Pago</th><th class="text-end">Total</th><th>Estado</th><th></th></tr></thead>
	<tbody>
	<c:forEach var="p" items="${pedidos}"><tr>
		<td><a class="fw-600" href="${ctx}/admin/pedidos?id=${p.id}"><c:out value="${p.codigo}"/></a><div class="small text-gris"><c:out value="${sf:fechaHora(p.fechaPedido)}"/></div></td>
		<td><c:out value="${p.cliente}"/><div class="small text-gris"><c:out value="${p.telefonoCliente}"/></div></td>
		<td><i class="bi ${sf:iconoModalidad(p.modalidad)} text-granate me-1"></i><c:out value="${sf:etiquetaModalidad(p.modalidad)}"/><c:if test="${p.numeroMesa != null}"> · Mesa ${p.numeroMesa}</c:if></td>
		<td class="text-center">${p.items}</td>
		<td><c:out value="${sf:etiquetaMetodo(p.metodoPago)}"/><div><sf:estado valor="${p.estadoPago}" tipo="pago"/></div></td>
		<td class="text-end fw-600"><sf:precio valor="${p.total}"/></td><td><sf:estado valor="${p.estado}"/></td>
		<td class="acciones"><a class="btn btn-icono btn-outline-secondary" href="${ctx}/admin/pedidos?id=${p.id}" title="Ver y gestionar" aria-label="Ver pedido"><i class="bi bi-eye"></i></a></td></tr></c:forEach>
	<c:if test="${empty pedidos}"><tr><td colspan="8" class="tabla-vacia"><i class="bi bi-receipt"></i>No hay pedidos con esos filtros.</td></tr></c:if>
	</tbody></table></div></div>
<%@ include file="/WEB-INF/fragmentos/pie-admin.jspf" %>
