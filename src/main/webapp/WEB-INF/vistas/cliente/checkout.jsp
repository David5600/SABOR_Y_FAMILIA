<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<c:set var="titulo" value="Confirmar pedido"/><c:set var="nav" value=""/><c:set var="scriptsPagina" value="checkout.js"/>
<c:set var="carro" value="${sessionScope.carrito}"/>
<c:set var="modSel" value="${empty param.modalidad ? 'DELIVERY' : param.modalidad}"/>
<c:set var="pago" value="${empty param.metodoPago ? 'EFECTIVO' : param.metodoPago}"/>
<%@ include file="/WEB-INF/fragmentos/cabecera-publica.jspf" %>
<div class="encabezado-pagina"><div class="container"><div class="migas"><a href="${ctx}/inicio">Inicio</a> / <a href="${ctx}/carrito">Carrito</a> / Confirmar pedido</div><h1>Confirmar pedido</h1><p>Elige cómo lo quieres recibir y cómo vas a pagar.</p></div></div>
<section class="seccion-corta"><div class="container">
	<%@ include file="/WEB-INF/fragmentos/alerta-error.jspf" %>
	<form id="form-checkout" action="${ctx}/cliente/checkout" method="post" novalidate data-subtotal="${carro.subtotal}">
		<%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="confirmar">
		<div class="row g-4">
			<div class="col-lg-8">
				<div class="tarjeta mb-4">
					<div class="paso-titulo"><span class="num">1</span><h2>¿Cómo quieres tu pedido?</h2></div>
					<div class="opciones tres mb-4">
						<label class="opcion-card"><input type="radio" name="modalidad" value="DELIVERY" ${modSel == 'DELIVERY' ? 'checked' : ''}><span class="opcion-cuerpo"><i class="bi bi-bicycle"></i><strong>Delivery</strong><small>Lo llevamos a tu casa</small></span></label>
						<label class="opcion-card"><input type="radio" name="modalidad" value="RECOJO" ${modSel == 'RECOJO' ? 'checked' : ''}><span class="opcion-cuerpo"><i class="bi bi-bag-check"></i><strong>Recojo en local</strong><small>Tú pasas a recogerlo</small></span></label>
						<label class="opcion-card"><input type="radio" name="modalidad" value="MESA" ${modSel == 'MESA' ? 'checked' : ''}><span class="opcion-cuerpo"><i class="bi bi-cup-hot"></i><strong>Atención en mesa</strong><small>Come en el local</small></span></label>
					</div>

					<div class="bloque-modalidad" data-modalidad="DELIVERY">
						<div class="row g-3">
							<div class="col-md-6"><label class="form-label" for="idZona">Zona de reparto</label>
								<select class="form-select" id="idZona" name="idZona" data-requerido-en-modalidad="1">
									<option value="" data-costo="0">Elige tu zona…</option>
									<c:forEach var="z" items="${zonas}"><option value="${z.id}" data-costo="${z.costoEnvio}" ${param.idZona == z.id ? 'selected' : ''}><c:out value="${z.nombre}"/> — <c:out value="${sf:dinero(z.costoEnvio)}"/> · ~${z.tiempoEstimadoMin} min</option></c:forEach>
								</select></div>
							<div class="col-md-6"><label class="form-label" for="telefonoEntrega">Teléfono de contacto</label><input class="form-control" id="telefonoEntrega" name="telefonoEntrega" inputmode="numeric" maxlength="9" data-requerido-en-modalidad="1" value="<c:out value='${empty param.telefonoEntrega ? usuarioPedido.telefono : param.telefonoEntrega}'/>"></div>
							<div class="col-12"><label class="form-label" for="direccion">Dirección de entrega</label><input class="form-control" id="direccion" name="direccion" maxlength="200" placeholder="Calle / avenida, número, distrito" data-requerido-en-modalidad="1" value="<c:out value='${param.direccion}'/>"></div>
							<div class="col-12"><label class="form-label" for="referenciaEntrega">Referencia</label><input class="form-control" id="referenciaEntrega" name="referenciaEntrega" maxlength="200" placeholder="Ej. Casa de rejas negras, frente al parque" value="<c:out value='${param.referenciaEntrega}'/>"></div>
						</div>
						<c:if test="${pedidoMinimoDelivery.signum() > 0}"><p class="form-text mt-2 mb-0"><i class="bi bi-info-circle"></i> Pedido mínimo para delivery: <c:out value="${sf:dinero(pedidoMinimoDelivery)}"/>.</p></c:if>
					</div>

					<div class="bloque-modalidad" data-modalidad="RECOJO" hidden>
						<label class="form-label" for="fechaRecojo">Fecha y hora estimada de recojo</label>
						<input class="form-control" style="max-width:320px" type="datetime-local" id="fechaRecojo" name="fechaRecojo" data-requerido-en-modalidad="1" min="${sf:inputFechaHora(minimoRecojo)}" max="${sf:inputFechaHora(maximoRecojo)}" value="<c:out value='${empty param.fechaRecojo ? sf:inputFechaHora(minimoRecojo) : param.fechaRecojo}'/>">
						<p class="form-text mt-2 mb-0"><i class="bi bi-info-circle"></i> Atendemos de <c:out value="${cfg.hora_apertura}"/> a <c:out value="${cfg.hora_cierre}"/>. Recoge en <c:out value="${cfg.direccion}"/>.</p>
					</div>

					<div class="bloque-modalidad" data-modalidad="MESA" hidden>
						<c:choose>
							<c:when test="${empty mesas}"><div class="alert alert-warning mb-0">Por ahora no hay mesas disponibles. Prueba con delivery o recojo en local.</div></c:when>
							<c:otherwise>
								<label class="form-label">Elige tu mesa</label>
								<div class="mesas-grid"><c:forEach var="m" items="${mesas}"><label class="opcion-card mesa-opcion"><input type="radio" name="idMesa" value="${m.id}" data-requerido-en-modalidad="1" ${param.idMesa == m.id ? 'checked' : ''}><span class="opcion-cuerpo"><span class="numero">${m.numero}</span><small class="d-block">${m.capacidad} personas</small><small class="d-block"><c:out value="${m.ubicacion}"/></small></span></label></c:forEach></div>
							</c:otherwise>
						</c:choose>
					</div>
				</div>

				<div class="tarjeta mb-4">
					<div class="paso-titulo"><span class="num">2</span><h2>Método de pago</h2></div>
					<div class="opciones cuatro mb-3">
						<c:forEach var="m" items="${metodos}"><label class="opcion-card"><input type="radio" name="metodoPago" value="${m.codigo}" ${pago == m.codigo ? 'checked' : ''}><span class="opcion-cuerpo"><i class="bi ${m.icono}"></i><strong><c:out value="${m.etiqueta}"/></strong></span></label></c:forEach>
					</div>
					<div class="bloque-pago" data-pago="EFECTIVO"><p class="text-gris mb-0"><i class="bi bi-cash-coin"></i> Pagarás en efectivo al recibir tu pedido (o en el local). Si necesitas vuelto, avísanos en las observaciones.</p></div>
					<div class="bloque-pago" data-pago="TARJETA" hidden>
						<label class="form-label" for="titular">Nombre del titular</label><input class="form-control" style="max-width:380px" id="titular" name="titular" maxlength="60" autocomplete="off" value="<c:out value='${param.titular}'/>">
						<div class="aviso-simulado mt-3"><i class="bi bi-shield-check"></i> <strong>Pago simulado.</strong> No pedimos ni guardamos números de tarjeta: al confirmar verás una aprobación de prueba.</div>
					</div>
					<div class="bloque-pago" data-pago="CELULAR" hidden>
						<label class="form-label" for="celularPago" id="etiqueta-celular">Celular con Yape</label><input class="form-control" style="max-width:260px" id="celularPago" name="celularPago" inputmode="numeric" maxlength="9" placeholder="9XXXXXXXX" autocomplete="off" value="<c:out value='${param.celularPago}'/>">
						<div class="aviso-simulado mt-3"><i class="bi bi-shield-check"></i> <strong>Pago simulado.</strong> No se conecta con ninguna billetera ni banco; guardamos solo los últimos 3 dígitos del celular.</div>
					</div>
				</div>

				<div class="tarjeta">
					<div class="paso-titulo"><span class="num">3</span><h2>Detalles finales</h2></div>
					<div class="row g-3">
						<div class="col-md-5"><label class="form-label" for="cupon">¿Tienes un cupón?</label><div class="input-group"><input class="form-control" style="border-radius:12px 0 0 12px;text-transform:uppercase" id="cupon" name="cupon" maxlength="30" placeholder="BIENVENIDO10" autocomplete="off" value="<c:out value='${param.cupon}'/>"><button class="btn btn-sf-outline" style="border-radius:0 12px 12px 0" type="button" id="btn-cupon" data-multiple>Aplicar</button></div><div class="form-text" id="cupon-msg" aria-live="polite"></div></div>
						<div class="col-md-7"><label class="form-label" for="observaciones">Observaciones (opcional)</label><input class="form-control" id="observaciones" name="observaciones" maxlength="300" placeholder="Ej. sin ají, con poca sal…" value="<c:out value='${param.observaciones}'/>"></div>
					</div>
				</div>
			</div>

			<div class="col-lg-4"><div class="tarjeta resumen-pedido">
				<h2 class="h5 mb-3">Tu pedido</h2>
				<c:forEach var="i" items="${carro.items}"><div class="d-flex justify-content-between small mb-2"><span>${i.cantidad} × <c:out value="${i.nombre}"/></span><span class="fw-500"><sf:precio valor="${i.subtotal}"/></span></div></c:forEach>
				<hr>
				<div class="linea-resumen"><span>Subtotal</span><strong><sf:precio valor="${carro.subtotal}"/></strong></div>
				<div class="linea-resumen" id="res-envio-fila" hidden><span>Costo de envío</span><span id="res-envio">S/ 0.00</span></div>
				<div class="linea-resumen text-success" id="res-descuento-fila" hidden><span>Descuento</span><span id="res-descuento">- S/ 0.00</span></div>
				<div class="linea-resumen total"><span>Total a pagar</span><span id="res-total"><sf:precio valor="${carro.subtotal}"/></span></div>
				<button class="btn btn-sf w-100 btn-lg mt-3" type="submit"><i class="bi bi-check2-circle me-1"></i> Confirmar pedido</button>
				<p class="small text-gris text-center mt-2 mb-0">El total final lo confirma el sistema con los precios vigentes.</p>
				<a class="d-block text-center mt-2 small" href="${ctx}/carrito"><i class="bi bi-arrow-left"></i> Volver al carrito</a>
			</div></div>
		</div>
	</form>
</div></section>
<div class="superposicion-pago" id="pago-procesando" role="alert" aria-live="assertive"><div class="caja"><div class="spinner-sf"></div><h2 class="h5">Procesando pago simulado…</h2><p class="text-gris small mb-0">Aprobando tu pago con <span id="pago-metodo"></span>. Esto es solo una simulación.</p></div></div>
<%@ include file="/WEB-INF/fragmentos/pie-publico.jspf" %>
