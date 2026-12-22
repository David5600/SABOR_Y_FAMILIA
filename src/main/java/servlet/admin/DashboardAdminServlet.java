package servlet.admin;

import java.io.IOException;
import java.time.LocalDate;
import java.util.List;
import java.util.concurrent.atomic.AtomicInteger;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import entidad.Pedido;
import util.Constantes;

@WebServlet(name = "DashboardAdminServlet", urlPatterns = { "/admin/dashboard", "/admin" })
public class DashboardAdminServlet extends AdminServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		if ("/admin".equals(req.getServletPath())) {
			redirigir(req, resp, "/admin/dashboard");
			return;
		}
		LocalDate hoy = LocalDate.now();
		List<Pedido> recientes = fabrica.getPedido().listar(null, null, null, null, null, null);
		req.setAttribute("resumen", fabrica.getReporte().dashboard());
		req.setAttribute("pocoStock", fabrica.getReporte().pocoStock(8));
		req.setAttribute("recientes", recientes.size() > 8 ? recientes.subList(0, 8) : recientes);
		req.setAttribute("ventas7", fabrica.getReporte().ventasDiarias(hoy.minusDays(6), hoy));
		req.setAttribute("porModalidad", fabrica.getReporte().porModalidad(hoy.minusDays(29), hoy));
		AtomicInteger conectados = (AtomicInteger) getServletContext().getAttribute(Constantes.CONTEXTO_CONECTADOS);
		req.setAttribute("conectados", conectados == null ? 0 : conectados.get());
		vista(req, resp, "dashboard", "dashboard", "Panel de control");
	}
}
