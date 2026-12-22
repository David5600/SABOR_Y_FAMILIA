package servlet.cliente;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import entidad.Pedido;
import servlet.BaseServlet;
import util.enums.EstadoPedido;

/** Historial de pedidos del cliente, seguimiento del estado y comprobante de pago. */
@WebServlet(name = "PedidoClienteServlet", urlPatterns = { "/cliente/pedidos" })
public class PedidoClienteServlet extends BaseServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		int id = entero(req, "id", 0);
		if (id > 0) {
			Pedido pedido = propio(req, id);
			if (pedido == null) {
				error(req, "No encontramos ese pedido");
				redirigir(req, resp, "/cliente/pedidos");
				return;
			}
			req.setAttribute("pedido", pedido);
			req.setAttribute("nuevo", "1".equals(req.getParameter("nuevo")));
			mostrar(req, resp, "cliente/pedido-detalle");
			return;
		}
		req.setAttribute("pedidos", fabrica.getPedido().listarPorUsuario(usuarioActual(req).getId()));
		mostrar(req, resp, "cliente/pedidos");
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		int id = entero(req, "id", 0);
		Pedido pedido = id > 0 ? propio(req, id) : null;
		if (pedido == null) {
			error(req, "No encontramos ese pedido");
			redirigir(req, resp, "/cliente/pedidos");
			return;
		}
		if ("cancelar".equals(accion(req))) {
			if (!pedido.isCancelablePorCliente()) {
				error(req, "Este pedido ya fue confirmado y no se puede cancelar desde aquí. Llámanos al "
						+ config().getOrDefault("telefono", "restaurante") + ".");
			} else {
				fabrica.getPedido().cambiarEstado(id, EstadoPedido.CANCELADO, usuarioActual(req).getId(),
						"Cancelado por el cliente");
				ok(req, "Tu pedido " + pedido.getCodigo() + " fue cancelado.");
			}
		}
		redirigir(req, resp, "/cliente/pedidos?id=" + id);
	}

	/** Pedido solo si pertenece al cliente que esta conectado. */
	private Pedido propio(HttpServletRequest req, int id) {
		Pedido p = fabrica.getPedido().obtener(id);
		return (p != null && p.getIdUsuario() == usuarioActual(req).getId()) ? p : null;
	}
}
