<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<%@ include file="/WEB-INF/fragmentos/cabecera-admin.jspf" %>
<div class="panel-caja" style="max-width:860px"><div class="cuerpo">
	<%@ include file="/WEB-INF/fragmentos/alerta-error.jspf" %>
	<form action="${ctx}/admin/promociones?_csrf=${csrf}" method="post" enctype="multipart/form-data" novalidate>
		<%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="guardar"><input type="hidden" name="id" value="${modo == 'editar' ? p.id : 0}">
		<div class="row g-3">
			<div class="col-md-8"><label class="form-label" for="titulo">Título</label><input class="form-control" id="titulo" name="titulo" maxlength="100" required value="<c:out value='${p.titulo}'/>"></div>
			<div class="col-md-4"><label class="form-label" for="codigo">Código de cupón</label><input class="form-control" style="text-transform:uppercase" id="codigo" name="codigo" maxlength="30" required value="<c:out value='${p.codigo}'/>"></div>
			<div class="col-12"><label class="form-label" for="descripcion">Descripción</label><input class="form-control" id="descripcion" name="descripcion" maxlength="300" value="<c:out value='${p.descripcion}'/>"></div>
			<div class="col-md-4"><label class="form-label" for="tipo">Tipo de descuento</label><select class="form-select" id="tipo" name="tipo"><c:forEach var="t" items="${tipos}"><option value="${t.codigo}" ${p.tipo == t.codigo ? 'selected' : ''}><c:out value="${t.etiqueta}"/></option></c:forEach></select></div>
			<div class="col-md-4"><label class="form-label" for="valor">Valor</label><input class="form-control" id="valor" type="number" name="valor" min="0.01" max="1000" step="0.01" required value="${p.valor}"></div>
			<div class="col-md-4"><label class="form-label" for="minimoCompra">Compra mínima (S/)</label><input class="form-control" id="minimoCompra" type="number" name="minimoCompra" min="0" max="5000" step="0.01" required value="${p.minimoCompra}"></div>
			<div class="col-md-4"><label class="form-label" for="fechaInicio">Válida desde</label><input class="form-control" id="fechaInicio" type="date" name="fechaInicio" required value="${sf:inputFecha(p.fechaInicio)}"></div>
			<div class="col-md-4"><label class="form-label" for="fechaFin">Válida hasta</label><input class="form-control" id="fechaFin" type="date" name="fechaFin" required value="${sf:inputFecha(p.fechaFin)}"></div>
			<div class="col-md-4 d-flex align-items-end"><div class="form-check form-switch mb-2"><input class="form-check-input" type="checkbox" role="switch" id="activa" name="activa" ${p.activa ? 'checked' : ''}><label class="form-check-label" for="activa">Promoción activa</label></div></div>
			<div class="col-md-7"><label class="form-label" for="imagen">Imagen (800×400 aprox.)</label><input class="form-control" id="imagen" type="file" name="imagen" accept="image/jpeg,image/png,image/webp" data-preview="vista-promo"><div class="form-text">JPG, PNG o WEBP, máximo 3 MB. Si no eliges nada se conserva la actual.</div></div>
			<div class="col-md-5"><img id="vista-promo" class="vista-previa" alt="Vista previa" src="${ctx}/${empty p.imagen ? 'img/placeholder.svg' : p.imagen}" data-fallback="${ctx}/img/placeholder.svg"></div>
			<div class="col-12 d-flex gap-2 pt-2"><button class="btn btn-sf" type="submit">Guardar</button><a class="btn btn-outline-secondary" href="${ctx}/admin/promociones">Cancelar</a></div>
		</div>
	</form>
</div></div>
<%@ include file="/WEB-INF/fragmentos/pie-admin.jspf" %>
