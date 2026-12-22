<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<c:set var="titulo" value="Comida peruana casera"/><c:set var="nav" value="inicio"/><c:set var="scriptsPagina" value="menu.js"/>
<%@ include file="/WEB-INF/fragmentos/cabecera-publica.jspf" %>

<section class="hero" aria-label="Destacados">
	<div id="carruselHero" class="carousel slide carousel-fade" data-bs-ride="carousel" data-bs-interval="6000">
		<div class="carousel-indicators">
			<button type="button" data-bs-target="#carruselHero" data-bs-slide-to="0" class="active" aria-current="true" aria-label="Diapositiva 1"></button>
			<button type="button" data-bs-target="#carruselHero" data-bs-slide-to="1" aria-label="Diapositiva 2"></button>
			<button type="button" data-bs-target="#carruselHero" data-bs-slide-to="2" aria-label="Diapositiva 3"></button>
		</div>
		<div class="carousel-inner">
			<div class="carousel-item active">
				<sf:imagen ruta="img/banner/banner-1.jpg" alt="" eager="true"/>
				<div class="hero-contenido"><div class="container"><div class="contenedor-texto">
					<span class="hero-etiqueta hero-animado">Restaurante familiar peruano</span>
					<h1 class="hero-animado">La sazón de casa, servida en familia</h1>
					<p class="hero-animado">Lomo saltado, ají de gallina, ceviche fresco y mucho más. Cocinamos cada plato como en casa.</p>
					<div class="d-flex gap-2 flex-wrap hero-animado"><a class="btn btn-ambar btn-lg" href="${ctx}/menu"><i class="bi bi-egg-fried me-1"></i> Ver el menú</a><a class="btn btn-claro btn-lg" href="${ctx}/contacto">Reservar / Contacto</a></div>
				</div></div></div>
			</div>
			<div class="carousel-item">
				<sf:imagen ruta="img/banner/banner-2.jpg" alt="" eager="true"/>
				<div class="hero-contenido"><div class="container"><div class="contenedor-texto">
					<span class="hero-etiqueta hero-animado">Del mar a tu mesa</span>
					<h1 class="hero-animado">Ceviches y mariscos del día</h1>
					<p class="hero-animado">Pescado fresco, limón recién exprimido y el toque justo de ají. Pídelo en el local o a domicilio.</p>
					<div class="hero-animado"><a class="btn btn-ambar btn-lg" href="${ctx}/menu?cat=6">Probar pescados y mariscos</a></div>
				</div></div></div>
			</div>
			<div class="carousel-item">
				<sf:imagen ruta="img/banner/banner-3.jpg" alt="" eager="true"/>
				<div class="hero-contenido"><div class="container"><div class="contenedor-texto">
					<span class="hero-etiqueta hero-animado">Combos familiares</span>
					<h1 class="hero-animado">Para compartir en la mesa grande</h1>
					<p class="hero-animado">Porciones para 4 personas con tus platos favoritos, bebidas y postres incluidos.</p>
					<div class="hero-animado"><a class="btn btn-ambar btn-lg" href="${ctx}/menu?cat=9">Ver combos familiares</a></div>
				</div></div></div>
			</div>
		</div>
		<button class="carousel-control-prev" type="button" data-bs-target="#carruselHero" data-bs-slide="prev"><span class="carousel-control-prev-icon" aria-hidden="true"></span><span class="visually-hidden">Anterior</span></button>
		<button class="carousel-control-next" type="button" data-bs-target="#carruselHero" data-bs-slide="next"><span class="carousel-control-next-icon" aria-hidden="true"></span><span class="visually-hidden">Siguiente</span></button>
	</div>
</section>

<section class="franja-datos">
	<div class="container"><div class="row row-cols-2 row-cols-lg-4 g-0">
		<div class="col"><div class="dato-rapido"><i class="bi bi-bicycle"></i><div><strong>Delivery</strong><span>A tu casa, calientito</span></div></div></div>
		<div class="col"><div class="dato-rapido"><i class="bi bi-bag-check"></i><div><strong>Recojo en local</strong><span>Elige tu hora</span></div></div></div>
		<div class="col"><div class="dato-rapido"><i class="bi bi-cup-hot"></i><div><strong>Atención en mesa</strong><span>Reserva tu mesa</span></div></div></div>
		<div class="col"><div class="dato-rapido"><i class="bi bi-phone"></i><div><strong>Yape, Plin y tarjeta</strong><span>Pago simulado o efectivo</span></div></div></div>
	</div></div>
</section>

<section class="seccion" id="nosotros">
	<div class="container"><div class="row align-items-center g-5">
		<div class="col-lg-6"><div class="bloque-imagen"><sf:imagen ruta="img/banner/banner-3.jpg" alt="Nuestra cocina"/></div></div>
		<div class="col-lg-6">
			<span class="text-ambar fw-600 text-uppercase small" style="letter-spacing:2px">Quiénes somos</span>
			<h2 class="display-6 mt-1 mb-3">Un restaurante donde todos son familia</h2>
			<p class="text-gris">En <strong><c:out value="${cfg.nombre_restaurante}"/></strong> preparamos la comida peruana de siempre: recetas de abuela, ingredientes frescos y porciones generosas. Nuestra misión es que cada pedido —en mesa, para llevar o en tu puerta— se sienta como un almuerzo de domingo.</p>
			<ul class="list-unstyled my-4">
				<li class="d-flex gap-2 mb-2"><i class="bi bi-check-circle-fill text-granate"></i> Ingredientes frescos cada día</li>
				<li class="d-flex gap-2 mb-2"><i class="bi bi-check-circle-fill text-granate"></i> Recetas tradicionales con sazón casera</li>
				<li class="d-flex gap-2 mb-2"><i class="bi bi-check-circle-fill text-granate"></i> Atención cálida, de familia a familia</li>
			</ul>
			<a href="${ctx}/nosotros" class="btn btn-sf-outline">Conoce nuestra historia</a>
		</div>
	</div></div>
</section>

<section class="seccion bg-crema-oscuro" id="categorias">
	<div class="container">
		<div class="encabezado-seccion"><span class="sobretitulo">Nuestra carta</span><h2>Explora por categorías</h2><p>Entradas, sopas, parrillas, pescados, postres y combos para toda la familia.</p></div>
		<div class="row g-4">
			<c:forEach var="c" items="${categorias}">
				<div class="col-6 col-md-4"><a class="cat-card" href="${ctx}/menu?cat=${c.id}">
					<sf:imagen ruta="${c.imagen}" alt="${c.nombre}"/>
					<div class="cat-texto"><h3><c:out value="${c.nombre}"/></h3><small><c:out value="${c.totalPlatos}"/> platos</small></div>
				</a></div>
			</c:forEach>
		</div>
	</div>
</section>

<section class="seccion" id="destacados">
	<div class="container">
		<div class="encabezado-seccion"><span class="sobretitulo">Los favoritos</span><h2>Platos destacados</h2><p>Los que más piden nuestros clientes. Toca la foto para ver el detalle.</p></div>
		<c:choose>
			<c:when test="${not empty destacados}">
				<div class="slider" data-slider>
					<button class="slider-flecha izq" type="button" data-dir="-1" aria-label="Anteriores"><i class="bi bi-chevron-left"></i></button>
					<div class="slider-pista">
						<c:forEach var="p" items="${destacados}"><div><%@ include file="/WEB-INF/fragmentos/tarjeta-plato.jspf" %></div></c:forEach>
					</div>
					<button class="slider-flecha der" type="button" data-dir="1" aria-label="Siguientes"><i class="bi bi-chevron-right"></i></button>
				</div>
			</c:when>
			<c:otherwise><p class="text-center text-gris">Pronto verás aquí nuestros platos destacados.</p></c:otherwise>
		</c:choose>
		<div class="text-center mt-3"><a href="${ctx}/menu" class="btn btn-sf btn-lg">Ver toda la carta <i class="bi bi-arrow-right ms-1"></i></a></div>
	</div>
</section>

<c:if test="${not empty promociones}">
<section class="seccion bg-crema-oscuro" id="promos">
	<div class="container">
		<div class="encabezado-seccion"><span class="sobretitulo">Ofertas</span><h2>Promociones vigentes</h2><p>Escribe el cupón al confirmar tu pedido y ahorra.</p></div>
		<div class="row g-4">
			<c:forEach var="pr" items="${promociones}" end="2">
				<div class="col-md-6 col-lg-4"><%@ include file="/WEB-INF/fragmentos/tarjeta-promocion.jspf" %></div>
			</c:forEach>
		</div>
		<div class="text-center mt-4"><a href="${ctx}/promociones" class="btn btn-sf-outline">Ver todas las promociones</a></div>
	</div>
</section>
</c:if>

<section class="seccion" id="contacto">
	<div class="container">
		<div class="banda-llamado"><div class="row align-items-center g-4 position-relative" style="z-index:2">
			<div class="col-lg-7">
				<h2 class="mb-2">¿Hambre? Pide ahora o visítanos</h2>
				<p class="mb-0 opacity-75">Estamos en <c:out value="${cfg.direccion}"/>. <c:out value="${cfg.horario_texto}"/>.</p>
			</div>
			<div class="col-lg-5 d-flex gap-2 flex-wrap justify-content-lg-end">
				<a class="btn btn-ambar btn-lg" href="${ctx}/menu"><i class="bi bi-bag-heart me-1"></i> Hacer un pedido</a>
				<a class="btn btn-claro btn-lg" href="${ctx}/contacto"><i class="bi bi-chat-dots me-1"></i> Escríbenos</a>
			</div>
		</div></div>
	</div>
</section>

<%@ include file="/WEB-INF/fragmentos/modal-plato.jspf" %>
<%@ include file="/WEB-INF/fragmentos/pie-publico.jspf" %>
