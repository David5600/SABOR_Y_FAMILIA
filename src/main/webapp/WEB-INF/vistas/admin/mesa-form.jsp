<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<%@ include file="/WEB-INF/fragmentos/cabecera-admin.jspf" %>
<div class="panel-caja" style="max-width:640px"><div class="cuerpo">
	<%@ include file="/WEB-INF/fragmentos/alerta-error.jspf" %>
	<form action="${ctx}/admin/mesas" method="post" novalidate>
		<%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="guardar"><input type="hidden" name="id" value="${modo == 'editar' ? m.id : 0}">
		<div class="row g-3">
			<div class="col-md-4"><label class="form-label" for="numero">Número de mesa</label><input class="form-control" id="numero" type="number" name="numero" min="1" max="999" required value="${m.numero}"></div>
			<div class="col-md-4"><label class="form-label" for="capacidad">Capacidad (personas)</label><input class="form-control" id="capacidad" type="number" name="capacidad" min="1" max="30" required value="${m.capacidad}"></div>
			<div class="col-md-4"><label class="form-label" for="estado">Estado</label><select class="form-select" id="estado" name="estado"><c:forEach var="e" items="${estados}"><option value="${e.codigo}" ${m.estado == e.codigo ? 'selected' : ''}><c:out value="${e.etiqueta}"/></option></c:forEach></select></div>
			<div class="col-12"><label class="form-label" for="ubicacion">Ubicación</label><input class="form-control" id="ubicacion" name="ubicacion" maxlength="60" placeholder="Salón principal, terraza, ventana…" value="<c:out value='${m.ubicacion}'/>"></div>
			<div class="col-12 d-flex gap-2 pt-2"><button class="btn btn-sf" type="submit">Guardar</button><a class="btn btn-outline-secondary" href="${ctx}/admin/mesas">Cancelar</a></div>
		</div>
	</form>
</div></div>
<%@ include file="/WEB-INF/fragmentos/pie-admin.jspf" %>
