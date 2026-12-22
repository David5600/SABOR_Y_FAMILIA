<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<%@ include file="/WEB-INF/fragmentos/cabecera-admin.jspf" %>
<div class="alert alert-info"><i class="bi bi-info-circle me-1"></i> Todos los pagos son <strong>simulados</strong>: no hay conexión con bancos ni billeteras y no se guardan datos de tarjetas.</div>
<form class="filtros-admin mb-3" method="get" action="${ctx}/admin/pagos" data-auto-submit>
	<div class="row g-2 align-items-end">
		<div class="col-6 col-md-3"><label class="form-label small" for="metodo">Método</label><select class="form-select" id="metodo" name="metodo"><option value="">Todos</option><c:forEach var="m" items="${metodos}"><option value="${m.codigo}" ${fmetodo == m.codigo ? 'selected' : ''}><c:out value="${m.etiqueta}"/></option></c:forEach></select></div>
		<div class="col-6 col-md-3"><label class="form-label small" for="estado">Estado</label><select class="form-select" id="estado" name="estado"><option value="">Todos</option><c:forEach var="e" items="${estados}"><option value="${e.codigo}" ${festado == e.codigo ? 'selected' : ''}><c:out value="${e.etiqueta}"/></option></c:forEach></select></div>
		<div class="col-6 col-md-2"><label class="form-label small" for="desde">Desde</label><input class="form-control" id="desde" type="date" name="desde" value="${fdesde}"></div>
		<div class="col-6 col-md-2"><label class="form-label small" for="hasta">Hasta</label><input class="form-control" id="hasta" type="date" name="hasta" value="${fhasta}"></div>
		<div class="col-md-2 d-flex gap-2"><button class="btn btn-sf btn-sm flex-grow-1" type="submit" data-multiple>Filtrar</button><a class="btn btn-outline-secondary btn-sm" href="${ctx}/admin/pagos" aria-label="Limpiar"><i class="bi bi-x-lg"></i></a></div>
	</div>
</form>
<c:set var="sumaPagado" value="0"/>
<div class="panel-caja"><div class="table-responsive"><table class="table tabla-admin">
	<thead><tr><th>Código de operación</th><th>Pedido</th><th>Cliente</th><th>Método</th><th>Fecha</th><th class="text-end">Importe</th><th>Estado</th><th></th></tr></thead>
	<tbody>
	<c:forEach var="g" items="${pagos}"><tr>
		<td><span class="codigo-operacion"><c:out value="${g.codigoOperacion}"/></span><c:if test="${not empty g.referencia}"><div class="small text-gris"><c:out value="${g.referencia}"/></div></c:if></td>
		<td><a href="${ctx}/admin/pedidos?id=${g.idPedido}"><c:out value="${g.codigoPedido}"/></a></td><td><c:out value="${g.cliente}"/></td>
		<td><i class="bi ${sf:iconoMetodo(g.metodo)} me-1"></i><c:out value="${sf:etiquetaMetodo(g.metodo)}"/></td>
		<td><c:out value="${sf:fechaHora(g.fechaRegistro)}"/></td><td class="text-end fw-600"><sf:precio valor="${g.importe}"/></td><td><sf:estado valor="${g.estado}" tipo="pago"/></td>
		<td class="acciones">
			<c:if test="${g.estado == 'PENDIENTE'}"><form class="d-inline" action="${ctx}/admin/pagos" method="post" data-confirm="¿Marcar este pago como cobrado?"><%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="id" value="${g.id}"><input type="hidden" name="estado" value="PAGADO"><button class="btn btn-sm btn-sf" type="submit">Marcar pagado</button></form></c:if>
			<c:if test="${g.estado != 'ANULADO'}"><form class="d-inline" action="${ctx}/admin/pagos" method="post" data-confirm="¿Anular este pago?"><%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="id" value="${g.id}"><input type="hidden" name="estado" value="ANULADO"><button class="btn btn-sm btn-outline-danger" type="submit">Anular</button></form></c:if>
		</td></tr></c:forEach>
	<c:if test="${empty pagos}"><tr><td colspan="8" class="tabla-vacia"><i class="bi bi-credit-card"></i>No hay pagos con esos filtros.</td></tr></c:if>
	</tbody></table></div></div>
<%@ include file="/WEB-INF/fragmentos/pie-admin.jspf" %>
