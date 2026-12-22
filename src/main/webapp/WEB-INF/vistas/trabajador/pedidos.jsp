<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<c:set var="titulo" value="Pedidos"/>
<%@ include file="/WEB-INF/fragmentos/cabecera-trabajador.jspf" %>
<div <c:if test="${grupo != 'FINALIZADOS'}">data-refresh="45"</c:if>>
<div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
	<div><h1 class="h3 m-0">Pedidos</h1><small class="text-gris">Hola, <c:out value="${sf:primerNombre(yo.nombres)}"/> · <c:out value="${sf:fechaLarga(hoy)}"/></small></div>
	<c:if test="${grupo != 'FINALIZADOS'}"><small class="text-gris"><i class="bi bi-arrow-repeat"></i> Esta lista se actualiza sola cada 45 segundos</small></c:if>
</div>
<div class="pestanas-pedidos mb-3">
	<a class="pestana ${grupo == 'POR_ATENDER' ? 'activo' : ''}" href="${ctx}/trabajador/pedidos?grupo=POR_ATENDER"><i class="bi bi-bell"></i> Por atender <span class="conteo">${nPorAtender}</span></a>
	<a class="pestana ${grupo == 'EN_CURSO' ? 'activo' : ''}" href="${ctx}/trabajador/pedidos?grupo=EN_CURSO"><i class="bi bi-fire"></i> En curso <span class="conteo">${nEnCurso}</span></a>
	<a class="pestana ${grupo == 'FINALIZADOS' ? 'activo' : ''}" href="${ctx}/trabajador/pedidos?grupo=FINALIZADOS"><i class="bi bi-check2-all"></i> Finalizados</a>
</div>
<form class="filtros-admin mb-4" method="get" action="${ctx}/trabajador/pedidos" data-auto-submit>
	<input type="hidden" name="grupo" value="${grupo}">
	<div class="row g-2 align-items-end">
		<div class="col-md-4"><label class="form-label small" for="modalidad">Modalidad</label><select class="form-select" id="modalidad" name="modalidad"><option value="">Todas</option><option value="DELIVERY" ${modalidad == 'DELIVERY' ? 'selected' : ''}>Delivery</option><option value="RECOJO" ${modalidad == 'RECOJO' ? 'selected' : ''}>Recojo en local</option><option value="MESA" ${modalidad == 'MESA' ? 'selected' : ''}>Atención en mesa</option></select></div>
		<div class="col-md-5"><label class="form-label small" for="q">Código o cliente</label><input class="form-control" id="q" name="q" maxlength="80" placeholder="SF-000012 o nombre" value="<c:out value='${q}'/>"></div>
		<div class="col-md-3 d-flex gap-2"><button class="btn btn-sf btn-sm flex-grow-1" type="submit" data-multiple><i class="bi bi-search"></i> Buscar</button><a class="btn btn-outline-secondary btn-sm" href="${ctx}/trabajador/pedidos?grupo=${grupo}" aria-label="Limpiar filtros"><i class="bi bi-x-lg"></i></a></div>
	</div>
</form>
<c:choose>
	<c:when test="${empty pedidos}"><div class="tabla-vacia panel-caja"><i class="bi bi-inbox"></i>No hay pedidos en esta lista.</div></c:when>
	<c:otherwise>
		<div class="row g-3">
			<c:forEach var="p" items="${pedidos}">
				<div class="col-md-6 col-xl-4">
					<div class="pedido-ficha m-${p.modalidad}">
						<div class="d-flex justify-content-between align-items-start mb-2">
							<div><a class="h5 m-0 fw-600" href="${ctx}/trabajador/pedidos?id=${p.id}"><c:out value="${p.codigo}"/></a><div class="small text-gris"><c:out value="${sf:fechaHora(p.fechaPedido)}"/></div></div>
							<sf:estado valor="${p.estado}"/>
						</div>
						<div class="mb-2"><span class="etiqueta-modalidad"><i class="bi ${sf:iconoModalidad(p.modalidad)}"></i><c:out value="${sf:etiquetaModalidad(p.modalidad)}"/></span>
							<c:if test="${p.modalidad == 'MESA' and p.numeroMesa != null}"><strong class="ms-2">Mesa ${p.numeroMesa}</strong></c:if>
							<c:if test="${p.modalidad == 'RECOJO' and p.fechaRecojo != null}"><span class="ms-2 small">recoge <strong><c:out value="${sf:fechaHora(p.fechaRecojo)}"/></strong></span></c:if></div>
						<div class="small mb-1"><i class="bi bi-person text-gris"></i> <c:out value="${p.cliente}"/> · <i class="bi bi-telephone text-gris"></i> <c:out value="${p.telefonoCliente}"/></div>
						<div class="small mb-3 text-gris">${p.items} ${p.items == 1 ? 'plato' : 'platos'} · <c:out value="${sf:etiquetaMetodo(p.metodoPago)}"/> (<c:out value="${sf:etiquetaEstadoPago(p.estadoPago)}"/>)</div>
						<div class="mt-auto d-flex justify-content-between align-items-center gap-2 flex-wrap">
							<span class="precio"><sf:precio valor="${p.total}"/></span>
							<div class="d-flex gap-2">
								<a class="btn btn-sm btn-outline-secondary" href="${ctx}/trabajador/pedidos?id=${p.id}">Detalle</a>
								<c:if test="${not empty p.siguientesEstados}">
									<c:set var="sig" value="${p.siguientesEstados[0]}"/>
									<form action="${ctx}/trabajador/pedidos" method="post" class="m-0"><%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="id" value="${p.id}"><button class="btn btn-sm btn-sf" type="submit" name="nuevo" value="${sig.codigo}"><c:out value="${sig.etiqueta}"/> <i class="bi bi-chevron-right"></i></button></form>
								</c:if>
							</div>
						</div>
					</div>
				</div>
			</c:forEach>
		</div>
	</c:otherwise>
</c:choose>
</div>
<%@ include file="/WEB-INF/fragmentos/pie-trabajador.jspf" %>
