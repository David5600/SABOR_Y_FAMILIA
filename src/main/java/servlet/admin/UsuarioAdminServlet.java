package servlet.admin;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import entidad.Usuario;
import util.Constantes;
import util.NegocioException;
import util.Validador;

/** Gestion de clientes (cuentas con rol USUARIO). */
@WebServlet(name = "UsuarioAdminServlet", urlPatterns = { "/admin/usuarios" })
public class UsuarioAdminServlet extends AdminServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		String accion = accion(req);
		if ("nuevo".equals(accion)) {
			req.setAttribute("modo", "nuevo");
			vista(req, resp, "usuario-form", "usuarios", "Nuevo cliente");
			return;
		}
		if ("editar".equals(accion)) {
			Usuario u = fabrica.getUsuario().obtener(entero(req, "id", 0));
			if (u == null || !u.isCliente()) {
				error(req, "No encontramos ese cliente");
				redirigir(req, resp, "/admin/usuarios");
				return;
			}
			req.setAttribute("u", u);
			req.setAttribute("modo", "editar");
			vista(req, resp, "usuario-form", "usuarios", "Editar cliente");
			return;
		}
		String q = texto(req, "q");
		req.setAttribute("q", q);
		req.setAttribute("usuarios", fabrica.getUsuario().listar(q));
		vista(req, resp, "usuarios", "usuarios", "Clientes");
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		switch (accion(req)) {
		case "guardar":
			guardar(req, resp);
			return;
		case "estado": {
			int id = entero(req, "id", 0);
			Usuario u = fabrica.getUsuario().obtener(id);
			if (u != null && u.isCliente()) {
				fabrica.getUsuario().cambiarEstado(id, !u.isEstado());
				ok(req, "La cuenta de " + u.getNombreCompleto() + " ahora está " + (u.isEstado() ? "desactivada" : "activa"));
			}
			break;
		}
		case "eliminar": {
			int r = fabrica.getUsuario().eliminar(entero(req, "id", 0));
			if (r == 1) {
				ok(req, "Cliente eliminado");
			} else if (r == -1) {
				error(req, "Ese cliente tiene pedidos registrados; no se puede borrar. Desactiva su cuenta en su lugar.");
			} else {
				error(req, "No encontramos ese cliente");
			}
			break;
		}
		default:
			error(req, "Acción no válida");
		}
		redirigir(req, resp, "/admin/usuarios");
	}

	private void guardar(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		int id = entero(req, "id", 0);
		boolean nuevo = id == 0;
		Usuario u = new Usuario();
		u.setId(id);
		u.setNombres(texto(req, "nombres"));
		u.setApellidos(texto(req, "apellidos"));
		u.setCorreo(texto(req, "correo").toLowerCase());
		u.setTelefono(texto(req, "telefono"));
		String clave = req.getParameter("clave") == null ? "" : req.getParameter("clave");

		String problema = null;
		if (!Validador.longitud(u.getNombres(), 2, 80)) {
			problema = "Los nombres deben tener entre 2 y 80 caracteres";
		} else if (!Validador.longitud(u.getApellidos(), 2, 80)) {
			problema = "Los apellidos deben tener entre 2 y 80 caracteres";
		} else if (!Validador.esCorreo(u.getCorreo())) {
			problema = "Escribe un correo válido";
		} else if (!Validador.esTelefono(u.getTelefono())) {
			problema = "El teléfono debe tener entre 7 y 9 dígitos, sin espacios";
		} else if ((nuevo || !clave.isEmpty()) && !Validador.esClaveSegura(clave)) {
			problema = Validador.mensajeClave();
		}
		if (problema == null) {
			try {
				if (nuevo) {
					fabrica.getUsuario().registrar(u, clave, Constantes.ROL_USUARIO);
					ok(req, "Cliente registrado");
				} else {
					Usuario existente = fabrica.getUsuario().obtener(id);
					if (existente == null || !existente.isCliente()) {
						throw new NegocioException("No encontramos ese cliente");
					}
					fabrica.getUsuario().actualizarDatos(u);
					if (!clave.isEmpty()) {
						fabrica.getUsuario().cambiarClave(id, clave);
					}
					ok(req, "Cliente actualizado");
				}
				redirigir(req, resp, "/admin/usuarios");
				return;
			} catch (NegocioException e) {
				problema = e.getMessage();
			}
		}
		req.setAttribute("error", problema);
		req.setAttribute("u", u);
		req.setAttribute("modo", nuevo ? "nuevo" : "editar");
		vista(req, resp, "usuario-form", "usuarios", nuevo ? "Nuevo cliente" : "Editar cliente");
	}
}
