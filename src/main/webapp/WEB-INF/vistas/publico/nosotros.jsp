<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<c:set var="titulo" value="Nosotros"/><c:set var="nav" value="nosotros"/>
<%@ include file="/WEB-INF/fragmentos/cabecera-publica.jspf" %>
<div class="encabezado-pagina"><div class="container"><div class="migas"><a href="${ctx}/inicio">Inicio</a> / Nosotros</div><h1>Nuestra historia</h1><p>Un restaurante familiar donde la tradición peruana se sirve con cariño.</p></div></div>

<section class="seccion">
	<div class="container"><div class="row g-5 align-items-center">
		<div class="col-lg-6">
			<h2 class="mb-3">Cocinamos como en casa</h2>
			<p class="text-gris"><strong><c:out value="${cfg.nombre_restaurante}"/></strong> nació en la cocina de una familia limeña que quería compartir sus recetas de domingo: el lomo saltado de la abuela, el ají de gallina cremoso, el arroz con pollo bien verde y el ceviche con el limón recién exprimido.</p>
			<p class="text-gris">Hoy seguimos preparando cada plato al momento, con ingredientes frescos y la misma sazón de siempre. Puedes disfrutarlos en nuestro salón, recogerlos en el local o pedirlos a domicilio.</p>
			<div class="row g-3 mt-2 text-center">
				<div class="col-4"><div class="cifra-destacada">9</div><small class="text-gris">categorías</small></div>
				<div class="col-4"><div class="cifra-destacada">45+</div><small class="text-gris">platos y bebidas</small></div>
				<div class="col-4"><div class="cifra-destacada">3</div><small class="text-gris">formas de atención</small></div>
			</div>
		</div>
		<div class="col-lg-6"><div class="bloque-imagen"><sf:imagen ruta="img/banner/banner-1.jpg" alt="Nuestro restaurante"/></div></div>
	</div></div>
</section>

<section class="seccion bg-crema-oscuro">
	<div class="container">
		<div class="encabezado-seccion"><span class="sobretitulo">Lo que nos mueve</span><h2>Nuestros valores</h2></div>
		<div class="row g-4">
			<div class="col-md-4"><div class="tarjeta valor-card h-100"><span class="icono-circulo"><i class="bi bi-heart"></i></span><h3 class="h5">Cariño en cada plato</h3><p class="text-gris mb-0">Cocinamos pensando en que cada cliente es parte de la familia.</p></div></div>
			<div class="col-md-4"><div class="tarjeta valor-card h-100"><span class="icono-circulo"><i class="bi bi-basket2"></i></span><h3 class="h5">Ingredientes frescos</h3><p class="text-gris mb-0">Compramos a diario pescado, carnes y verduras de proveedores locales.</p></div></div>
			<div class="col-md-4"><div class="tarjeta valor-card h-100"><span class="icono-circulo"><i class="bi bi-people"></i></span><h3 class="h5">Hecho para compartir</h3><p class="text-gris mb-0">Porciones generosas y combos familiares para la mesa grande.</p></div></div>
		</div>
	</div>
</section>

<section class="seccion">
	<div class="container">
		<div class="encabezado-seccion"><span class="sobretitulo">Tres formas de disfrutarnos</span><h2>¿Cómo quieres tu pedido?</h2></div>
		<div class="row g-4 text-center">
			<div class="col-md-4"><span class="icono-circulo mb-3"><i class="bi bi-bicycle"></i></span><h3 class="h5">Delivery</h3><p class="text-gris">Llevamos tu pedido a casa. Eliges tu zona y ves el costo de envío antes de confirmar.</p></div>
			<div class="col-md-4"><span class="icono-circulo mb-3"><i class="bi bi-bag-check"></i></span><h3 class="h5">Recojo en local</h3><p class="text-gris">Programa la hora y pasa a recogerlo sin esperas.</p></div>
			<div class="col-md-4"><span class="icono-circulo mb-3"><i class="bi bi-cup-hot"></i></span><h3 class="h5">Atención en mesa</h3><p class="text-gris">Elige tu mesa disponible y haz tu pedido desde el celular.</p></div>
		</div>
		<div class="text-center mt-4"><a class="btn btn-sf btn-lg" href="${ctx}/menu">Ver la carta</a></div>
	</div>
</section>
<%@ include file="/WEB-INF/fragmentos/pie-publico.jspf" %>
