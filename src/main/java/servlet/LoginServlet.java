package servlet;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import entidad.Usuario;
import util.Constantes;
import util.LimiteIntentos;
import util.NegocioException;
import util.SesionProject;
import util.Validador;

@WebServlet(name = "LoginServlet", urlPatterns = { "/login" })
public class LoginServlet extends BaseServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		Usuario actual = usuarioActual(req);
		if (actual != null) {
			redirigir(req, resp, SesionProject.inicioSegunRol(actual));
			return;
		}
		if ("sesion".equals(req.getParameter("motivo"))) {
			req.setAttribute("aviso", "Inicia sesión para continuar.");
		}
		mostrar(req, resp, "publico/login");
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		String correo = texto(req, "correo").toLowerCase();
		String clave = req.getParameter("clave") == null ? "" : req.getParameter("clave");
		String huella = req.getRemoteAddr() + "|" + correo;

		if (LimiteIntentos.bloqueado(huella)) {
			req.setAttribute("error", "Demasiados intentos fallidos. Espera 10 minutos e inténtalo de nuevo.");
			mostrar(req, resp, "publico/login");
			return;
		}
		if (!Validador.esCorreo(correo) || clave.isEmpty() || clave.length() > 100) {
			LimiteIntentos.fallo(huella);
			req.setAttribute("error", "Correo o contraseña incorrectos");
			mostrar(req, resp, "publico/login");
			return;
		}

		Usuario usuario;
		try {
			usuario = fabrica.getUsuario().autenticar(correo, clave);
		} catch (NegocioException e) { // cuenta desactivada
			req.setAttribute("error", e.getMessage());
			mostrar(req, resp, "publico/login");
			return;
		}
		if (usuario == null) {
			LimiteIntentos.fallo(huella);
			req.setAttribute("error", "Correo o contraseña incorrectos");
			mostrar(req, resp, "publico/login");
			return;
		}

		LimiteIntentos.exito(huella);
		fabrica.getUsuario().registrarAcceso(usuario.getId());
		SesionProject.iniciar(req, usuario);

		String destino = null;
		HttpSession sesion = req.getSession(false);
		if (sesion != null) {
			destino = (String) sesion.getAttribute(Constantes.SESION_DESTINO);
			sesion.removeAttribute(Constantes.SESION_DESTINO);
		}
		redirigir(req, resp, destinoValido(usuario, destino) ? destino : SesionProject.inicioSegunRol(usuario));
	}

	/** Solo se vuelve a una ruta interna que ese tipo de cuenta si puede abrir (evita redirecciones abiertas). */
	static boolean destinoValido(Usuario u, String destino) {
		if (destino == null || !destino.startsWith("/") || destino.startsWith("//") || destino.contains("\\")
				|| destino.contains("://") || destino.contains("\n") || destino.contains("\r")) {
			return false;
		}
		if (destino.startsWith("/admin")) {
			return u.isAdministrador();
		}
		if (destino.startsWith("/trabajador")) {
			return u.isTrabajador();
		}
		if (destino.startsWith("/cliente")) {
			return u.isCliente();
		}
		return destino.startsWith("/cuenta");
	}
}
