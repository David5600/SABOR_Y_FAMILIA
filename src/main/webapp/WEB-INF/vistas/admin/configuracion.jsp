<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<%@ include file="/WEB-INF/fragmentos/cabecera-admin.jspf" %>
<div class="row g-4">
	<div class="col-xl-7"><div class="panel-caja"><div class="cabecera"><h2>Datos del restaurante</h2></div><div class="cuerpo">
		<form action="${ctx}/admin/configuracion" method="post" novalidate>
			<%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="guardar">
			<div class="row g-3">
				<c:forEach var="i" items="${items}"><div class="col-md-6"><label class="form-label" for="c_${i.clave}"><c:out value="${i.descripcion}"/></label><input class="form-control" id="c_${i.clave}" name="c_${i.clave}" maxlength="300" required value="<c:out value='${i.valor}'/>"></div></c:forEach>
				<div class="col-12"><button class="btn btn-sf" type="submit"><i class="bi bi-save"></i> Guardar configuración</button></div>
			</div>
		</form>
	</div></div></div>
	<div class="col-xl-5" id="mensajes"><div class="panel-caja"><div class="cabecera"><h2>Mensajes de contacto</h2><span class="small text-gris">${mensajes.size()} mensajes</span></div><div class="cuerpo d-grid gap-3">
		<c:forEach var="m" items="${mensajes}"><div class="mensaje-contacto ${m.leido ? '' : 'nuevo'}">
			<div class="d-flex justify-content-between gap-2"><strong><c:out value="${m.asunto}"/></strong><small class="text-gris text-nowrap"><c:out value="${sf:fechaHora(m.fecha)}"/></small></div>
			<div class="small text-gris mb-2"><c:out value="${m.nombre}"/> · <c:out value="${m.correo}"/><c:if test="${not empty m.telefono}"> · <c:out value="${m.telefono}"/></c:if></div>
			<p class="mb-2 small" style="white-space:pre-line"><c:out value="${m.mensaje}"/></p>
			<div class="d-flex gap-2">
				<form action="${ctx}/admin/configuracion" method="post" class="m-0"><%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="leido"><input type="hidden" name="id" value="${m.id}"><input type="hidden" name="valor" value="${m.leido ? '0' : '1'}"><button class="btn btn-sm btn-outline-secondary" type="submit"><i class="bi ${m.leido ? 'bi-envelope' : 'bi-envelope-open'}"></i> ${m.leido ? 'Marcar no leído' : 'Marcar leído'}</button></form>
				<form action="${ctx}/admin/configuracion" method="post" class="m-0" data-confirm="¿Eliminar este mensaje?"><%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="eliminar-mensaje"><input type="hidden" name="id" value="${m.id}"><button class="btn btn-sm btn-outline-danger" type="submit" aria-label="Eliminar mensaje"><i class="bi bi-trash"></i></button></form>
			</div></div></c:forEach>
		<c:if test="${empty mensajes}"><div class="tabla-vacia"><i class="bi bi-envelope"></i>No hay mensajes.</div></c:if>
	</div></div></div>
</div>
<%@ include file="/WEB-INF/fragmentos/pie-admin.jspf" %>
