<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<%@ include file="/WEB-INF/fragmentos/cabecera-admin.jspf" %>
<div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
	<form class="filtros-admin d-flex gap-2" method="get" action="${ctx}/admin/trabajadores"><input class="form-control" name="q" maxlength="80" placeholder="Nombre, correo o DNI" value="<c:out value='${q}'/>" aria-label="Buscar trabajador"><button class="btn btn-sf btn-sm" type="submit" data-multiple><i class="bi bi-search"></i></button><c:if test="${not empty q}"><a class="btn btn-outline-secondary btn-sm" href="${ctx}/admin/trabajadores" aria-label="Limpiar"><i class="bi bi-x-lg"></i></a></c:if></form>
	<a class="btn btn-sf" href="${ctx}/admin/trabajadores?accion=nuevo"><i class="bi bi-plus-lg"></i> Nuevo trabajador</a>
</div>
<div class="panel-caja"><div class="table-responsive"><table class="table tabla-admin">
	<thead><tr><th>Trabajador</th><th>DNI</th><th>Correo</th><th>Teléfono</th><th>Turno</th><th>Ingreso</th><th>Estado</th><th></th></tr></thead>
	<tbody>
	<c:forEach var="t" items="${trabajadores}"><tr>
		<td><div class="d-flex align-items-center gap-2"><span class="avatar"><c:out value="${sf:iniciales(t.usuario.nombreCompleto)}"/></span><strong><c:out value="${t.usuario.nombreCompleto}"/></strong></div></td>
		<td><c:out value="${t.dni}"/></td><td><c:out value="${t.usuario.correo}"/></td><td><c:out value="${t.usuario.telefono}"/></td>
		<td><c:out value="${sf:etiquetaTurno(t.turno)}"/></td><td><c:out value="${sf:fecha(t.fechaIngreso)}"/></td>
		<td><span class="badge-estado ${t.usuario.estado ? 'estado-entregado' : 'estado-inactivo'}">${t.usuario.estado ? 'Activo' : 'Desactivado'}</span></td>
		<td class="acciones">
			<a class="btn btn-icono btn-outline-secondary" href="${ctx}/admin/trabajadores?accion=editar&amp;id=${t.idTrabajador}" title="Editar" aria-label="Editar"><i class="bi bi-pencil"></i></a>
			<form class="d-inline" action="${ctx}/admin/trabajadores" method="post"><%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="estado"><input type="hidden" name="id" value="${t.idTrabajador}"><button class="btn btn-icono btn-outline-secondary" type="submit" title="${t.usuario.estado ? 'Desactivar' : 'Activar'}" aria-label="${t.usuario.estado ? 'Desactivar' : 'Activar'}"><i class="bi ${t.usuario.estado ? 'bi-toggle-on' : 'bi-toggle-off'}"></i></button></form>
			<form class="d-inline" action="${ctx}/admin/trabajadores" method="post" data-confirm="¿Eliminar a este trabajador y su cuenta?"><%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="eliminar"><input type="hidden" name="id" value="${t.idTrabajador}"><button class="btn btn-icono btn-outline-danger" type="submit" title="Eliminar" aria-label="Eliminar"><i class="bi bi-trash"></i></button></form>
		</td></tr></c:forEach>
	<c:if test="${empty trabajadores}"><tr><td colspan="8" class="tabla-vacia"><i class="bi bi-person-badge"></i>No hay trabajadores que coincidan.</td></tr></c:if>
	</tbody></table></div></div>
<%@ include file="/WEB-INF/fragmentos/pie-admin.jspf" %>
