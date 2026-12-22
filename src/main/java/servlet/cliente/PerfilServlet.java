package servlet.cliente;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import entidad.Usuario;
import servlet.BaseServlet;
import util.NegocioException;
import util.SesionProject;
import util.Validador;

/** Datos personales y cambio de contrasena. Lo usan las tres clases de cuenta. */
@WebServlet(name = "PerfilServlet", urlPatterns = { "/cuenta/perfil" })
public class PerfilServlet extends BaseServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		req.setAttribute("perfil", fabrica.getUsuario().obtener(usuarioActual(req).getId()));
		mostrar(req, resp, "cuenta/perfil");
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		Usuario sesion = usuarioActual(req);
		String problema = null;
		String seccion = "clave".equals(accion(req)) ? "clave" : "datos";

		if ("clave".equals(seccion)) {
			String actual = req.getParameter("claveActual") == null ? "" : req.getParameter("claveActual");
			String nueva = req.getParameter("claveNueva") == null ? "" : req.getParameter("claveNueva");
			String confirmar = req.getParameter("confirmar") == null ? "" : req.getParameter("confirmar");
			if (!fabrica.getUsuario().claveActualCorrecta(sesion.getId(), actual)) {
				problema = "La contraseña actual no es correcta";
			} else if (!Validador.esClaveSegura(nueva)) {
				problema = Validador.mensajeClave();
			} else if (!nueva.equals(confirmar)) {
				problema = "Las contraseñas nuevas no coinciden";
			} else {
				fabrica.getUsuario().cambiarClave(sesion.getId(), nueva);
				ok(req, "Tu contraseña se actualizó correctamente");
				redirigir(req, resp, "/cuenta/perfil");
				return;
			}
		} else {
			Usuario u = new Usuario();
			u.setId(sesion.getId());
			u.setNombres(texto(req, "nombres"));
			u.setApellidos(texto(req, "apellidos"));
			u.setCorreo(texto(req, "correo").toLowerCase());
			u.setTelefono(texto(req, "telefono"));
			if (!Validador.longitud(u.getNombres(), 2, 80)) {
				problema = "Escribe tus nombres (entre 2 y 80 caracteres)";
			} else if (!Validador.longitud(u.getApellidos(), 2, 80)) {
				problema = "Escribe tus apellidos (entre 2 y 80 caracteres)";
			} else if (!Validador.esCorreo(u.getCorreo())) {
				problema = "Escribe un correo válido";
			} else if (!Validador.esTelefono(u.getTelefono())) {
				problema = "El teléfono debe tener entre 7 y 9 dígitos, sin espacios";
			} else {
				try {
					fabrica.getUsuario().actualizarDatos(u);
					SesionProject.actualizarUsuario(req, fabrica.getUsuario().obtener(sesion.getId()));
					ok(req, "Tus datos se guardaron correctamente");
					redirigir(req, resp, "/cuenta/perfil");
					return;
				} catch (NegocioException e) {
					problema = e.getMessage();
				}
			}
		}
		req.setAttribute("error", problema);
		req.setAttribute("seccionConError", seccion);
		req.setAttribute("perfil", fabrica.getUsuario().obtener(sesion.getId()));
		mostrar(req, resp, "cuenta/perfil");
	}
}
