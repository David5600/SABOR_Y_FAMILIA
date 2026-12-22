package servlet.admin;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import servlet.BaseServlet;

/** Base de los servlets del panel de administracion: solo agrega el titulo y la seccion del menu lateral. */
public abstract class AdminServlet extends BaseServlet {
	private static final long serialVersionUID = 1L;

	protected void vista(HttpServletRequest req, HttpServletResponse resp, String vista, String seccion, String titulo)
			throws ServletException, IOException {
		req.setAttribute("seccion", seccion);
		req.setAttribute("tituloPagina", titulo);
		mostrar(req, resp, "admin/" + vista);
	}
}
