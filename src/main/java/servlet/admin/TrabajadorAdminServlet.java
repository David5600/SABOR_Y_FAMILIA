package servlet.admin;

import java.io.IOException;
import java.time.LocalDate;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import entidad.Trabajador;
import entidad.Usuario;
import util.NegocioException;
import util.Validador;
import util.enums.Turno;

@WebServlet(name = "TrabajadorAdminServlet", urlPatterns = { "/admin/trabajadores" })
public class TrabajadorAdminServlet extends AdminServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		String accion = accion(req);
		if ("nuevo".equals(accion)) {
			Trabajador t = new Trabajador();
			t.setUsuario(new Usuario());
			t.getUsuario().setEstado(true);
			t.setFechaIngreso(LocalDate.now());
			t.setTurno("COMPLETO");
			req.setAttribute("t", t);
			req.setAttribute("modo", "nuevo");
			formulario(req, resp, "Nuevo trabajador");
			return;
		}
		if ("editar".equals(accion)) {
			Trabajador t = fabrica.getTrabajador().obtener(entero(req, "id", 0));
			if (t == null) {
				error(req, "No encontramos a ese trabajador");
				redirigir(req, resp, "/admin/trabajadores");
				return;
			}
			req.setAttribute("t", t);
			req.setAttribute("modo", "editar");
			formulario(req, resp, "Editar trabajador");
			return;
		}
		String q = texto(req, "q");
		req.setAttribute("q", q);
		req.setAttribute("trabajadores", fabrica.getTrabajador().listar(q));
		vista(req, resp, "trabajadores", "trabajadores", "Trabajadores");
	}

	private void formulario(HttpServletRequest req, HttpServletResponse resp, String titulo)
			throws ServletException, IOException {
		req.setAttribute("turnos", Turno.values());
		vista(req, resp, "trabajador-form", "trabajadores", titulo);
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		switch (accion(req)) {
		case "guardar":
			guardar(req, resp);
			return;
		case "estado": {
			Trabajador t = fabrica.getTrabajador().obtener(entero(req, "id", 0));
			if (t != null) {
				fabrica.getUsuario().cambiarEstado(t.getUsuario().getId(), !t.getUsuario().isEstado());
				ok(req, "La cuenta de " + t.getUsuario().getNombreCompleto() + " ahora está "
						+ (t.getUsuario().isEstado() ? "desactivada" : "activa"));
			}
			break;
		}
		case "eliminar":
			fabrica.getTrabajador().eliminar(entero(req, "id", 0));
			ok(req, "Trabajador eliminado");
			break;
		default:
			error(req, "Acción no válida");
		}
		redirigir(req, resp, "/admin/trabajadores");
	}

	private void guardar(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		int id = entero(req, "id", 0);
		boolean nuevo = id == 0;
		Usuario u = new Usuario();
		u.setNombres(texto(req, "nombres"));
		u.setApellidos(texto(req, "apellidos"));
		u.setCorreo(texto(req, "correo").toLowerCase());
		u.setTelefono(texto(req, "telefono"));
		u.setEstado(nuevo || marcado(req, "activo"));
		Trabajador t = new Trabajador();
		t.setIdTrabajador(id);
		t.setUsuario(u);
		t.setDni(texto(req, "dni"));
		t.setTurno(texto(req, "turno"));
		t.setFechaIngreso(Validador.fecha(req.getParameter("fechaIngreso")));
		t.setObservaciones(texto(req, "observaciones"));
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
		} else if (!Validador.esDni(t.getDni())) {
			problema = "El DNI debe tener 8 dígitos";
		} else if (Turno.desde(t.getTurno()) == null) {
			problema = "Elige un turno";
		} else if (t.getFechaIngreso() == null || t.getFechaIngreso().isAfter(LocalDate.now())) {
			problema = "La fecha de ingreso no es válida";
		} else if (t.getObservaciones().length() > 255) {
			problema = "Las observaciones no pueden pasar de 255 caracteres";
		} else if ((nuevo || !clave.isEmpty()) && !Validador.esClaveSegura(clave)) {
			problema = Validador.mensajeClave();
		}
		if (problema == null) {
			try {
				if (nuevo) {
					fabrica.getTrabajador().registrar(t, clave);
					ok(req, "Trabajador registrado");
				} else {
					Trabajador actual = fabrica.getTrabajador().obtener(id);
					if (actual == null) {
						throw new NegocioException("No encontramos a ese trabajador");
					}
					fabrica.getTrabajador().actualizar(t);
					if (!clave.isEmpty()) {
						fabrica.getUsuario().cambiarClave(actual.getUsuario().getId(), clave);
					}
					ok(req, "Trabajador actualizado");
				}
				redirigir(req, resp, "/admin/trabajadores");
				return;
			} catch (NegocioException e) {
				problema = e.getMessage();
			}
		}
		req.setAttribute("error", problema);
		req.setAttribute("t", t);
		req.setAttribute("modo", nuevo ? "nuevo" : "editar");
		formulario(req, resp, nuevo ? "Nuevo trabajador" : "Editar trabajador");
	}
}
