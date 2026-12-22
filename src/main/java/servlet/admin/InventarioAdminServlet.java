package servlet.admin;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import entidad.Inventario;
import util.NegocioException;
import util.Validador;
import util.enums.TipoMovimiento;

@WebServlet(name = "InventarioAdminServlet", urlPatterns = { "/admin/inventario" })
public class InventarioAdminServlet extends AdminServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		String accion = accion(req);
		if ("movimientos".equals(accion)) {
			int id = entero(req, "id", 0);
			req.setAttribute("item", id > 0 ? fabrica.getInventario().obtener(id) : null);
			req.setAttribute("movimientos", fabrica.getInventario().movimientos(id > 0 ? id : null, 200));
			vista(req, resp, "inventario-movimientos", "inventario", "Movimientos de inventario");
			return;
		}
		boolean bajo = "1".equals(req.getParameter("bajo"));
		String q = texto(req, "q");
		req.setAttribute("items", fabrica.getInventario().listar(bajo, q));
		req.setAttribute("bajo", bajo);
		req.setAttribute("q", q);
		req.setAttribute("tipos", TipoMovimiento.values());
		vista(req, resp, "inventario", "inventario", "Inventario");
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		int id = entero(req, "id", 0);
		Inventario item = id > 0 ? fabrica.getInventario().obtener(id) : null;
		if (item == null) {
			error(req, "No encontramos ese plato en el inventario");
			redirigir(req, resp, "/admin/inventario");
			return;
		}
		try {
			if ("movimiento".equals(accion(req))) {
				TipoMovimiento tipo = TipoMovimiento.desde(req.getParameter("tipo"));
				int cantidad = entero(req, "cantidad", -1);
				String motivo = texto(req, "motivo");
				if (tipo == null) {
					throw new NegocioException("Elige el tipo de movimiento");
				}
				if (cantidad < 0 || cantidad > 100000 || (cantidad == 0 && tipo != TipoMovimiento.AJUSTE)) {
					throw new NegocioException("La cantidad debe ser un número entero entre "
							+ (tipo == TipoMovimiento.AJUSTE ? "0" : "1") + " y 100,000");
				}
				if (motivo.length() > 150) {
					throw new NegocioException("El motivo no puede pasar de 150 caracteres");
				}
				fabrica.getInventario().registrarMovimiento(id, tipo.name(), cantidad,
						motivo.isEmpty() ? tipo.name().substring(0, 1) + tipo.name().substring(1).toLowerCase() + " manual" : motivo,
						usuarioActual(req).getId());
				ok(req, "Movimiento registrado para " + item.getNombre());
			} else if ("minimo".equals(accion(req))) {
				int minimo = entero(req, "stockMinimo", -1);
				String unidad = texto(req, "unidad");
				if (minimo < 0 || minimo > 100000) {
					throw new NegocioException("El stock mínimo debe estar entre 0 y 100,000");
				}
				if (!Validador.longitud(unidad, 1, 20)) {
					throw new NegocioException("La unidad debe tener entre 1 y 20 caracteres");
				}
				fabrica.getInventario().actualizarMinimo(id, minimo, unidad);
				ok(req, "Stock mínimo actualizado para " + item.getNombre());
			} else {
				throw new NegocioException("Acción no válida");
			}
		} catch (NegocioException e) {
			error(req, e.getMessage());
		}
		redirigir(req, resp, "/admin/inventario" + ("1".equals(req.getParameter("bajo")) ? "?bajo=1" : ""));
	}
}
