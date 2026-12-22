<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<c:set var="titulo" value="Pedido ${pedido.codigo}"/>
<%@ include file="/WEB-INF/fragmentos/cabecera-trabajador.jspf" %>
<div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3"><a class="btn btn-sf-outline btn-sm" href="${ctx}/trabajador/pedidos"><i class="bi bi-arrow-left"></i> Volver a pedidos</a></div>
<%@ include file="/WEB-INF/fragmentos/pedido-cuerpo.jspf" %>
<%@ include file="/WEB-INF/fragmentos/pie-trabajador.jspf" %>
