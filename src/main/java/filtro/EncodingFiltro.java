package filtro;

import java.io.IOException;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.http.HttpServletResponse;

/** Codificacion UTF-8 y cabeceras de seguridad para todas las respuestas. */
// Se registra en WEB-INF/web.xml (alli se fija el orden de ejecucion)
public class EncodingFiltro implements Filter {

	// Sin scripts ni manejadores de eventos en linea: todo el JavaScript va en archivos de /js
	private static final String CSP = "default-src 'self'; img-src 'self' data:; style-src 'self' 'unsafe-inline'; "
			+ "script-src 'self'; font-src 'self'; form-action 'self'; frame-ancestors 'self'; base-uri 'self'";

	@Override
	public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
			throws IOException, ServletException {
		request.setCharacterEncoding("UTF-8");
		response.setCharacterEncoding("UTF-8");
		if (response instanceof HttpServletResponse) {
			HttpServletResponse resp = (HttpServletResponse) response;
			resp.setHeader("X-Content-Type-Options", "nosniff");
			resp.setHeader("X-Frame-Options", "SAMEORIGIN");
			resp.setHeader("Referrer-Policy", "same-origin");
			resp.setHeader("Content-Security-Policy", CSP);
		}
		chain.doFilter(request, response);
	}
}
