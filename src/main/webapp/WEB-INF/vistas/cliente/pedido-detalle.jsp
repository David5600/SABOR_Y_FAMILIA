<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<c:set var="titulo" value="Pedido ${pedido.codigo}"/><c:set var="nav" value=""/><c:set var="panel" value="cliente"/>
<%@ include file="/WEB-INF/fragmentos/cabecera-publica.jspf" %>
<div class="encabezado-pagina"><div class="container"><div class="migas"><a href="${ctx}/inicio">Inicio</a> / <a href="${ctx}/cliente/pedidos">Mis pedidos</a> / <c:out value="${pedido.codigo}"/></div><h1>Seguimiento de tu pedido</h1></div></div>
<section class="seccion-corta"><div class="container">
	<c:if test="${nuevo}">
		<div class="alert alert-success d-flex gap-3 align-items-center mb-4"><i class="bi bi-bag-check-fill fs-1"></i><div><strong class="fs-5">¡Gracias por tu pedido!</strong><br>Lo recibimos correctamente. Aquí abajo está tu comprobante y puedes seguir el estado en esta misma pantalla.</div></div>
	</c:if>
	<div class="no-imprimir mb-3 d-flex gap-2 flex-wrap"><a class="btn btn-sf-outline btn-sm" href="${ctx}/cliente/pedidos"><i class="bi bi-arrow-left"></i> Mis pedidos</a><button class="btn btn-outline-secondary btn-sm" type="button" id="btn-imprimir"><i class="bi bi-printer"></i> Imprimir comprobante</button></div>
	<%@ include file="/WEB-INF/fragmentos/pedido-cuerpo.jspf" %>
</div></section>
<c:set var="scriptsPagina" value="imprimir.js"/>
<%@ include file="/WEB-INF/fragmentos/pie-publico.jspf" %>
