<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<%@ include file="/WEB-INF/fragmentos/cabecera-admin.jspf" %>
<div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
	<form class="filtros-admin d-flex gap-2 align-items-center" method="get" action="${ctx}/admin/inventario" data-auto-submit>
		<input class="form-control" name="q" maxlength="100" placeholder="Buscar plato" value="<c:out value='${q}'/>" aria-label="Buscar plato">
		<div class="form-check form-switch m-0 text-nowrap"><input class="form-check-input" type="checkbox" role="switch" id="bajo" name="bajo" value="1" ${bajo ? 'checked' : ''}><label class="form-check-label small" for="bajo">Solo con poca existencia</label></div>
		<button class="btn btn-sf btn-sm" type="submit" data-multiple><i class="bi bi-search"></i></button>
	</form>
	<a class="btn btn-outline-secondary" href="${ctx}/admin/inventario?accion=movimientos"><i class="bi bi-clock-history"></i> Historial de movimientos</a>
</div>
<div class="panel-caja"><div class="table-responsive"><table class="table tabla-admin align-middle">
	<thead><tr><th>Plato</th><th>Categoría</th><th style="min-width:160px">Existencias</th><th>Registrar movimiento</th><th>Mínimo</th><th></th></tr></thead>
	<tbody>
	<c:forEach var="i" items="${items}"><tr>
		<td><strong><c:out value="${i.nombre}"/></strong></td><td class="text-gris"><c:out value="${i.categoria}"/></td>
		<td><div class="d-flex align-items-center gap-2"><strong class="${i.bajo ? 'text-danger' : ''}">${i.stockActual}</strong><small class="text-gris"><c:out value="${i.unidad}"/></small><c:if test="${i.bajo}"><span class="badge-estado estado-cancelado">Poco stock</span></c:if></div>
			<div class="barra-stock mt-1 ${i.bajo ? 'bajo' : ''}"><span style="width:${i.stockMinimo == 0 ? 100 : (i.stockActual * 100 / (i.stockMinimo * 4) > 100 ? 100 : i.stockActual * 100 / (i.stockMinimo * 4))}%"></span></div></td>
		<td><form class="d-flex gap-1" action="${ctx}/admin/inventario" method="post"><%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="movimiento"><input type="hidden" name="id" value="${i.idProducto}"><input type="hidden" name="bajo" value="${bajo ? 1 : 0}">
			<select class="form-select form-select-sm" style="width:112px" name="tipo" aria-label="Tipo de movimiento"><c:forEach var="t" items="${tipos}"><option value="${t.codigo}"><c:out value="${fn:substringBefore(t.etiqueta, ' (')}"/></option></c:forEach></select>
			<input class="form-control form-control-sm" style="width:76px" type="number" name="cantidad" min="0" max="100000" placeholder="Cant." required aria-label="Cantidad">
			<input class="form-control form-control-sm" style="width:130px" name="motivo" maxlength="150" placeholder="Motivo" aria-label="Motivo">
			<button class="btn btn-sm btn-sf" type="submit" aria-label="Registrar movimiento"><i class="bi bi-check-lg"></i></button></form></td>
		<td><form class="d-flex gap-1" action="${ctx}/admin/inventario" method="post"><%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="minimo"><input type="hidden" name="id" value="${i.idProducto}"><input type="hidden" name="unidad" value="<c:out value='${i.unidad}'/>">
			<input class="form-control form-control-sm" style="width:72px" type="number" name="stockMinimo" min="0" max="100000" value="${i.stockMinimo}" required aria-label="Stock mínimo"><button class="btn btn-sm btn-outline-secondary" type="submit" aria-label="Guardar mínimo"><i class="bi bi-save"></i></button></form></td>
		<td class="acciones"><a class="btn btn-icono btn-outline-secondary" href="${ctx}/admin/inventario?accion=movimientos&amp;id=${i.idProducto}" title="Ver movimientos" aria-label="Ver movimientos"><i class="bi bi-clock-history"></i></a></td></tr></c:forEach>
	<c:if test="${empty items}"><tr><td colspan="6" class="tabla-vacia"><i class="bi bi-boxes"></i>No hay platos en el inventario con ese filtro.</td></tr></c:if>
	</tbody></table></div></div>
<%@ include file="/WEB-INF/fragmentos/pie-admin.jspf" %>
