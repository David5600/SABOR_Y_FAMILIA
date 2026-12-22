<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<c:set var="titulo" value="Mi carrito"/><c:set var="nav" value=""/><c:set var="scriptsPagina" value="carrito.js"/>
<c:set var="carro" value="${sessionScope.carrito}"/>
<%@ include file="/WEB-INF/fragmentos/cabecera-publica.jspf" %>
<div class="encabezado-pagina"><div class="container"><div class="migas"><a href="${ctx}/inicio">Inicio</a> / Carrito</div><h1>Mi carrito</h1></div></div>
<section class="seccion-corta"><div class="container">
	<c:forEach var="a" items="${avisos}"><div class="alert alert-warning"><i class="bi bi-info-circle me-1"></i><c:out value="${a}"/></div></c:forEach>
	<c:choose>
		<c:when test="${empty carro or carro.vacio}">
			<div class="carrito-vacio"><i class="bi bi-bag"></i><h2 class="h3 mt-3">Tu carrito está vacío</h2><p class="text-gris">Agrega algunos platos de nuestra carta.</p><a class="btn btn-sf btn-lg" href="${ctx}/menu">Ver la carta</a></div>
		</c:when>
		<c:otherwise>
			<div class="row g-4">
				<div class="col-lg-8"><div class="tarjeta">
					<div class="d-flex justify-content-between align-items-center mb-2"><h2 class="h5 m-0">${carro.cantidadTotal} ${carro.cantidadTotal == 1 ? 'producto' : 'productos'}</h2>
						<form action="${ctx}/carrito" method="post" data-confirm="¿Vaciar todo el carrito?"><%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="vaciar"><button class="btn btn-sm btn-outline-secondary" type="submit"><i class="bi bi-trash"></i> Vaciar</button></form></div>
					<c:forEach var="i" items="${carro.items}">
						<div class="item-carrito">
							<div class="miniatura"><sf:imagen ruta="${i.imagen}" alt="${i.nombre}"/></div>
							<div><div class="plato-cat small text-gris text-uppercase"><c:out value="${i.categoria}"/></div><strong><c:out value="${i.nombre}"/></strong><div class="text-gris small"><sf:precio valor="${i.precio}"/> c/u</div></div>
							<div class="controles text-end">
								<form action="${ctx}/carrito" method="post" class="js-cantidad d-inline-block">
									<%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="actualizar"><input type="hidden" name="id" value="${i.idProducto}">
									<div class="selector-cantidad"><button type="button" data-paso="-1" aria-label="Menos"><i class="bi bi-dash"></i></button><input type="number" name="cantidad" value="${i.cantidad}" min="1" max="20" aria-label="Cantidad de ${fn:escapeXml(i.nombre)}"><button type="button" data-paso="1" aria-label="Más"><i class="bi bi-plus"></i></button></div>
								</form>
								<div class="precio fs-5 mt-1"><sf:precio valor="${i.subtotal}"/></div>
								<form action="${ctx}/carrito" method="post" class="d-inline"><%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="eliminar"><input type="hidden" name="id" value="${i.idProducto}"><button class="btn btn-link text-danger p-0 small" type="submit"><i class="bi bi-x-circle"></i> Quitar</button></form>
							</div>
						</div>
					</c:forEach>
				</div>
				<a class="d-inline-block mt-3" href="${ctx}/menu"><i class="bi bi-arrow-left"></i> Seguir agregando platos</a></div>
				<div class="col-lg-4"><div class="tarjeta resumen-pedido">
					<h2 class="h5 mb-3">Resumen</h2>
					<div class="linea-resumen"><span>Subtotal</span><strong><sf:precio valor="${carro.subtotal}"/></strong></div>
					<div class="linea-resumen text-gris small"><span>Envío y descuentos</span><span>se calculan al confirmar</span></div>
					<div class="linea-resumen total"><span>Total estimado</span><span><sf:precio valor="${carro.subtotal}"/></span></div>
					<c:choose>
						<c:when test="${empty yo}"><a class="btn btn-sf w-100 btn-lg mt-3" href="${ctx}/cliente/checkout">Continuar con el pedido</a><p class="small text-gris mt-2 mb-0 text-center">Te pediremos iniciar sesión o crear tu cuenta.</p></c:when>
						<c:when test="${yo.cliente}"><a class="btn btn-sf w-100 btn-lg mt-3" href="${ctx}/cliente/checkout">Continuar con el pedido</a></c:when>
						<c:otherwise><div class="alert alert-warning mt-3 mb-0 small">Las cuentas de trabajador y administrador no hacen pedidos. Usa una cuenta de cliente.</div></c:otherwise>
					</c:choose>
				</div></div>
			</div>
		</c:otherwise>
	</c:choose>
</div></section>
<%@ include file="/WEB-INF/fragmentos/pie-publico.jspf" %>
