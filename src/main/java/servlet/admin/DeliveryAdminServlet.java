package servlet.admin;

import java.io.IOException;
import java.math.BigDecimal;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import entidad.ZonaDelivery;
import util.NegocioException;
import util.Validador;

/** Delivery: envios en curso o historicos y zonas de reparto con su tarifa. */
@WebServlet(name = "DeliveryAdminServlet", urlPatterns = { "/admin/delivery" })
public class DeliveryAdminServlet extends AdminServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		String accion = accion(req);
		if ("nueva".equals(accion)) {
			ZonaDelivery z = new ZonaDelivery();
			z.setActiva(true);
			z.setTiempoEstimadoMin(40);
			z.setCostoEnvio(BigDecimal.ZERO);
			req.setAttribute("z", z);
			req.setAttribute("modo", "nueva");
			vista(req, resp, "zona-form", "delivery", "Nueva zona de reparto");
			return;
		}
		if ("editar".equals(accion)) {
			ZonaDelivery z = fabrica.getZonaDelivery().obtener(entero(req, "id", 0));
			if (z == null) {
				error(req, "No encontramos esa zona");
				redirigir(req, resp, "/admin/delivery");
				return;
			}
			req.setAttribute("z", z);
			req.setAttribute("modo", "editar");
			vista(req, resp, "zona-form", "delivery", "Editar zona de reparto");
			return;
		}
		int zona = entero(req, "zona", 0);
		boolean todos = "todos".equals(req.getParameter("ver"));
		req.setAttribute("envios", fabrica.getDelivery().listar(zona > 0 ? zona : null, !todos));
		req.setAttribute("zonas", fabrica.getZonaDelivery().listar(false));
		req.setAttribute("fzona", zona);
		req.setAttribute("todos", todos);
		vista(req, resp, "delivery", "delivery", "Delivery");
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		switch (accion(req)) {
		case "guardar":
			guardar(req, resp);
			return;
		case "estado": {
			ZonaDelivery z = fabrica.getZonaDelivery().obtener(entero(req, "id", 0));
			if (z != null) {
				z.setActiva(!z.isActiva());
				fabrica.getZonaDelivery().actualizar(z);
				ok(req, "La zona " + z.getNombre() + " ahora está " + (z.isActiva() ? "activa" : "inactiva"));
			}
			break;
		}
		case "eliminar": {
			int r = fabrica.getZonaDelivery().eliminar(entero(req, "id", 0));
			if (r == 1) {
				ok(req, "Zona eliminada");
			} else if (r == -1) {
				error(req, "Esa zona ya tiene envíos registrados; desactívala en lugar de borrarla.");
			} else {
				error(req, "No encontramos esa zona");
			}
			break;
		}
		default:
			error(req, "Acción no válida");
		}
		redirigir(req, resp, "/admin/delivery");
	}

	private void guardar(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		int id = entero(req, "id", 0);
		boolean nueva = id == 0;
		ZonaDelivery z = new ZonaDelivery();
		z.setId(id);
		z.setNombre(texto(req, "nombre"));
		z.setCostoEnvio(Validador.decimal(req.getParameter("costoEnvio")));
		z.setTiempoEstimadoMin(entero(req, "tiempo", 0));
		z.setActiva(nueva || marcado(req, "activa"));

		String problema = null;
		if (!Validador.longitud(z.getNombre(), 2, 80)) {
			problema = "El nombre debe tener entre 2 y 80 caracteres";
		} else if (z.getCostoEnvio() == null || z.getCostoEnvio().signum() < 0
				|| z.getCostoEnvio().compareTo(new BigDecimal("500")) > 0) {
			problema = "El costo de envío debe estar entre S/ 0 y S/ 500 (máximo 2 decimales)";
		} else if (z.getTiempoEstimadoMin() < 5 || z.getTiempoEstimadoMin() > 240) {
			problema = "El tiempo estimado debe estar entre 5 y 240 minutos";
		}
		if (problema == null) {
			try {
				if (nueva) {
					fabrica.getZonaDelivery().registrar(z);
					ok(req, "Zona registrada");
				} else {
					fabrica.getZonaDelivery().actualizar(z);
					ok(req, "Zona actualizada");
				}
				redirigir(req, resp, "/admin/delivery");
				return;
			} catch (NegocioException e) {
				problema = e.getMessage();
			}
		}
		req.setAttribute("error", problema);
		req.setAttribute("z", z);
		req.setAttribute("modo", nueva ? "nueva" : "editar");
		vista(req, resp, "zona-form", "delivery", nueva ? "Nueva zona de reparto" : "Editar zona de reparto");
	}
}
