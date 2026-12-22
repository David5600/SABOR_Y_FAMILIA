<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<c:set var="titulo" value="Iniciar sesión"/><c:set var="nav" value=""/>
<%@ include file="/WEB-INF/fragmentos/cabecera-publica.jspf" %>
<section class="auth-fondo"><div class="container"><div class="row justify-content-center"><div class="col-xl-10">
	<div class="auth-card"><div class="row g-0">
		<div class="col-lg-5 d-none d-lg-block"><div class="auth-lateral">
			<img src="${ctx}/img/logo.svg" alt="" width="64" height="64" class="mb-3">
			<h2>¡Qué bueno verte de nuevo!</h2>
			<p class="opacity-75">Entra a tu cuenta para pedir más rápido y seguir tus pedidos.</p>
			<ul><li><i class="bi bi-check2-circle"></i> Sigue el estado de tu pedido en tiempo real</li><li><i class="bi bi-check2-circle"></i> Guarda tu historial de compras</li><li><i class="bi bi-check2-circle"></i> Usa cupones y promociones</li></ul>
		</div></div>
		<div class="col-lg-7"><div class="auth-form">
			<h1 class="h3 mb-1">Iniciar sesión</h1><p class="text-gris mb-4">Ingresa con tu correo y contraseña.</p>
			<c:if test="${not empty aviso}"><div class="alert alert-info"><i class="bi bi-info-circle me-1"></i><c:out value="${aviso}"/></div></c:if>
			<%@ include file="/WEB-INF/fragmentos/alerta-error.jspf" %>
			<form action="${ctx}/login" method="post" novalidate>
				<%@ include file="/WEB-INF/fragmentos/csrf.jspf" %>
				<div class="mb-3"><label class="form-label" for="correo">Correo electrónico</label><input class="form-control" id="correo" type="email" name="correo" autocomplete="username" maxlength="120" required autofocus value="<c:out value='${param.correo}'/>"></div>
				<div class="mb-2"><label class="form-label" for="clave">Contraseña</label><div class="campo-clave"><input class="form-control" id="clave" type="password" name="clave" autocomplete="current-password" maxlength="100" required><button class="ver-clave" type="button" aria-label="Mostrar contraseña"><i class="bi bi-eye"></i></button></div></div>
				<div class="text-end mb-3"><a class="small" href="${ctx}/recuperar">¿Olvidaste tu contraseña?</a></div>
				<button class="btn btn-sf w-100 btn-lg" type="submit">Entrar</button>
			</form>
			<p class="text-center mt-4 mb-3">¿Aún no tienes cuenta? <a class="fw-600" href="${ctx}/registro">Regístrate gratis</a></p>
			<details class="cuentas-demo">
				<summary class="fw-500">Cuentas de prueba (solo para desarrollo)</summary>
				<div class="mt-2">Administrador: <code>admin@saborfamilia.pe</code> / <code>Admin123*</code><br>Trabajador: <code>trabajador@saborfamilia.pe</code> / <code>Trabajador123*</code><br>Cliente: <code>cliente@saborfamilia.pe</code> / <code>Cliente123*</code><br><span class="text-gris">Elimina este bloque de login.jsp antes de publicar el sitio.</span></div>
			</details>
		</div></div>
	</div></div>
</div></div></div></section>
<%@ include file="/WEB-INF/fragmentos/pie-publico.jspf" %>
