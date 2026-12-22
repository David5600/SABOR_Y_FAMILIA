<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<c:set var="titulo" value="Recuperar contraseña"/><c:set var="nav" value=""/>
<%@ include file="/WEB-INF/fragmentos/cabecera-publica.jspf" %>
<section class="auth-fondo"><div class="container"><div class="row justify-content-center"><div class="col-md-8 col-lg-6">
	<div class="auth-card"><div class="auth-form">
		<h1 class="h3 mb-1">Recuperar contraseña</h1>
		<%@ include file="/WEB-INF/fragmentos/alerta-error.jspf" %>
		<c:choose>
			<c:when test="${solicitado}">
				<p class="text-gris">Si el correo está registrado, se generó un enlace para crear una nueva contraseña. Vale por 30 minutos y solo se puede usar una vez.</p>
				<c:if test="${not empty enlaceDemo}">
					<div class="aviso-simulado mb-3"><strong><i class="bi bi-envelope-paper"></i> Correo simulado (modo demostración)</strong><br>Este proyecto no envía correos reales. En un sistema en producción este enlace llegaría a tu bandeja de entrada:<div class="mt-2"><a class="btn btn-sf btn-sm" href="<c:out value='${enlaceDemo}'/>">Crear nueva contraseña</a></div></div>
				</c:if>
				<a class="btn btn-sf-outline" href="${ctx}/login">Volver a iniciar sesión</a>
			</c:when>
			<c:otherwise>
				<p class="text-gris mb-4">Escribe el correo de tu cuenta y te daremos un enlace para elegir una nueva contraseña.</p>
				<form action="${ctx}/recuperar" method="post" novalidate>
					<%@ include file="/WEB-INF/fragmentos/csrf.jspf" %>
					<div class="mb-3"><label class="form-label" for="correo">Correo electrónico</label><input class="form-control" id="correo" type="email" name="correo" maxlength="120" required autofocus value="<c:out value='${param.correo}'/>"></div>
					<button class="btn btn-sf w-100 btn-lg" type="submit">Generar enlace</button>
				</form>
				<p class="text-center mt-4 mb-0"><a href="${ctx}/login"><i class="bi bi-arrow-left"></i> Volver a iniciar sesión</a></p>
			</c:otherwise>
		</c:choose>
	</div></div>
</div></div></div></section>
<%@ include file="/WEB-INF/fragmentos/pie-publico.jspf" %>
