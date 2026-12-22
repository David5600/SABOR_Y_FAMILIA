package servlet;

import java.io.IOException;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import dao.DAOFactory;
import entidad.Usuario;
import util.Constantes;
import util.Flash;
import util.NegocioException;
import util.SesionProject;
import util.Validador;

/**
 * Base de todos los servlets: acceso a la fabrica de DAO, lectura segura de parametros,
 * mensajes flash y envio a las vistas (las JSP viven en WEB-INF y nunca se piden directamente).
 */
public abstract class BaseServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;

	protected static final String VISTAS = "/WEB-INF/vistas/";
	protected final transient DAOFactory fabrica = DAOFactory.getDaoFactory(DAOFactory.MYSQL);

	/** Un error de negocio no atrapado por el servlet vuelve a su pantalla principal con el mensaje. */
	@Override
	protected void service(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		try {
			super.service(req, resp);
		} catch (NegocioException e) {
			if (resp.isCommitted()) {
				throw e;
			}
			Flash.error(req, e.getMessage());
			redirigir(req, resp, req.getServletPath());
		}
	}

	// ----------------------------------------------------------------- vistas

	protected void mostrar(HttpServletRequest req, HttpServletResponse resp, String vista)
			throws ServletException, IOException {
		Flash.transferir(req);
		req.setAttribute("csrf", SesionProject.getCsrf(req));
		req.setAttribute("hoy", java.time.LocalDate.now());
		req.setAttribute("carritoCantidad", SesionProject.getCarrito(req).getCantidadTotal());
		resp.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");
		req.getRequestDispatcher(VISTAS + vista + ".jsp").forward(req, resp);
	}

	/** Redirige a una ruta de la aplicacion (por ejemplo "/menu?cat=3"). */
	protected void redirigir(HttpServletRequest req, HttpServletResponse resp, String ruta) throws IOException {
		resp.sendRedirect(resp.encodeRedirectURL(req.getContextPath() + ruta));
	}

	protected void json(HttpServletResponse resp, int estado, String cuerpo) throws IOException {
		resp.setStatus(estado);
		resp.setContentType("application/json;charset=UTF-8");
		resp.setHeader("Cache-Control", "no-store");
		resp.getWriter().write(cuerpo);
	}

	protected static String jsonTexto(String texto) {
		if (texto == null) {
			return "null";
		}
		StringBuilder sb = new StringBuilder("\"");
		for (char c : texto.toCharArray()) {
			switch (c) {
			case '"':
				sb.append("\\\"");
				break;
			case '\\':
				sb.append("\\\\");
				break;
			case '\n':
				sb.append("\\n");
				break;
			case '\r':
				break;
			case '<':
				sb.append("\\u003c");
				break;
			default:
				if (c < 0x20) {
					sb.append(' ');
				} else {
					sb.append(c);
				}
			}
		}
		return sb.append('"').toString();
	}

	protected static boolean esAjax(HttpServletRequest req) {
		return "fetch".equals(req.getHeader("X-Requested-With"));
	}

	// -------------------------------------------------------------- parametros

	protected String texto(HttpServletRequest req, String nombre) {
		return Validador.limpiar(req.getParameter(nombre));
	}

	protected int entero(HttpServletRequest req, String nombre, int porDefecto) {
		return Validador.entero(req.getParameter(nombre), porDefecto);
	}

	protected boolean marcado(HttpServletRequest req, String nombre) {
		String v = req.getParameter(nombre);
		return v != null && ("on".equals(v) || "1".equals(v) || "true".equals(v));
	}

	protected String accion(HttpServletRequest req) {
		return texto(req, "accion");
	}

	// ------------------------------------------------------------------ sesion

	protected Usuario usuarioActual(HttpServletRequest req) {
		return SesionProject.getUsuario(req);
	}

	protected void ok(HttpServletRequest req, String mensaje) {
		Flash.ok(req, mensaje);
	}

	protected void error(HttpServletRequest req, String mensaje) {
		Flash.error(req, mensaje);
	}

	@SuppressWarnings("unchecked")
	protected Map<String, String> config() {
		Object c = getServletContext().getAttribute(Constantes.CONTEXTO_CONFIG);
		return c == null ? java.util.Collections.emptyMap() : (Map<String, String>) c;
	}
}
