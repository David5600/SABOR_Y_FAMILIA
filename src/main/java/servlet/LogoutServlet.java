package servlet;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import util.SesionProject;

/** Cerrar sesion es POST (con token CSRF) para que ningun enlace externo pueda sacar al usuario. */
@WebServlet(name = "LogoutServlet", urlPatterns = { "/logout" })
public class LogoutServlet extends BaseServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		redirigir(req, resp, "/inicio");
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		SesionProject.cerrar(req);
		ok(req, "Cerraste sesión correctamente. ¡Hasta pronto!");
		redirigir(req, resp, "/login");
	}
}
