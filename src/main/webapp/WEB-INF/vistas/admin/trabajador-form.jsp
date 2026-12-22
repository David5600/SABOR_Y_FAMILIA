<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<%@ include file="/WEB-INF/fragmentos/cabecera-admin.jspf" %>
<div class="panel-caja" style="max-width:820px"><div class="cuerpo">
	<%@ include file="/WEB-INF/fragmentos/alerta-error.jspf" %>
	<form action="${ctx}/admin/trabajadores" method="post" novalidate>
		<%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="guardar"><input type="hidden" name="id" value="${modo == 'editar' ? t.idTrabajador : 0}">
		<div class="row g-3">
			<div class="col-md-6"><label class="form-label" for="nombres">Nombres</label><input class="form-control" id="nombres" name="nombres" maxlength="80" required value="<c:out value='${t.usuario.nombres}'/>"></div>
			<div class="col-md-6"><label class="form-label" for="apellidos">Apellidos</label><input class="form-control" id="apellidos" name="apellidos" maxlength="80" required value="<c:out value='${t.usuario.apellidos}'/>"></div>
			<div class="col-md-4"><label class="form-label" for="dni">DNI</label><input class="form-control" id="dni" name="dni" inputmode="numeric" maxlength="8" required value="<c:out value='${t.dni}'/>"></div>
			<div class="col-md-4"><label class="form-label" for="telefono">Teléfono</label><input class="form-control" id="telefono" name="telefono" inputmode="numeric" maxlength="9" required value="<c:out value='${t.usuario.telefono}'/>"></div>
			<div class="col-md-4"><label class="form-label" for="fechaIngreso">Fecha de ingreso</label><input class="form-control" id="fechaIngreso" type="date" name="fechaIngreso" max="${hoy}" required value="${sf:inputFecha(t.fechaIngreso)}"></div>
			<div class="col-md-7"><label class="form-label" for="correo">Correo (es su usuario de acceso)</label><input class="form-control" id="correo" type="email" name="correo" maxlength="120" required value="<c:out value='${t.usuario.correo}'/>"></div>
			<div class="col-md-5"><label class="form-label" for="turno">Turno</label><select class="form-select" id="turno" name="turno"><c:forEach var="tu" items="${turnos}"><option value="${tu.codigo}" ${t.turno == tu.codigo ? 'selected' : ''}><c:out value="${tu.etiqueta}"/></option></c:forEach></select></div>
			<div class="col-md-7"><label class="form-label" for="clave">${modo == 'editar' ? 'Nueva contraseña' : 'Contraseña inicial'}</label><input class="form-control" id="clave" type="password" name="clave" maxlength="64" autocomplete="new-password" ${modo == 'editar' ? '' : 'required'}><div class="form-text">${modo == 'editar' ? 'Déjala vacía para no cambiarla.' : 'Mínimo 8 caracteres, con letras y números. El trabajador podrá cambiarla en “Mis datos”.'}</div></div>
			<c:if test="${modo == 'editar'}"><div class="col-md-5 d-flex align-items-end"><div class="form-check form-switch mb-2"><input class="form-check-input" type="checkbox" role="switch" id="activo" name="activo" ${t.usuario.estado ? 'checked' : ''}><label class="form-check-label" for="activo">Cuenta activa</label></div></div></c:if>
			<div class="col-12"><label class="form-label" for="observaciones">Observaciones</label><input class="form-control" id="observaciones" name="observaciones" maxlength="255" value="<c:out value='${t.observaciones}'/>"></div>
			<div class="col-12 d-flex gap-2 pt-2"><button class="btn btn-sf" type="submit">Guardar</button><a class="btn btn-outline-secondary" href="${ctx}/admin/trabajadores">Cancelar</a></div>
		</div>
	</form>
</div></div>
<%@ include file="/WEB-INF/fragmentos/pie-admin.jspf" %>
