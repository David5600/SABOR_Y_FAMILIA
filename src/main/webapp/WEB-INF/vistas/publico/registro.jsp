<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<c:set var="titulo" value="Crear cuenta"/><c:set var="nav" value=""/>
<%@ include file="/WEB-INF/fragmentos/cabecera-publica.jspf" %>
<section class="auth-fondo"><div class="container"><div class="row justify-content-center"><div class="col-xl-10">
	<div class="auth-card"><div class="row g-0">
		<div class="col-lg-5 d-none d-lg-block"><div class="auth-lateral">
			<img src="${ctx}/img/logo.svg" alt="" width="64" height="64" class="mb-3">
			<h2>Únete a la familia</h2>
			<p class="opacity-75">Crea tu cuenta en un minuto y haz tu primer pedido.</p>
			<ul><li><i class="bi bi-check2-circle"></i> Delivery, recojo o mesa</li><li><i class="bi bi-check2-circle"></i> Pagos simulados con Yape, Plin y tarjeta</li><li><i class="bi bi-check2-circle"></i> Cupón de bienvenida <strong>BIENVENIDO10</strong></li></ul>
		</div></div>
		<div class="col-lg-7"><div class="auth-form">
			<h1 class="h3 mb-1">Crear cuenta</h1><p class="text-gris mb-4">Completa tus datos.</p>
			<%@ include file="/WEB-INF/fragmentos/alerta-error.jspf" %>
			<form action="${ctx}/registro" method="post" novalidate>
				<%@ include file="/WEB-INF/fragmentos/csrf.jspf" %>
				<div class="row g-3">
					<div class="col-md-6"><label class="form-label" for="nombres">Nombres</label><input class="form-control" id="nombres" name="nombres" maxlength="80" autocomplete="given-name" required value="<c:out value='${param.nombres}'/>"></div>
					<div class="col-md-6"><label class="form-label" for="apellidos">Apellidos</label><input class="form-control" id="apellidos" name="apellidos" maxlength="80" autocomplete="family-name" required value="<c:out value='${param.apellidos}'/>"></div>
					<div class="col-md-7"><label class="form-label" for="correo">Correo electrónico</label><input class="form-control" id="correo" type="email" name="correo" maxlength="120" autocomplete="email" required value="<c:out value='${param.correo}'/>"></div>
					<div class="col-md-5"><label class="form-label" for="telefono">Celular</label><input class="form-control" id="telefono" name="telefono" inputmode="numeric" maxlength="9" pattern="9[0-9]{8}" autocomplete="tel" required placeholder="9XXXXXXXX" value="<c:out value='${param.telefono}'/>"></div>
					<div class="col-md-6"><label class="form-label" for="clave">Contraseña</label><div class="campo-clave"><input class="form-control" id="clave" type="password" name="clave" minlength="8" maxlength="64" autocomplete="new-password" required><button class="ver-clave" type="button" aria-label="Mostrar contraseña"><i class="bi bi-eye"></i></button></div><div class="form-text">Mínimo 8 caracteres, con letras y números.</div></div>
					<div class="col-md-6"><label class="form-label" for="confirmar">Repite la contraseña</label><input class="form-control" id="confirmar" type="password" name="confirmar" maxlength="64" autocomplete="new-password" required></div>
					<div class="col-12"><button class="btn btn-sf w-100 btn-lg" type="submit">Crear mi cuenta</button></div>
				</div>
			</form>
			<p class="text-center mt-4 mb-0">¿Ya tienes cuenta? <a class="fw-600" href="${ctx}/login">Inicia sesión</a></p>
		</div></div>
	</div></div>
</div></div></div></section>
<%@ include file="/WEB-INF/fragmentos/pie-publico.jspf" %>
