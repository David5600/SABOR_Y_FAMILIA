package servlet.trabajador;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import entidad.Pedido;
import servlet.BaseServlet;
import util.NegocioException;
import util.enums.EstadoPedido;

/** Panel del trabajador: ve los pedidos, su detalle y hace avanzar el estado. */
@WebServlet(name = "TrabajadorPedidosServlet", urlPatterns = { "/trabajador/pedidos" })
public class TrabajadorPedidosServlet extends BaseServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		int id = entero(req, "id", 0);
		if (id > 0) {
			Pedido p = fabrica.getPedido().obtener(id);
			if (p == null) {
				error(req, "No encontramos ese pedido");
				redirigir(req, resp, "/trabajador/pedidos");
				return;
			}
			req.setAttribute("pedido", p);
			req.setAttribute("panel", "trabajador");
			mostrar(req, resp, "trabajador/pedido-detalle");
			return;
		}

		String grupo = texto(req, "grupo");
		if (!"EN_CURSO".equals(grupo) && !"FINALIZADOS".equals(grupo)) {
			grupo = "POR_ATENDER";
		}
		String modalidad = texto(req, "modalidad");
		String buscar = texto(req, "q");
		req.setAttribute("grupo", grupo);
		req.setAttribute("modalidad", modalidad);
		req.setAttribute("q", buscar);
		req.setAttribute("pedidos", fabrica.getPedido().listar(grupo, null, modalidad, null, null, buscar));
		req.setAttribute("nPorAtender", fabrica.getPedido().listar("POR_ATENDER", null, null, null, null, null).size());
		req.setAttribute("nEnCurso", fabrica.getPedido().listar("EN_CURSO", null, null, null, null, null).size());
		mostrar(req, resp, "trabajador/pedidos");
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		int id = entero(req, "id", 0);
		EstadoPedido nuevo = EstadoPedido.desde(req.getParameter("nuevo"));
		String comentario = texto(req, "comentario");
		if (comentario.length() > 200) {
			comentario = comentario.substring(0, 200);
		}
		if (id <= 0 || nuevo == null) {
			error(req, "Solicitud no válida");
			redirigir(req, resp, "/trabajador/pedidos");
			return;
		}
		try {
			fabrica.getPedido().cambiarEstado(id, nuevo, usuarioActual(req).getId(),
					comentario.isEmpty() ? "Actualizado por " + usuarioActual(req).getNombres() : comentario);
			ok(req, "El pedido pasó a \"" + nuevo.getEtiqueta() + "\"");
		} catch (NegocioException e) {
			error(req, e.getMessage());
		}
		redirigir(req, resp, "/trabajador/pedidos?id=" + id);
	}
}
