package filtro;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import dao.DAOFactory;
import entidad.Usuario;
import util.Constantes;
import util.SesionProject;

/**
 * Protege los paneles. Cada zona de la URL admite un unico tipo de cuenta:
 *   /admin/*       -> ADMINISTRADOR
 *   /trabajador/*  -> TRABAJADOR
 *   /cliente/*     -> USUARIO (cliente)
 *   /cuenta/*      -> cualquier cuenta con sesion iniciada
 * Ademas, cada pocos minutos comprueba en la base que la cuenta siga activa y con el mismo rol.
 */
// Se registra en WEB-INF/web.xml (alli se fija el orden de ejecucion)
public class AccesoFiltro implements Filter {

	private static final long REVALIDAR_CADA_MS = 2 * 60 * 1000L;
	private static final String ATRIBUTO_VERIFICADO = "cuentaVerificadaEn";

	@Override
	public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
			throws IOException, ServletException {
		HttpServletRequest req = (HttpServletRequest) request;
		HttpServletResponse resp = (HttpServletResponse) response;

		Usuario usuario = SesionProject.getUsuario(req);
		if (usuario == null) {
			irALogin(req, resp);
			return;
		}

		if (!sigueVigente(req, usuario)) {
			SesionProject.cerrar(req);
			irALogin(req, resp);
			return;
		}

		String zona = req.getServletPath();
		boolean permitido;
		if (zona.startsWith("/admin")) {
			permitido = usuario.isAdministrador();
		} else if (zona.startsWith("/trabajador")) {
			permitido = usuario.isTrabajador();
		} else if (zona.startsWith("/cliente")) {
			permitido = usuario.isCliente();
		} else {
			permitido = true;
		}

		if (!permitido) {
			resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Tu tipo de cuenta no tiene acceso a esta sección.");
			return;
		}

		// Las pantallas privadas nunca deben quedar en la cache del navegador
		resp.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");
		resp.setHeader("Pragma", "no-cache");
		chain.doFilter(request, response);
	}

	private boolean sigueVigente(HttpServletRequest req, Usuario usuario) {
		HttpSession sesion = req.getSession(false);
		Long ultima = (Long) sesion.getAttribute(ATRIBUTO_VERIFICADO);
		long ahora = System.currentTimeMillis();
		if (ultima != null && ahora - ultima < REVALIDAR_CADA_MS) {
			return true;
		}
		Usuario actual = DAOFactory.getDaoFactory(DAOFactory.MYSQL).getUsuario().obtener(usuario.getId());
		boolean vigente = actual != null && actual.isEstado() && actual.getRol().equals(usuario.getRol());
		if (vigente) {
			sesion.setAttribute(ATRIBUTO_VERIFICADO, ahora);
		}
		return vigente;
	}

	private void irALogin(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		if ("GET".equalsIgnoreCase(req.getMethod())) {
			String destino = req.getServletPath() + (req.getQueryString() == null ? "" : "?" + req.getQueryString());
			req.getSession(true).setAttribute(Constantes.SESION_DESTINO, destino);
		}
		resp.sendRedirect(req.getContextPath() + "/login?motivo="
				+ URLEncoder.encode("sesion", StandardCharsets.UTF_8));
	}
}
