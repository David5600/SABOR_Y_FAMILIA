<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<c:set var="titulo" value="Mis pedidos"/><c:set var="nav" value=""/>
<%@ include file="/WEB-INF/fragmentos/cabecera-publica.jspf" %>
<div class="encabezado-pagina"><div class="container"><div class="migas"><a href="${ctx}/inicio">Inicio</a> / Mis pedidos</div><h1>Mis pedidos</h1><p>Consulta el estado y el historial de todo lo que has pedido.</p></div></div>
<section class="seccion-corta"><div class="container">
	<c:choose>
		<c:when test="${empty pedidos}"><div class="carrito-vacio"><i class="bi bi-receipt"></i><h2 class="h3 mt-3">Aún no tienes pedidos</h2><p class="text-gris">Cuando hagas tu primer pedido aparecerá aquí.</p><a class="btn btn-sf btn-lg" href="${ctx}/menu">Ver la carta</a></div></c:when>
		<c:otherwise>
			<div class="tarjeta p-0 overflow-hidden"><div class="table-responsive"><table class="table tabla-admin align-middle">
				<thead><tr><th>Pedido</th><th>Fecha</th><th>Modalidad</th><th class="text-center">Platos</th><th>Pago</th><th class="text-end">Total</th><th>Estado</th><th></th></tr></thead>
				<tbody><c:forEach var="p" items="${pedidos}">
					<tr><td><a class="fw-600" href="${ctx}/cliente/pedidos?id=${p.id}"><c:out value="${p.codigo}"/></a></td>
					<td><c:out value="${sf:fechaHora(p.fechaPedido)}"/></td>
					<td><i class="bi ${sf:iconoModalidad(p.modalidad)} me-1 text-granate"></i><c:out value="${sf:etiquetaModalidad(p.modalidad)}"/></td>
					<td class="text-center">${p.items}</td>
					<td><c:out value="${sf:etiquetaMetodo(p.metodoPago)}"/> <sf:estado valor="${p.estadoPago}" tipo="pago"/></td>
					<td class="text-end fw-600"><sf:precio valor="${p.total}"/></td>
					<td><sf:estado valor="${p.estado}"/></td>
					<td class="text-end"><a class="btn btn-sm btn-sf-outline" href="${ctx}/cliente/pedidos?id=${p.id}">Ver</a></td></tr>
				</c:forEach></tbody>
			</table></div></div>
		</c:otherwise>
	</c:choose>
</div></section>
<%@ include file="/WEB-INF/fragmentos/pie-publico.jspf" %>
