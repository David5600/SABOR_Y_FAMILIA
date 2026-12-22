<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<%@ include file="/WEB-INF/fragmentos/cabecera-admin.jspf" %>
<div class="panel-caja" style="max-width:640px"><div class="cuerpo">
	<%@ include file="/WEB-INF/fragmentos/alerta-error.jspf" %>
	<form action="${ctx}/admin/delivery" method="post" novalidate>
		<%@ include file="/WEB-INF/fragmentos/csrf.jspf" %><input type="hidden" name="accion" value="guardar"><input type="hidden" name="id" value="${modo == 'editar' ? z.id : 0}">
		<div class="row g-3">
			<div class="col-12"><label class="form-label" for="nombre">Zona (distrito o sector)</label><input class="form-control" id="nombre" name="nombre" maxlength="80" required value="<c:out value='${z.nombre}'/>"></div>
			<div class="col-md-6"><label class="form-label" for="costoEnvio">Costo de envío (S/)</label><input class="form-control" id="costoEnvio" type="number" name="costoEnvio" min="0" max="500" step="0.01" required value="${z.costoEnvio}"></div>
			<div class="col-md-6"><label class="form-label" for="tiempo">Tiempo estimado (minutos)</label><input class="form-control" id="tiempo" type="number" name="tiempo" min="5" max="240" required value="${z.tiempoEstimadoMin}"></div>
			<div class="col-12"><div class="form-check form-switch"><input class="form-check-input" type="checkbox" role="switch" id="activa" name="activa" ${z.activa ? 'checked' : ''}><label class="form-check-label" for="activa">Zona activa (los clientes pueden elegirla)</label></div></div>
			<div class="col-12 d-flex gap-2 pt-2"><button class="btn btn-sf" type="submit">Guardar</button><a class="btn btn-outline-secondary" href="${ctx}/admin/delivery">Cancelar</a></div>
		</div>
	</form>
</div></div>
<%@ include file="/WEB-INF/fragmentos/pie-admin.jspf" %>
