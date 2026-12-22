package servlet;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import util.Validador;

/**
 * Recuperacion de contrasena en dos pasos: 1) se pide el correo y se genera un enlace de un solo uso
 * (30 minutos); 2) con el enlace se elige la nueva contrasena.
 * Como el proyecto no envia correos, el enlace se muestra en pantalla (modo demostracion). En un
 * sistema real ese enlace se enviaria por correo y la pantalla diria siempre lo mismo.
 */
@WebServlet(name = "RecuperarServlet", urlPatterns = { "/recuperar" })
public class RecuperarServlet extends BaseServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		String token = texto(req, "token");
		if (!token.isEmpty()) {
			if (fabrica.getUsuario().validarToken(token) == null) {
				req.setAttribute("error", "El enlace ya no es válido (venció o ya se usó). Pide uno nuevo.");
				mostrar(req, resp, "publico/recuperar");
				return;
			}
			req.setAttribute("token", token);
			mostrar(req, resp, "publico/restablecer");
			return;
		}
		mostrar(req, resp, "publico/recuperar");
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		if ("restablecer".equals(accion(req))) {
			restablecer(req, resp);
			return;
		}
		String correo = texto(req, "correo").toLowerCase();
		if (!Validador.esCorreo(correo)) {
			req.setAttribute("error", "Escribe un correo válido");
			mostrar(req, resp, "publico/recuperar");
			return;
		}
		String token = fabrica.getUsuario().crearTokenRecuperacion(correo);
		req.setAttribute("solicitado", true);
		if (token != null) {
			req.setAttribute("enlaceDemo",
					req.getContextPath() + "/recuperar?token=" + token);
		}
		mostrar(req, resp, "publico/recuperar");
	}

	private void restablecer(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		String token = texto(req, "token");
		String clave = req.getParameter("clave") == null ? "" : req.getParameter("clave");
		String confirmar = req.getParameter("confirmar") == null ? "" : req.getParameter("confirmar");
		Integer idUsuario = fabrica.getUsuario().validarToken(token);
		if (idUsuario == null) {
			error(req, "El enlace ya no es válido. Pide uno nuevo.");
			redirigir(req, resp, "/recuperar");
			return;
		}
		String problema = null;
		if (!Validador.esClaveSegura(clave)) {
			problema = Validador.mensajeClave();
		} else if (!clave.equals(confirmar)) {
			problema = "Las contraseñas no coinciden";
		}
		if (problema != null) {
			req.setAttribute("error", problema);
			req.setAttribute("token", token);
			mostrar(req, resp, "publico/restablecer");
			return;
		}
		fabrica.getUsuario().cambiarClave(idUsuario, clave);
		ok(req, "Contraseña actualizada. Ya puedes iniciar sesión.");
		redirigir(req, resp, "/login");
	}
}
