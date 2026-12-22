package servlet.admin;

import java.io.IOException;
import java.time.LocalDate;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import entidad.Pedido;
import util.NegocioException;
import util.Validador;
import util.enums.EstadoPedido;
import util.enums.Modalidad;

@WebServlet(name = "PedidoAdminServlet", urlPatterns = { "/admin/pedidos" })
public class PedidoAdminServlet extends AdminServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		int id = entero(req, "id", 0);
		if (id > 0) {
			Pedido p = fabrica.getPedido().obtener(id);
			if (p == null) {
				error(req, "No encontramos ese pedido");
				redirigir(req, resp, "/admin/pedidos");
				return;
			}
			req.setAttribute("pedido", p);
			req.setAttribute("panel", "admin");
			vista(req, resp, "pedido-detalle", "pedidos", "Pedido " + p.getCodigo());
			return;
		}
		EstadoPedido estado = EstadoPedido.desde(req.getParameter("estado"));
		Modalidad modalidad = Modalidad.desde(req.getParameter("modalidad"));
		LocalDate desde = Validador.fecha(req.getParameter("desde"));
		LocalDate hasta = Validador.fecha(req.getParameter("hasta"));
		String q = texto(req, "q");
		req.setAttribute("pedidos", fabrica.getPedido().listar(null, estado == null ? null : estado.name(),
				modalidad == null ? null : modalidad.name(), desde, hasta, q));
		req.setAttribute("estados", EstadoPedido.values());
		req.setAttribute("modalidades", Modalidad.values());
		req.setAttribute("festado", estado == null ? "" : estado.name());
		req.setAttribute("fmodalidad", modalidad == null ? "" : modalidad.name());
		req.setAttribute("fdesde", desde == null ? "" : desde.toString());
		req.setAttribute("fhasta", hasta == null ? "" : hasta.toString());
		req.setAttribute("q", q);
		vista(req, resp, "pedidos", "pedidos", "Pedidos");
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
			redirigir(req, resp, "/admin/pedidos");
			return;
		}
		try {
			fabrica.getPedido().cambiarEstado(id, nuevo, usuarioActual(req).getId(),
					comentario.isEmpty() ? "Actualizado por la administración" : comentario);
			ok(req, "El pedido pasó a \"" + nuevo.getEtiqueta() + "\"");
		} catch (NegocioException e) {
			error(req, e.getMessage());
		}
		redirigir(req, resp, "/admin/pedidos?id=" + id);
	}
}
