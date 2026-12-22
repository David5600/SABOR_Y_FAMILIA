<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<c:set var="titulo" value="Mis datos"/><c:set var="nav" value=""/>
<%@ include file="/WEB-INF/fragmentos/cabecera-publica.jspf" %>
<div class="encabezado-pagina"><div class="container"><div class="migas"><a href="${ctx}/inicio">Inicio</a> / Mis datos</div><h1>Mis datos</h1><p>Actualiza tu información personal y tu contraseña.</p></div></div>
<section class="seccion-corta"><div class="container"><div class="row g-4">
	<div class="col-lg-6"><div class="tarjeta h-100">
		<h2 class="h5 mb-3"><i class="bi bi-person-vcard text-granate me-1"></i> Datos personales</h2>
		<c:if test="${seccionConError != 'clave'}"><%@ include file="/WEB-INF/fragmentos/alerta-error.jspf" %></c:if>
		<form action="${ctx}/cuenta/perfil" method="post" novalidate>
			<%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="datos">
			<div class="row g-3">
				<div class="col-md-6"><label class="form-label" for="nombres">Nombres</label><input class="form-control" id="nombres" name="nombres" maxlength="80" required value="<c:out value='${seccionConError == "datos" ? param.nombres : perfil.nombres}'/>"></div>
				<div class="col-md-6"><label class="form-label" for="apellidos">Apellidos</label><input class="form-control" id="apellidos" name="apellidos" maxlength="80" required value="<c:out value='${seccionConError == "datos" ? param.apellidos : perfil.apellidos}'/>"></div>
				<div class="col-12"><label class="form-label" for="correo">Correo electrónico</label><input class="form-control" id="correo" type="email" name="correo" maxlength="120" required value="<c:out value='${seccionConError == "datos" ? param.correo : perfil.correo}'/>"></div>
				<div class="col-12"><label class="form-label" for="telefono">Teléfono</label><input class="form-control" id="telefono" name="telefono" inputmode="numeric" maxlength="9" required value="<c:out value='${seccionConError == "datos" ? param.telefono : perfil.telefono}'/>"></div>
				<div class="col-12 d-flex align-items-center justify-content-between flex-wrap gap-2"><small class="text-gris">Tipo de cuenta: <strong><c:out value="${perfil.rol}"/></strong> · Miembro desde <c:out value="${sf:fecha(perfil.fechaRegistro)}"/></small><button class="btn btn-sf" type="submit">Guardar cambios</button></div>
			</div>
		</form>
	</div></div>
	<div class="col-lg-6"><div class="tarjeta h-100">
		<h2 class="h5 mb-3"><i class="bi bi-shield-lock text-granate me-1"></i> Cambiar contraseña</h2>
		<c:if test="${seccionConError == 'clave'}"><%@ include file="/WEB-INF/fragmentos/alerta-error.jspf" %></c:if>
		<form action="${ctx}/cuenta/perfil" method="post" novalidate>
			<%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="clave">
			<div class="mb-3"><label class="form-label" for="claveActual">Contraseña actual</label><input class="form-control" id="claveActual" type="password" name="claveActual" maxlength="100" autocomplete="current-password" required></div>
			<div class="mb-3"><label class="form-label" for="claveNueva">Nueva contraseña</label><div class="campo-clave"><input class="form-control" id="claveNueva" type="password" name="claveNueva" minlength="8" maxlength="64" autocomplete="new-password" required><button class="ver-clave" type="button" aria-label="Mostrar contraseña"><i class="bi bi-eye"></i></button></div><div class="form-text">Mínimo 8 caracteres, con letras y números.</div></div>
			<div class="mb-3"><label class="form-label" for="confirmar">Repite la nueva contraseña</label><input class="form-control" id="confirmar" type="password" name="confirmar" maxlength="64" autocomplete="new-password" required></div>
			<button class="btn btn-sf-outline" type="submit">Actualizar contraseña</button>
		</form>
	</div></div>
</div></div></section>
<%@ include file="/WEB-INF/fragmentos/pie-publico.jspf" %>
