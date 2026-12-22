<%@ include file="/WEB-INF/fragmentos/taglibs.jspf" %>
<%@ page isErrorPage="false" %>
<c:set var="titulo" value="${errorTitulo}"/><c:set var="nav" value=""/>
<%@ include file="/WEB-INF/fragmentos/cabecera-publica.jspf" %>
<section class="seccion"><div class="container text-center" style="max-width:640px">
	<div class="cifra-destacada" style="font-size:5rem"><c:out value="${errorCodigo}"/></div>
	<h1 class="h2 mt-2"><c:out value="${errorTitulo}"/></h1>
	<p class="text-gris"><c:out value="${errorMensaje}"/></p>
	<c:if test="${errorPistaConfiguracion}"><div class="alert alert-warning text-start small"><strong>¿Estás configurando el proyecto?</strong> Revisa que MySQL esté encendido, que hayas ejecutado <code>BD_SABOR_FAMILIA.sql</code> y que el usuario y la contraseña de <code>database.properties</code> sean los tuyos. El detalle exacto está en la consola de Tomcat.</div></c:if>
	<div class="d-flex gap-2 justify-content-center flex-wrap"><a class="btn btn-sf" href="${ctx}/inicio"><i class="bi bi-house"></i> Ir al inicio</a><a class="btn btn-sf-outline" href="${ctx}/menu">Ver la carta</a></div>
</div></section>
<%@ include file="/WEB-INF/fragmentos/pie-publico.jspf" %>
