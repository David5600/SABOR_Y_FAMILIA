package servlet.admin;

import java.io.IOException;
import java.time.LocalDate;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import util.Validador;
import util.enums.EstadoPago;
import util.enums.MetodoPago;

@WebServlet(name = "PagoAdminServlet", urlPatterns = { "/admin/pagos" })
public class PagoAdminServlet extends AdminServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		MetodoPago metodo = MetodoPago.desde(req.getParameter("metodo"));
		EstadoPago estado = EstadoPago.desde(req.getParameter("estado"));
		LocalDate desde = Validador.fecha(req.getParameter("desde"));
		LocalDate hasta = Validador.fecha(req.getParameter("hasta"));
		req.setAttribute("pagos", fabrica.getPago().listar(metodo == null ? null : metodo.name(),
				estado == null ? null : estado.name(), desde, hasta));
		req.setAttribute("metodos", MetodoPago.values());
		req.setAttribute("estados", EstadoPago.values());
		req.setAttribute("fmetodo", metodo == null ? "" : metodo.name());
		req.setAttribute("festado", estado == null ? "" : estado.name());
		req.setAttribute("fdesde", desde == null ? "" : desde.toString());
		req.setAttribute("fhasta", hasta == null ? "" : hasta.toString());
		vista(req, resp, "pagos", "pagos", "Pagos");
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		EstadoPago nuevo = EstadoPago.desde(req.getParameter("estado"));
		int id = entero(req, "id", 0);
		if (id > 0 && nuevo != null && nuevo != EstadoPago.PENDIENTE) {
			fabrica.getPago().actualizarEstado(id, nuevo.name());
			ok(req, "El pago ahora figura como " + nuevo.getEtiqueta().toLowerCase());
		} else {
			error(req, "Solicitud no válida");
		}
		redirigir(req, resp, "/admin/pagos");
	}
}
