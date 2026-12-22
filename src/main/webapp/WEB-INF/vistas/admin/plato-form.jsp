<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<%@ include file="/WEB-INF/fragmentos/cabecera-admin.jspf" %>
<div class="row g-4">
<div class="col-xl-8"><div class="panel-caja"><div class="cuerpo">
	<%@ include file="/WEB-INF/fragmentos/alerta-error.jspf" %>
	<form action="${ctx}/admin/platos?_csrf=${csrf}" method="post" enctype="multipart/form-data" novalidate>
		<%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="guardar"><input type="hidden" name="id" value="${modo == 'editar' ? p.id : 0}">
		<div class="row g-3">
			<div class="col-md-8"><label class="form-label" for="nombre">Nombre del plato</label><input class="form-control" id="nombre" name="nombre" maxlength="100" required value="<c:out value='${p.nombre}'/>"></div>
			<div class="col-md-4"><label class="form-label" for="idCategoria">Categoría</label><select class="form-select" id="idCategoria" name="idCategoria" required><option value="">Elige…</option><c:forEach var="c" items="${categorias}"><option value="${c.id}" ${p.idCategoria == c.id ? 'selected' : ''}><c:out value="${c.nombre}"/></option></c:forEach></select></div>
			<div class="col-12"><label class="form-label" for="descripcion">Descripción</label><textarea class="form-control" id="descripcion" name="descripcion" rows="3" maxlength="500"><c:out value="${p.descripcion}"/></textarea></div>
			<div class="col-md-4"><label class="form-label" for="precio">Precio (S/)</label><input class="form-control" id="precio" type="number" name="precio" min="0.10" max="9999.99" step="0.01" required value="${p.precio == null ? '' : p.precio}"></div>
			<div class="col-md-4 d-flex align-items-end"><div class="form-check form-switch mb-2"><input class="form-check-input" type="checkbox" role="switch" id="disponible" name="disponible" ${p.disponible ? 'checked' : ''}><label class="form-check-label" for="disponible">Disponible</label></div></div>
			<div class="col-md-4 d-flex align-items-end"><div class="form-check form-switch mb-2"><input class="form-check-input" type="checkbox" role="switch" id="destacado" name="destacado" ${p.destacado ? 'checked' : ''}><label class="form-check-label" for="destacado">Plato destacado</label></div></div>
			<c:if test="${modo == 'nuevo'}">
				<div class="col-md-4"><label class="form-label" for="stockInicial">Stock inicial (porciones)</label><input class="form-control" id="stockInicial" type="number" name="stockInicial" min="0" max="100000" value="${empty param.stockInicial ? 20 : param.stockInicial}"></div>
				<div class="col-md-4"><label class="form-label" for="stockMinimo">Stock mínimo (alerta)</label><input class="form-control" id="stockMinimo" type="number" name="stockMinimo" min="0" max="100000" value="${empty param.stockMinimo ? 5 : param.stockMinimo}"></div>
			</c:if>
			<div class="col-md-7"><label class="form-label" for="imagen">Fotografía principal</label><input class="form-control" id="imagen" type="file" name="imagen" accept="image/jpeg,image/png,image/webp" data-preview="vista-plato"><div class="form-text">JPG, PNG o WEBP, máximo 3 MB. Medida sugerida 800×600 (4:3). Si no eliges nada se conserva la actual.</div></div>
			<div class="col-md-5"><c:choose><c:when test="${not empty p.imagen and fn:startsWith(p.imagen, 'https://')}"><img id="vista-plato" class="vista-previa" alt="Vista previa de la foto" src="<c:out value='${p.imagen}'/>" data-fallback="${ctx}/img/placeholder.svg"></c:when><c:otherwise><img id="vista-plato" class="vista-previa" alt="Vista previa de la foto" src="${ctx}/${empty p.imagen ? 'img/placeholder.svg' : p.imagen}" data-fallback="${ctx}/img/placeholder.svg"></c:otherwise></c:choose></div>
			<div class="col-12"><details><summary class="small text-gris">Opciones avanzadas: usar una imagen que ya está en el proyecto</summary><div class="mt-2"><label class="form-label" for="imagenRuta">Ruta de imagen</label><input class="form-control" id="imagenRuta" name="imagenRuta" maxlength="240" placeholder="img/platos/entradas/mi-plato.jpg" value="<c:out value='${param.imagenRuta}'/>"><div class="form-text">Copia tu foto en <code>src/main/webapp/img/platos/…</code> y escribe aquí su ruta. Debe empezar con <code>img/</code>.</div></div></details></div>
			<div class="col-12 d-flex gap-2 pt-2"><button class="btn btn-sf" type="submit">Guardar plato</button><a class="btn btn-outline-secondary" href="${ctx}/admin/platos">Cancelar</a></div>
		</div>
	</form>
</div></div></div>

<c:if test="${modo == 'editar'}">
<div class="col-xl-4"><div class="panel-caja"><div class="cabecera"><h2>Galería de fotos</h2></div><div class="cuerpo">
	<p class="text-gris small">Estas fotos se muestran como carrusel en la ventana de detalle del plato.</p>
	<c:choose><c:when test="${empty p.galeria}"><p class="text-gris small fst-italic">Este plato no tiene fotos adicionales.</p></c:when>
	<c:otherwise><div class="galeria-admin mb-3"><c:forEach var="g" items="${p.galeria}"><figure><sf:imagen ruta="${g.ruta}" alt="Foto de galería"/>
		<form action="${ctx}/admin/platos" method="post" data-confirm="¿Quitar esta foto de la galería?"><%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="galeria-eliminar"><input type="hidden" name="id" value="${p.id}"><input type="hidden" name="idImagen" value="${g.id}"><button class="btn btn-icono btn-sm btn-light" style="width:30px;height:30px" type="submit" aria-label="Quitar foto"><i class="bi bi-trash text-danger"></i></button></form></figure></c:forEach></div></c:otherwise></c:choose>
	<form action="${ctx}/admin/platos?_csrf=${csrf}" method="post" enctype="multipart/form-data"><%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="galeria-agregar"><input type="hidden" name="id" value="${p.id}">
		<label class="form-label" for="foto">Agregar una foto</label><input class="form-control mb-2" id="foto" type="file" name="foto" accept="image/jpeg,image/png,image/webp" required><button class="btn btn-sf-outline btn-sm" type="submit"><i class="bi bi-plus-lg"></i> Subir a la galería</button></form>
</div></div></div>
</c:if>
</div>
<%@ include file="/WEB-INF/fragmentos/pie-admin.jspf" %>
