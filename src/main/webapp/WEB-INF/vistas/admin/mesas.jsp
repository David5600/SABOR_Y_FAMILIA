<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<%@ include file="/WEB-INF/fragmentos/cabecera-admin.jspf" %>
<div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
	<div class="d-flex gap-2 flex-wrap small"><span class="badge-estado estado-entregado">Disponible</span><span class="badge-estado estado-cancelado">Ocupada</span><span class="badge-estado estado-pendiente">Reservada</span><span class="badge-estado estado-inactivo">Inactiva</span></div>
	<a class="btn btn-sf" href="${ctx}/admin/mesas?accion=nueva"><i class="bi bi-plus-lg"></i> Nueva mesa</a>
</div>
<div class="row g-3">
	<c:forEach var="m" items="${mesas}"><div class="col-6 col-md-4 col-xl-3"><div class="mesa-tarjeta ${m.estado}">
		<div class="num">${m.numero}</div><div class="text-gris small mb-2">${m.capacidad} personas · <c:out value="${m.ubicacion}"/></div>
		<sf:estado valor="${m.estado}" tipo="mesa"/>
		<form class="mt-3" action="${ctx}/admin/mesas" method="post"><%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="estado"><input type="hidden" name="id" value="${m.id}">
			<select class="form-select form-select-sm" name="estado" aria-label="Cambiar estado de la mesa ${m.numero}" data-cambia-envia><c:forEach var="e" items="${estados}"><option value="${e.codigo}" ${m.estado == e.codigo ? 'selected' : ''}><c:out value="${e.etiqueta}"/></option></c:forEach></select></form>
		<div class="d-flex gap-2 justify-content-center mt-2">
			<a class="btn btn-sm btn-outline-secondary" href="${ctx}/admin/mesas?accion=editar&amp;id=${m.id}"><i class="bi bi-pencil"></i> Editar</a>
			<form action="${ctx}/admin/mesas" method="post" data-confirm="¿Eliminar la mesa ${m.numero}?"><%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="eliminar"><input type="hidden" name="id" value="${m.id}"><button class="btn btn-sm btn-outline-danger" type="submit" aria-label="Eliminar mesa ${m.numero}"><i class="bi bi-trash"></i></button></form></div>
	</div></div></c:forEach>
	<c:if test="${empty mesas}"><div class="col-12"><div class="tabla-vacia panel-caja"><i class="bi bi-grid-3x3-gap"></i>Aún no hay mesas registradas.</div></div></c:if>
</div>
<%@ include file="/WEB-INF/fragmentos/pie-admin.jspf" %>
