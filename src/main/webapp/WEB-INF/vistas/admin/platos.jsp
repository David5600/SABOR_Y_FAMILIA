<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<%@ include file="/WEB-INF/fragmentos/cabecera-admin.jspf" %>
<div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
	<form class="filtros-admin" method="get" action="${ctx}/admin/platos" data-auto-submit>
		<div class="row g-2 align-items-center">
			<div class="col-auto"><select class="form-select" name="cat" aria-label="Categoría"><option value="0">Todas las categorías</option><c:forEach var="c" items="${categorias}"><option value="${c.id}" ${cat == c.id ? 'selected' : ''}><c:out value="${c.nombre}"/></option></c:forEach></select></div>
			<div class="col-auto"><input class="form-control" name="q" maxlength="100" placeholder="Buscar plato" value="<c:out value='${q}'/>" aria-label="Buscar plato"></div>
			<div class="col-auto"><button class="btn btn-sf btn-sm" type="submit" data-multiple><i class="bi bi-search"></i></button></div>
		</div>
	</form>
	<a class="btn btn-sf" href="${ctx}/admin/platos?accion=nuevo"><i class="bi bi-plus-lg"></i> Nuevo plato</a>
</div>
<div class="panel-caja"><div class="table-responsive"><table class="table tabla-admin">
	<thead><tr><th>Foto</th><th>Plato</th><th>Categoría</th><th class="text-end">Precio</th><th class="text-center">Stock</th><th>Disponible</th><th></th></tr></thead>
	<tbody>
	<c:forEach var="p" items="${platos}"><tr>
		<td><sf:imagen ruta="${p.imagen}" alt="${p.nombre}" clase="miniatura-fila"/></td>
		<td><strong><c:out value="${p.nombre}"/></strong><c:if test="${p.destacado}"> <i class="bi bi-star-fill text-ambar" title="Destacado"></i></c:if><div class="small text-gris text-truncate" style="max-width:340px"><c:out value="${p.descripcion}"/></div></td>
		<td><c:out value="${p.categoria}"/></td><td class="text-end fw-600"><sf:precio valor="${p.precio}"/></td>
		<td class="text-center"><c:choose><c:when test="${p.stockActual == null}">—</c:when><c:otherwise><span class="${p.pocoStock ? 'text-danger fw-600' : ''}">${p.stockActual}</span></c:otherwise></c:choose></td>
		<td><form action="${ctx}/admin/platos" method="post" class="m-0"><%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="disponibilidad"><input type="hidden" name="id" value="${p.id}"><input type="hidden" name="cat" value="${cat}"><button class="badge-estado border-0 ${p.disponible ? 'estado-entregado' : 'estado-cancelado'}" type="submit" title="Clic para cambiar"><c:out value="${p.disponible ? 'Disponible' : 'No disponible'}"/></button></form></td>
		<td class="acciones"><a class="btn btn-icono btn-outline-secondary" href="${ctx}/admin/platos?accion=editar&amp;id=${p.id}" title="Editar" aria-label="Editar ${fn:escapeXml(p.nombre)}"><i class="bi bi-pencil"></i></a>
			<form class="d-inline" action="${ctx}/admin/platos" method="post" data-confirm="¿Eliminar “${fn:escapeXml(p.nombre)}”? Si ya tiene ventas solo se retirará de la carta."><%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="eliminar"><input type="hidden" name="id" value="${p.id}"><input type="hidden" name="cat" value="${cat}"><button class="btn btn-icono btn-outline-danger" type="submit" title="Eliminar" aria-label="Eliminar"><i class="bi bi-trash"></i></button></form></td></tr></c:forEach>
	<c:if test="${empty platos}"><tr><td colspan="7" class="tabla-vacia"><i class="bi bi-egg-fried"></i>No hay platos que coincidan.</td></tr></c:if>
	</tbody></table></div></div>
<%@ include file="/WEB-INF/fragmentos/pie-admin.jspf" %>
