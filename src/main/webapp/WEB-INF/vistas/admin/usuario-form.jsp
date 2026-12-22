<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<%@ include file="/WEB-INF/fragmentos/cabecera-admin.jspf" %>
<div class="panel-caja" style="max-width:760px"><div class="cuerpo">
	<%@ include file="/WEB-INF/fragmentos/alerta-error.jspf" %>
	<form action="${ctx}/admin/usuarios" method="post" novalidate>
		<%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="guardar"><input type="hidden" name="id" value="${modo == 'editar' ? u.id : 0}">
		<div class="row g-3">
			<div class="col-md-6"><label class="form-label" for="nombres">Nombres</label><input class="form-control" id="nombres" name="nombres" maxlength="80" required value="<c:out value='${u.nombres}'/>"></div>
			<div class="col-md-6"><label class="form-label" for="apellidos">Apellidos</label><input class="form-control" id="apellidos" name="apellidos" maxlength="80" required value="<c:out value='${u.apellidos}'/>"></div>
			<div class="col-md-7"><label class="form-label" for="correo">Correo electrónico</label><input class="form-control" id="correo" type="email" name="correo" maxlength="120" required value="<c:out value='${u.correo}'/>"></div>
			<div class="col-md-5"><label class="form-label" for="telefono">Teléfono</label><input class="form-control" id="telefono" name="telefono" inputmode="numeric" maxlength="9" required value="<c:out value='${u.telefono}'/>"></div>
			<div class="col-md-7"><label class="form-label" for="clave">${modo == 'editar' ? 'Nueva contraseña' : 'Contraseña'}</label><input class="form-control" id="clave" type="password" name="clave" maxlength="64" autocomplete="new-password" ${modo == 'editar' ? '' : 'required'}><div class="form-text">${modo == 'editar' ? 'Déjala vacía para no cambiarla.' : 'Mínimo 8 caracteres, con letras y números.'}</div></div>
			<div class="col-12 d-flex gap-2 pt-2"><button class="btn btn-sf" type="submit">Guardar</button><a class="btn btn-outline-secondary" href="${ctx}/admin/usuarios">Cancelar</a></div>
		</div>
	</form>
</div></div>
<%@ include file="/WEB-INF/fragmentos/pie-admin.jspf" %>
