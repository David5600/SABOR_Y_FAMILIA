<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<c:set var="titulo" value="Nueva contraseña"/><c:set var="nav" value=""/>
<%@ include file="/WEB-INF/fragmentos/cabecera-publica.jspf" %>
<section class="auth-fondo"><div class="container"><div class="row justify-content-center"><div class="col-md-8 col-lg-6">
	<div class="auth-card"><div class="auth-form">
		<h1 class="h3 mb-1">Elige tu nueva contraseña</h1><p class="text-gris mb-4">Usa al menos 8 caracteres, con letras y números.</p>
		<%@ include file="/WEB-INF/fragmentos/alerta-error.jspf" %>
		<form action="${ctx}/recuperar" method="post" novalidate>
			<%@ include file="/WEB-INF/fragmentos/csrf.jspf" %>
			<input type="hidden" name="accion" value="restablecer"><input type="hidden" name="token" value="<c:out value='${token}'/>">
			<div class="mb-3"><label class="form-label" for="clave">Nueva contraseña</label><div class="campo-clave"><input class="form-control" id="clave" type="password" name="clave" minlength="8" maxlength="64" autocomplete="new-password" required autofocus><button class="ver-clave" type="button" aria-label="Mostrar contraseña"><i class="bi bi-eye"></i></button></div></div>
			<div class="mb-3"><label class="form-label" for="confirmar">Repite la contraseña</label><input class="form-control" id="confirmar" type="password" name="confirmar" maxlength="64" autocomplete="new-password" required></div>
			<button class="btn btn-sf w-100 btn-lg" type="submit">Guardar contraseña</button>
		</form>
	</div></div>
</div></div></div></section>
<%@ include file="/WEB-INF/fragmentos/pie-publico.jspf" %>
