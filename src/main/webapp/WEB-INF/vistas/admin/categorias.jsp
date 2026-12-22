<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<%@ include file="/WEB-INF/fragmentos/cabecera-admin.jspf" %>
<div class="d-flex justify-content-end mb-3"><a class="btn btn-sf" href="${ctx}/admin/categorias?accion=nueva"><i class="bi bi-plus-lg"></i> Nueva categoría</a></div>
<div class="panel-caja"><div class="table-responsive"><table class="table tabla-admin">
	<thead><tr><th>Imagen</th><th>Categoría</th><th>Descripción</th><th class="text-center">Orden</th><th class="text-center">Platos</th><th>Estado</th><th></th></tr></thead>
	<tbody>
	<c:forEach var="c" items="${categorias}"><tr>
		<td><div class="miniatura-fila overflow-hidden"><sf:imagen ruta="${c.imagen}" alt="${c.nombre}" clase="miniatura-fila"/></div></td>
		<td><strong><c:out value="${c.nombre}"/></strong></td><td class="text-gris"><c:out value="${c.descripcion}"/></td>
		<td class="text-center">${c.orden}</td><td class="text-center"><a href="${ctx}/admin/platos?cat=${c.id}">${c.totalPlatos}</a></td>
		<td><span class="badge-estado ${c.estado ? 'estado-entregado' : 'estado-inactivo'}">${c.estado ? 'Activa' : 'Oculta'}</span></td>
		<td class="acciones"><a class="btn btn-icono btn-outline-secondary" href="${ctx}/admin/categorias?accion=editar&amp;id=${c.id}" title="Editar" aria-label="Editar"><i class="bi bi-pencil"></i></a>
			<form class="d-inline" action="${ctx}/admin/categorias" method="post" data-confirm="¿Eliminar la categoría “${fn:escapeXml(c.nombre)}”? Solo se puede si no tiene platos."><%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="eliminar"><input type="hidden" name="id" value="${c.id}"><button class="btn btn-icono btn-outline-danger" type="submit" title="Eliminar" aria-label="Eliminar"><i class="bi bi-trash"></i></button></form></td></tr></c:forEach>
	</tbody></table></div></div>
<%@ include file="/WEB-INF/fragmentos/pie-admin.jspf" %>
