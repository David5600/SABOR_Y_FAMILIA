<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<%@ include file="/WEB-INF/fragmentos/cabecera-admin.jspf" %>
<div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
	<div><c:choose><c:when test="${item != null}"><h2 class="h5 m-0">Movimientos de <c:out value="${item.nombre}"/></h2><small class="text-gris">Existencias actuales: <strong>${item.stockActual}</strong> <c:out value="${item.unidad}"/></small></c:when><c:otherwise><h2 class="h5 m-0">Últimos 200 movimientos de todo el inventario</h2></c:otherwise></c:choose></div>
	<a class="btn btn-sf-outline btn-sm" href="${ctx}/admin/inventario"><i class="bi bi-arrow-left"></i> Volver al inventario</a>
</div>
<div class="panel-caja"><div class="table-responsive"><table class="table tabla-admin">
	<thead><tr><th>Fecha</th><th>Plato</th><th>Tipo</th><th class="text-end">Cantidad</th><th class="text-end">Stock resultante</th><th>Motivo</th><th>Registrado por</th></tr></thead>
	<tbody>
	<c:forEach var="m" items="${movimientos}"><tr>
		<td><c:out value="${sf:fechaHora(m.fecha)}"/></td><td><c:out value="${m.producto}"/></td>
		<td><span class="badge-estado ${m.tipo == 'ENTRADA' ? 'estado-entregado' : (m.tipo == 'SALIDA' ? 'estado-pendiente' : 'estado-confirmado')}">${m.tipo == 'ENTRADA' ? 'Entrada' : (m.tipo == 'SALIDA' ? 'Salida' : 'Ajuste')}</span></td>
		<td class="text-end">${m.cantidad}</td><td class="text-end fw-600">${m.stockResultante}</td>
		<td><c:out value="${m.motivo}"/><c:if test="${m.idPedido != null}"> <a class="small" href="${ctx}/admin/pedidos?id=${m.idPedido}">(ver pedido)</a></c:if></td><td><c:out value="${empty m.usuario ? 'Sistema' : m.usuario}"/></td></tr></c:forEach>
	<c:if test="${empty movimientos}"><tr><td colspan="7" class="tabla-vacia"><i class="bi bi-clock-history"></i>Todavía no hay movimientos.</td></tr></c:if>
	</tbody></table></div></div>
<%@ include file="/WEB-INF/fragmentos/pie-admin.jspf" %>
