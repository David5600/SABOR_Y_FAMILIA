package filtro;

import java.io.IOException;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import util.Constantes;
import util.Seguridad;

/**
 * Proteccion CSRF: toda peticion que modifica datos (POST) debe traer el token de la sesion,
 * en el campo oculto _csrf, en la URL (?_csrf=...) o en la cabecera X-CSRF-Token.
 */
// Se registra en WEB-INF/web.xml (alli se fija el orden de ejecucion)
public class CsrfFiltro implements Filter {

	@Override
	public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
			throws IOException, ServletException {
		HttpServletRequest req = (HttpServletRequest) request;
		HttpServletResponse resp = (HttpServletResponse) response;

		if ("POST".equalsIgnoreCase(req.getMethod())) {
			HttpSession sesion = req.getSession(false);
			String esperado = sesion == null ? null : (String) sesion.getAttribute(Constantes.SESION_CSRF);
			String recibido = req.getHeader("X-CSRF-Token");
			if (recibido == null) {
				recibido = req.getParameter("_csrf");
			}
			if (!Seguridad.iguales(esperado, recibido)) {
				resp.sendError(HttpServletResponse.SC_FORBIDDEN,
						"Tu sesión expiró o el formulario no es válido. Vuelve a cargar la página e inténtalo otra vez.");
				return;
			}
		}
		chain.doFilter(request, response);
	}
}
