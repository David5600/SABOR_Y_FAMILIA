<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<%@ include file="/WEB-INF/fragmentos/cabecera-admin.jspf" %>
<div class="d-flex justify-content-end mb-3"><a class="btn btn-sf" href="${ctx}/admin/promociones?accion=nueva"><i class="bi bi-plus-lg"></i> Nueva promoción</a></div>
<div class="panel-caja"><div class="table-responsive"><table class="table tabla-admin">
	<thead><tr><th>Imagen</th><th>Promoción</th><th>Cupón</th><th>Descuento</th><th>Compra mín.</th><th>Vigencia</th><th>Estado</th><th></th></tr></thead>
	<tbody>
	<c:forEach var="p" items="${promociones}"><tr>
		<td><sf:imagen ruta="${p.imagen}" alt="${p.titulo}" clase="miniatura-fila"/></td>
		<td><strong><c:out value="${p.titulo}"/></strong><div class="small text-gris text-truncate" style="max-width:280px"><c:out value="${p.descripcion}"/></div></td>
		<td><span class="cupon py-0"><c:out value="${p.codigo}"/></span></td>
		<td class="fw-600"><c:out value="${p.etiquetaDescuento}"/></td><td><sf:precio valor="${p.minimoCompra}"/></td>
		<td class="small"><c:out value="${sf:fecha(p.fechaInicio)}"/> – <c:out value="${sf:fecha(p.fechaFin)}"/></td>
		<td><form class="d-inline" action="${ctx}/admin/promociones" method="post"><%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="estado"><input type="hidden" name="id" value="${p.id}"><button class="badge-estado border-0 ${p.vigente ? 'estado-entregado' : (p.activa ? 'estado-pendiente' : 'estado-inactivo')}" type="submit" title="Clic para activar o desactivar">${p.vigente ? 'Vigente' : (p.activa ? 'Fuera de fechas' : 'Desactivada')}</button></form></td>
		<td class="acciones"><a class="btn btn-icono btn-outline-secondary" href="${ctx}/admin/promociones?accion=editar&amp;id=${p.id}" aria-label="Editar"><i class="bi bi-pencil"></i></a>
			<form class="d-inline" action="${ctx}/admin/promociones" method="post" data-confirm="¿Eliminar la promoción “${fn:escapeXml(p.titulo)}”?"><%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="eliminar"><input type="hidden" name="id" value="${p.id}"><button class="btn btn-icono btn-outline-danger" type="submit" aria-label="Eliminar"><i class="bi bi-trash"></i></button></form></td></tr></c:forEach>
	<c:if test="${empty promociones}"><tr><td colspan="8" class="tabla-vacia"><i class="bi bi-megaphone"></i>Aún no hay promociones.</td></tr></c:if>
	</tbody></table></div></div>
<%@ include file="/WEB-INF/fragmentos/pie-admin.jspf" %>
