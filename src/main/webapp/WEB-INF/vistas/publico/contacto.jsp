<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<c:set var="titulo" value="Contacto"/><c:set var="nav" value="contacto"/>
<%@ include file="/WEB-INF/fragmentos/cabecera-publica.jspf" %>
<div class="encabezado-pagina"><div class="container"><div class="migas"><a href="${ctx}/inicio">Inicio</a> / Contacto</div><h1>Contáctanos</h1><p>Reservas, eventos, sugerencias… te respondemos pronto.</p></div></div>
<section class="seccion">
	<div class="container"><div class="row g-4">
		<div class="col-lg-5">
			<div class="tarjeta mb-4">
				<div class="d-flex gap-3 mb-3"><span class="icono-circulo"><i class="bi bi-geo-alt"></i></span><div><strong>Dirección</strong><br><span class="text-gris"><c:out value="${cfg.direccion}"/></span></div></div>
				<div class="d-flex gap-3 mb-3"><span class="icono-circulo"><i class="bi bi-telephone"></i></span><div><strong>Teléfono / WhatsApp</strong><br><span class="text-gris"><c:out value="${cfg.telefono}"/> · <c:out value="${cfg.whatsapp}"/></span></div></div>
				<div class="d-flex gap-3 mb-3"><span class="icono-circulo"><i class="bi bi-envelope"></i></span><div><strong>Correo</strong><br><span class="text-gris"><c:out value="${cfg.correo}"/></span></div></div>
				<div class="d-flex gap-3"><span class="icono-circulo"><i class="bi bi-clock"></i></span><div><strong>Horario</strong><br><span class="text-gris"><c:out value="${cfg.horario_texto}"/></span></div></div>
			</div>
			<div class="mapa-falso"><div><i class="bi bi-map fs-1 d-block mb-2"></i><strong>Mapa referencial</strong><br><small><c:out value="${cfg.direccion}"/></small></div></div>
		</div>
		<div class="col-lg-7">
			<div class="tarjeta">
				<h2 class="h4 mb-3">Envíanos un mensaje</h2>
				<%@ include file="/WEB-INF/fragmentos/alerta-error.jspf" %>
				<form action="${ctx}/contacto" method="post" novalidate>
					<%@ include file="/WEB-INF/fragmentos/csrf.jspf" %>
					<div class="row g-3">
						<div class="col-md-6"><label class="form-label" for="nombre">Nombre completo</label><input class="form-control" id="nombre" name="nombre" maxlength="100" required value="<c:out value='${param.nombre}'/>"></div>
						<div class="col-md-6"><label class="form-label" for="correo">Correo</label><input class="form-control" id="correo" type="email" name="correo" maxlength="120" required value="<c:out value='${param.correo}'/>"></div>
						<div class="col-md-6"><label class="form-label" for="telefono">Teléfono (opcional)</label><input class="form-control" id="telefono" name="telefono" inputmode="numeric" maxlength="9" value="<c:out value='${param.telefono}'/>"></div>
						<div class="col-md-6"><label class="form-label" for="asunto">Asunto</label><input class="form-control" id="asunto" name="asunto" maxlength="120" required value="<c:out value='${param.asunto}'/>"></div>
						<div class="col-12"><label class="form-label" for="mensaje">Mensaje</label><textarea class="form-control" id="mensaje" name="mensaje" rows="5" maxlength="1000" required><c:out value="${param.mensaje}"/></textarea></div>
						<div class="col-12"><button class="btn btn-sf btn-lg" type="submit"><i class="bi bi-send me-1"></i> Enviar mensaje</button></div>
					</div>
				</form>
			</div>
		</div>
	</div></div>
</section>
<%@ include file="/WEB-INF/fragmentos/pie-publico.jspf" %>
