package servlet.admin;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import entidad.Mesa;
import util.NegocioException;
import util.enums.EstadoMesa;

@WebServlet(name = "MesaAdminServlet", urlPatterns = { "/admin/mesas" })
public class MesaAdminServlet extends AdminServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		String accion = accion(req);
		if ("nueva".equals(accion)) {
			Mesa m = new Mesa();
			m.setCapacidad(4);
			m.setEstado("DISPONIBLE");
			m.setNumero(fabrica.getMesa().listar(false).stream().mapToInt(Mesa::getNumero).max().orElse(0) + 1);
			req.setAttribute("m", m);
			req.setAttribute("modo", "nueva");
			formulario(req, resp, "Nueva mesa");
			return;
		}
		if ("editar".equals(accion)) {
			Mesa m = fabrica.getMesa().obtener(entero(req, "id", 0));
			if (m == null) {
				error(req, "No encontramos esa mesa");
				redirigir(req, resp, "/admin/mesas");
				return;
			}
			req.setAttribute("m", m);
			req.setAttribute("modo", "editar");
			formulario(req, resp, "Editar mesa");
			return;
		}
		req.setAttribute("mesas", fabrica.getMesa().listar(false));
		req.setAttribute("estados", EstadoMesa.values());
		vista(req, resp, "mesas", "mesas", "Mesas");
	}

	private void formulario(HttpServletRequest req, HttpServletResponse resp, String titulo)
			throws ServletException, IOException {
		req.setAttribute("estados", EstadoMesa.values());
		vista(req, resp, "mesa-form", "mesas", titulo);
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		switch (accion(req)) {
		case "guardar":
			guardar(req, resp);
			return;
		case "estado": {
			EstadoMesa e = EstadoMesa.desde(req.getParameter("estado"));
			if (e == null) {
				error(req, "Estado no válido");
			} else {
				fabrica.getMesa().cambiarEstado(entero(req, "id", 0), e.name());
				ok(req, "Mesa actualizada");
			}
			break;
		}
		case "eliminar": {
			int r = fabrica.getMesa().eliminar(entero(req, "id", 0));
			if (r == 1) {
				ok(req, "Mesa eliminada");
			} else if (r == -1) {
				error(req, "Esa mesa tiene pedidos en el historial; márcala como inactiva en lugar de borrarla.");
			} else {
				error(req, "No encontramos esa mesa");
			}
			break;
		}
		default:
			error(req, "Acción no válida");
		}
		redirigir(req, resp, "/admin/mesas");
	}

	private void guardar(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		int id = entero(req, "id", 0);
		boolean nueva = id == 0;
		Mesa m = new Mesa();
		m.setId(id);
		m.setNumero(entero(req, "numero", 0));
		m.setCapacidad(entero(req, "capacidad", 0));
		m.setUbicacion(texto(req, "ubicacion"));
		EstadoMesa estado = EstadoMesa.desde(req.getParameter("estado"));
		m.setEstado(estado == null ? "" : estado.name());

		String problema = null;
		if (m.getNumero() < 1 || m.getNumero() > 999) {
			problema = "El número de mesa debe estar entre 1 y 999";
		} else if (m.getCapacidad() < 1 || m.getCapacidad() > 30) {
			problema = "La capacidad debe estar entre 1 y 30 personas";
		} else if (m.getUbicacion().length() > 60) {
			problema = "La ubicación no puede pasar de 60 caracteres";
		} else if (estado == null) {
			problema = "Elige un estado";
		}
		if (problema == null) {
			try {
				if (nueva) {
					fabrica.getMesa().registrar(m);
					ok(req, "Mesa registrada");
				} else {
					fabrica.getMesa().actualizar(m);
					ok(req, "Mesa actualizada");
				}
				redirigir(req, resp, "/admin/mesas");
				return;
			} catch (NegocioException e) {
				problema = e.getMessage();
			}
		}
		req.setAttribute("error", problema);
		req.setAttribute("m", m);
		req.setAttribute("modo", nueva ? "nueva" : "editar");
		formulario(req, resp, nueva ? "Nueva mesa" : "Editar mesa");
	}
}
