<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<%@ include file="/WEB-INF/fragmentos/cabecera-admin.jspf" %>
<div class="panel-caja" style="max-width:820px"><div class="cuerpo">
	<%@ include file="/WEB-INF/fragmentos/alerta-error.jspf" %>
	<form action="${ctx}/admin/categorias?_csrf=${csrf}" method="post" enctype="multipart/form-data" novalidate>
		<%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="guardar"><input type="hidden" name="id" value="${modo == 'editar' ? c.id : 0}">
		<div class="row g-3">
			<div class="col-md-8"><label class="form-label" for="nombre">Nombre</label><input class="form-control" id="nombre" name="nombre" maxlength="60" required value="<c:out value='${c.nombre}'/>"></div>
			<div class="col-md-4"><label class="form-label" for="orden">Orden en la carta</label><input class="form-control" id="orden" type="number" name="orden" min="0" max="999" required value="${c.orden}"></div>
			<div class="col-12"><label class="form-label" for="descripcion">Descripción</label><input class="form-control" id="descripcion" name="descripcion" maxlength="255" value="<c:out value='${c.descripcion}'/>"></div>
			<div class="col-md-6"><label class="form-label" for="imagen">Imagen de la categoría</label><input class="form-control" id="imagen" type="file" name="imagen" accept="image/jpeg,image/png,image/webp" data-preview="vista-cat"><div class="form-text">JPG, PNG o WEBP, máximo 3 MB (formato sugerido 600×400). Si no eliges nada, se conserva la actual.</div></div>
			<div class="col-md-6"><img id="vista-cat" class="vista-previa" alt="Vista previa" src="${ctx}/${empty c.imagen ? 'img/placeholder.svg' : c.imagen}" data-fallback="${ctx}/img/placeholder.svg"></div>
			<div class="col-12"><div class="form-check form-switch"><input class="form-check-input" type="checkbox" role="switch" id="activa" name="activa" ${c.estado ? 'checked' : ''}><label class="form-check-label" for="activa">Categoría visible en la carta</label></div></div>
			<div class="col-12 d-flex gap-2 pt-2"><button class="btn btn-sf" type="submit">Guardar</button><a class="btn btn-outline-secondary" href="${ctx}/admin/categorias">Cancelar</a></div>
		</div>
	</form>
</div></div>
<%@ include file="/WEB-INF/fragmentos/pie-admin.jspf" %>
