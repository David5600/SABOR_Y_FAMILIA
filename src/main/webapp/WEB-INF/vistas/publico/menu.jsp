<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<c:set var="titulo" value="Menú"/><c:set var="nav" value="menu"/><c:set var="scriptsPagina" value="menu.js"/>
<%@ include file="/WEB-INF/fragmentos/cabecera-publica.jspf" %>

<div class="encabezado-pagina pb-5">
	<div class="container"><div class="migas"><a href="${ctx}/inicio">Inicio</a> / Menú</div>
		<h1>Nuestra carta</h1><p>Busca tu plato favorito, filtra por categoría o por precio y agrégalo a tu pedido.</p></div>
</div>

<div class="container">
	<form class="barra-filtros" method="get" action="${ctx}/menu" role="search" aria-label="Buscar y filtrar platos" data-auto-submit>
		<div class="row g-2 align-items-end">
			<div class="col-lg-4">
				<label class="form-label" for="buscador">Buscar plato</label>
				<div class="input-group"><span class="input-group-text bg-white border-end-0" style="border-radius:12px 0 0 12px"><i class="bi bi-search"></i></span>
				<input class="form-control border-start-0" id="buscador" type="search" name="q" maxlength="100" placeholder="Ej. lomo, ceviche, chicha…" value="<c:out value='${fq}'/>" autocomplete="off"></div>
			</div>
			<div class="col-6 col-lg-2">
				<label class="form-label" for="f-cat">Categoría</label>
				<select class="form-select" id="f-cat" name="cat"><option value="0">Todas</option>
					<c:forEach var="c" items="${categorias}"><option value="${c.id}" ${fcat == c.id ? 'selected' : ''}><c:out value="${c.nombre}"/></option></c:forEach></select>
			</div>
			<div class="col-3 col-lg-1"><label class="form-label" for="f-min">Desde S/</label><input class="form-control" id="f-min" type="number" name="min" min="0" max="9999" step="0.50" value="<c:out value='${fmin}'/>" placeholder="0"></div>
			<div class="col-3 col-lg-1"><label class="form-label" for="f-max">Hasta S/</label><input class="form-control" id="f-max" type="number" name="max" min="0" max="9999" step="0.50" value="<c:out value='${fmax}'/>" placeholder="∞"></div>
			<div class="col-6 col-lg-2">
				<label class="form-label" for="f-orden">Ordenar por</label>
				<select class="form-select" id="f-orden" name="orden">
					<option value="NOMBRE" ${forden == 'NOMBRE' ? 'selected' : ''}>Por categorías</option>
					<option value="PRECIO_ASC" ${forden == 'PRECIO_ASC' ? 'selected' : ''}>Precio: menor a mayor</option>
					<option value="PRECIO_DESC" ${forden == 'PRECIO_DESC' ? 'selected' : ''}>Precio: mayor a menor</option>
				</select>
			</div>
			<div class="col-6 col-lg-2 d-flex gap-2">
				<button class="btn btn-sf flex-grow-1" type="submit" data-multiple><i class="bi bi-funnel"></i> Filtrar</button>
				<c:if test="${hayFiltros}"><a class="btn btn-outline-secondary" href="${ctx}/menu" title="Quitar filtros" aria-label="Quitar filtros"><i class="bi bi-x-lg"></i></a></c:if>
			</div>
		</div>
	</form>

	<nav class="chips-categorias" aria-label="Categorías">
		<a class="chip ${fcat == 0 ? 'activo' : ''}" href="${ctx}/menu">Todo</a>
		<c:forEach var="c" items="${categorias}"><a class="chip ${fcat == c.id ? 'activo' : ''}" href="${ctx}/menu?cat=${c.id}"><c:out value="${c.nombre}"/> <span class="n">${c.totalPlatos}</span></a></c:forEach>
	</nav>

	<p class="text-gris small mt-3 mb-0" aria-live="polite"><strong>${productos.size()}</strong> ${productos.size() == 1 ? 'plato encontrado' : 'platos encontrados'}<c:if test="${not empty fq}"> para “<c:out value="${fq}"/>”</c:if></p>

	<div class="pb-5">
	<c:choose>
		<c:when test="${empty productos}">
			<div class="sin-resultados"><i class="bi bi-emoji-frown"></i><h2 class="h4 mt-3">No encontramos platos con esos filtros</h2><p>Prueba con otra palabra o quita algún filtro.</p><a class="btn btn-sf" href="${ctx}/menu">Ver toda la carta</a></div>
		</c:when>
		<c:when test="${porPrecio}">
			<div class="row g-4 mt-1">
				<c:forEach var="p" items="${productos}"><div class="col-sm-6 col-lg-4 col-xl-3 plato-item" data-nombre="<c:out value='${p.nombre}'/>"><%@ include file="/WEB-INF/fragmentos/tarjeta-plato.jspf" %></div></c:forEach>
			</div>
		</c:when>
		<c:otherwise>
			<c:forEach var="g" items="${grupos}">
				<section class="grupo-menu" aria-label="<c:out value='${g.key}'/>">
					<div class="titulo-grupo"><h2><c:out value="${g.key}"/></h2></div>
					<div class="row g-4">
						<c:forEach var="p" items="${g.value}"><div class="col-sm-6 col-lg-4 col-xl-3 plato-item" data-nombre="<c:out value='${p.nombre}'/>"><%@ include file="/WEB-INF/fragmentos/tarjeta-plato.jspf" %></div></c:forEach>
					</div>
				</section>
			</c:forEach>
		</c:otherwise>
	</c:choose>
	<div class="sin-resultados" id="sin-resultados-vivo" hidden><i class="bi bi-search"></i><h2 class="h5 mt-3">Ningún plato coincide con lo que escribes</h2><p>Pulsa Enter para buscar también en las descripciones.</p></div>
	</div>
</div>

<%@ include file="/WEB-INF/fragmentos/modal-plato.jspf" %>
<%@ include file="/WEB-INF/fragmentos/pie-publico.jspf" %>
