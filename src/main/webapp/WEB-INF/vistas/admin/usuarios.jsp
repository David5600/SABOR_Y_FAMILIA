<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<%@ include file="/WEB-INF/fragmentos/cabecera-admin.jspf" %>
<div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
	<form class="filtros-admin d-flex gap-2" method="get" action="${ctx}/admin/usuarios"><input class="form-control" name="q" maxlength="80" placeholder="Buscar por nombre o correo" value="<c:out value='${q}'/>" aria-label="Buscar cliente"><button class="btn btn-sf btn-sm" type="submit" data-multiple><i class="bi bi-search"></i></button><c:if test="${not empty q}"><a class="btn btn-outline-secondary btn-sm" href="${ctx}/admin/usuarios" aria-label="Limpiar"><i class="bi bi-x-lg"></i></a></c:if></form>
	<a class="btn btn-sf" href="${ctx}/admin/usuarios?accion=nuevo"><i class="bi bi-plus-lg"></i> Nuevo cliente</a>
</div>
<div class="panel-caja"><div class="table-responsive"><table class="table tabla-admin">
	<thead><tr><th>Cliente</th><th>Correo</th><th>Teléfono</th><th>Registro</th><th>Último acceso</th><th>Estado</th><th></th></tr></thead>
	<tbody>
	<c:forEach var="u" items="${usuarios}"><tr>
		<td><div class="d-flex align-items-center gap-2"><span class="avatar"><c:out value="${sf:iniciales(u.nombreCompleto)}"/></span><strong><c:out value="${u.nombreCompleto}"/></strong></div></td>
		<td><c:out value="${u.correo}"/></td><td><c:out value="${u.telefono}"/></td>
		<td><c:out value="${sf:fecha(u.fechaRegistro)}"/></td><td><c:out value="${empty u.ultimoAcceso ? '—' : sf:fechaHora(u.ultimoAcceso)}"/></td>
		<td><span class="badge-estado ${u.estado ? 'estado-entregado' : 'estado-inactivo'}">${u.estado ? 'Activo' : 'Desactivado'}</span></td>
		<td class="acciones">
			<a class="btn btn-icono btn-outline-secondary" href="${ctx}/admin/usuarios?accion=editar&amp;id=${u.id}" title="Editar" aria-label="Editar"><i class="bi bi-pencil"></i></a>
			<form class="d-inline" action="${ctx}/admin/usuarios" method="post"><%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="estado"><input type="hidden" name="id" value="${u.id}"><button class="btn btn-icono btn-outline-secondary" type="submit" title="${u.estado ? 'Desactivar' : 'Activar'}" aria-label="${u.estado ? 'Desactivar' : 'Activar'}"><i class="bi ${u.estado ? 'bi-toggle-on' : 'bi-toggle-off'}"></i></button></form>
			<form class="d-inline" action="${ctx}/admin/usuarios" method="post" data-confirm="¿Eliminar a este cliente? Solo es posible si no tiene pedidos."><%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="eliminar"><input type="hidden" name="id" value="${u.id}"><button class="btn btn-icono btn-outline-danger" type="submit" title="Eliminar" aria-label="Eliminar"><i class="bi bi-trash"></i></button></form>
		</td></tr></c:forEach>
	<c:if test="${empty usuarios}"><tr><td colspan="7" class="tabla-vacia"><i class="bi bi-people"></i>No hay clientes que coincidan.</td></tr></c:if>
	</tbody></table></div></div>
<%@ include file="/WEB-INF/fragmentos/pie-admin.jspf" %>
