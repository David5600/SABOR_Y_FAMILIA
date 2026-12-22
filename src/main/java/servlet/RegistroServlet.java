package servlet;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import entidad.Usuario;
import util.Constantes;
import util.NegocioException;
import util.SesionProject;
import util.Validador;

@WebServlet(name = "RegistroServlet", urlPatterns = { "/registro" })
public class RegistroServlet extends BaseServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		if (usuarioActual(req) != null) {
			redirigir(req, resp, SesionProject.inicioSegunRol(usuarioActual(req)));
			return;
		}
		mostrar(req, resp, "publico/registro");
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		Usuario u = new Usuario();
		u.setNombres(texto(req, "nombres"));
		u.setApellidos(texto(req, "apellidos"));
		u.setCorreo(texto(req, "correo").toLowerCase());
		u.setTelefono(texto(req, "telefono"));
		String clave = req.getParameter("clave") == null ? "" : req.getParameter("clave");
		String confirmar = req.getParameter("confirmar") == null ? "" : req.getParameter("confirmar");

		String problema = null;
		if (!Validador.longitud(u.getNombres(), 2, 80)) {
			problema = "Escribe tus nombres (entre 2 y 80 caracteres)";
		} else if (!Validador.longitud(u.getApellidos(), 2, 80)) {
			problema = "Escribe tus apellidos (entre 2 y 80 caracteres)";
		} else if (!Validador.esCorreo(u.getCorreo())) {
			problema = "Escribe un correo válido";
		} else if (!Validador.esCelular(u.getTelefono())) {
			problema = "El celular debe tener 9 dígitos y empezar con 9";
		} else if (!Validador.esClaveSegura(clave)) {
			problema = Validador.mensajeClave();
		} else if (!clave.equals(confirmar)) {
			problema = "Las contraseñas no coinciden";
		}

		if (problema == null) {
			try {
				int id = fabrica.getUsuario().registrar(u, clave, Constantes.ROL_USUARIO);
				Usuario creado = fabrica.getUsuario().obtener(id);
				SesionProject.iniciar(req, creado);
				ok(req, "¡Bienvenido a Sabor & Familia, " + creado.getNombres() + "! Tu cuenta está lista.");
				redirigir(req, resp, "/menu");
				return;
			} catch (NegocioException e) {
				problema = e.getMessage();
			}
		}
		req.setAttribute("error", problema);
		mostrar(req, resp, "publico/registro");
	}
}
