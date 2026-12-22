package servlet;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import entidad.Carrito;
import entidad.CarritoItem;
import entidad.Producto;
import util.Constantes;
import util.SesionProject;

/** Carrito de compras (vive en la sesion; los precios se revisan contra la base cada vez que se muestra). */
@WebServlet(name = "CarritoServlet", urlPatterns = { "/carrito" })
public class CarritoServlet extends BaseServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		Carrito carrito = SesionProject.getCarrito(req);
		List<String> avisos = sincronizar(carrito);
		if (!avisos.isEmpty()) {
			req.setAttribute("avisos", avisos);
		}
		mostrar(req, resp, "publico/carrito");
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		Carrito carrito = SesionProject.getCarrito(req);
		String accion = accion(req);
		int id = entero(req, "id", 0);
		int cantidad = entero(req, "cantidad", 1);
		String mensaje = null;
		boolean exito = true;

		switch (accion) {
		case "agregar": {
			Producto p = id > 0 ? fabrica.getProducto().obtener(id) : null;
			if (p == null || !p.isPedible()) {
				exito = false;
				mensaje = "Ese plato no está disponible por ahora";
			} else if (cantidad < 1 || cantidad > Constantes.MAX_CANTIDAD_POR_PLATO) {
				exito = false;
				mensaje = "Elige entre 1 y " + Constantes.MAX_CANTIDAD_POR_PLATO + " unidades";
			} else {
				carrito.agregar(p, cantidad);
				ajustarAlStock(carrito, p);
				mensaje = p.getNombre() + " se agregó al carrito";
			}
			break;
		}
		case "actualizar": {
			Producto p = id > 0 ? fabrica.getProducto().obtener(id) : null;
			carrito.actualizar(id, cantidad);
			if (p != null) {
				ajustarAlStock(carrito, p);
			}
			mensaje = "Carrito actualizado";
			break;
		}
		case "eliminar":
			carrito.eliminar(id);
			mensaje = "Plato quitado del carrito";
			break;
		case "vaciar":
			carrito.vaciar();
			mensaje = "Carrito vacío";
			break;
		default:
			exito = false;
			mensaje = "Acción no válida";
		}

		if (esAjax(req)) {
			json(resp, exito ? 200 : 400, "{\"ok\":" + exito + ",\"mensaje\":" + jsonTexto(mensaje)
					+ ",\"cantidad\":" + carrito.getCantidadTotal() + "}");
			return;
		}
		if (exito) {
			ok(req, mensaje);
		} else {
			error(req, mensaje);
		}
		redirigir(req, resp, "menu".equals(req.getParameter("volver")) ? "/menu" : "/carrito");
	}

	/** Actualiza precios, quita platos que ya no se pueden pedir y respeta el stock. */
	private List<String> sincronizar(Carrito carrito) {
		List<String> avisos = new ArrayList<>();
		for (CarritoItem item : carrito.getItems()) {
			Producto p = fabrica.getProducto().obtener(item.getIdProducto());
			if (p == null || !p.isPedible()) {
				carrito.eliminar(item.getIdProducto());
				avisos.add("\"" + item.getNombre() + "\" ya no está disponible y se quitó de tu carrito.");
				continue;
			}
			if (p.getPrecio().compareTo(item.getPrecio()) != 0) {
				avisos.add("El precio de \"" + p.getNombre() + "\" cambió; ya está actualizado.");
				item.setPrecio(p.getPrecio());
			}
			int antes = item.getCantidad();
			ajustarAlStock(carrito, p);
			if (carrito.getItems().stream().filter(i -> i.getIdProducto() == p.getId()).findFirst().get()
					.getCantidad() < antes) {
				avisos.add("Solo quedan " + p.getStockActual() + " unidades de \"" + p.getNombre() + "\".");
			}
		}
		return avisos;
	}

	private void ajustarAlStock(Carrito carrito, Producto p) {
		if (p.getStockActual() == null) {
			return;
		}
		for (CarritoItem item : carrito.getItems()) {
			if (item.getIdProducto() == p.getId() && item.getCantidad() > p.getStockActual()) {
				carrito.actualizar(p.getId(), p.getStockActual());
			}
		}
	}
}
