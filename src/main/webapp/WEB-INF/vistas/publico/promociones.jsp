<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<c:set var="titulo" value="Promociones"/><c:set var="nav" value="promociones"/>
<%@ include file="/WEB-INF/fragmentos/cabecera-publica.jspf" %>
<div class="encabezado-pagina"><div class="container"><div class="migas"><a href="${ctx}/inicio">Inicio</a> / Promociones</div><h1>Promociones</h1><p>Ahorra en tus pedidos con nuestros cupones vigentes.</p></div></div>
<section class="seccion">
	<div class="container">
		<c:choose>
			<c:when test="${empty promociones}"><div class="sin-resultados"><i class="bi bi-megaphone"></i><h2 class="h4 mt-3">No hay promociones vigentes por ahora</h2><p>Vuelve pronto, siempre preparamos algo rico.</p><a class="btn btn-sf" href="${ctx}/menu">Ver la carta</a></div></c:when>
			<c:otherwise>
				<div class="row g-4">
					<c:forEach var="pr" items="${promociones}"><div class="col-md-6 col-lg-4"><%@ include file="/WEB-INF/fragmentos/tarjeta-promocion.jspf" %></div></c:forEach>
				</div>
				<div class="tarjeta mt-5">
					<h2 class="h4 mb-3">¿Cómo uso un cupón?</h2>
					<ol class="mb-0 text-gris"><li>Agrega tus platos al carrito y pulsa <strong>Continuar con el pedido</strong>.</li><li>En la confirmación escribe el código del cupón y pulsa <strong>Aplicar</strong>.</li><li>Verás el descuento en tu resumen antes de confirmar. Solo se aplica un cupón por pedido.</li></ol>
				</div>
			</c:otherwise>
		</c:choose>
	</div>
</section>
<%@ include file="/WEB-INF/fragmentos/pie-publico.jspf" %>
