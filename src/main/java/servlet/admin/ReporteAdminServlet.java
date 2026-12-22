package servlet.admin;

import java.io.IOException;
import java.io.PrintWriter;
import java.time.LocalDate;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import entidad.FilaReporte;
import entidad.Pedido;
import util.Formatos;
import util.Validador;

/** Reportes de ventas por periodo, con exportacion a CSV (abre bien en Excel). */
@WebServlet(name = "ReporteAdminServlet", urlPatterns = { "/admin/reportes" })
public class ReporteAdminServlet extends AdminServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		LocalDate hoy = LocalDate.now();
		LocalDate desde = Validador.fecha(req.getParameter("desde"));
		LocalDate hasta = Validador.fecha(req.getParameter("hasta"));
		if (hasta == null) {
			hasta = hoy;
		}
		if (desde == null) {
			desde = hasta.minusDays(29);
		}
		if (desde.isAfter(hasta)) {
			LocalDate tmp = desde;
			desde = hasta;
			hasta = tmp;
		}
		if (desde.isBefore(hasta.minusYears(2))) {
			desde = hasta.minusYears(2);
		}

		String csv = req.getParameter("csv");
		if (csv != null) {
			exportar(req, resp, csv, desde, hasta);
			return;
		}

		req.setAttribute("desde", desde.toString());
		req.setAttribute("hasta", hasta.toString());
		req.setAttribute("resumen", fabrica.getReporte().resumen(desde, hasta));
		req.setAttribute("ventasDiarias", fabrica.getReporte().ventasDiarias(desde, hasta));
		req.setAttribute("topProductos", fabrica.getReporte().topProductos(desde, hasta, 10));
		req.setAttribute("porModalidad", fabrica.getReporte().porModalidad(desde, hasta));
		req.setAttribute("porMetodo", fabrica.getReporte().porMetodoPago(desde, hasta));
		req.setAttribute("porCategoria", fabrica.getReporte().porCategoria(desde, hasta));
		vista(req, resp, "reportes", "reportes", "Reportes");
	}

	private void exportar(HttpServletRequest req, HttpServletResponse resp, String cual, LocalDate desde, LocalDate hasta)
			throws IOException {
		resp.setContentType("text/csv;charset=UTF-8");
		String nombre;
		switch (cual) {
		case "productos":
			nombre = "productos-mas-vendidos";
			break;
		case "pedidos":
			nombre = "pedidos";
			break;
		default:
			cual = "ventas";
			nombre = "ventas-diarias";
		}
		resp.setHeader("Content-Disposition", "attachment; filename=\"" + nombre + "_" + desde + "_" + hasta + ".csv\"");
		PrintWriter out = resp.getWriter();
		out.write('\uFEFF'); // BOM para que Excel respete las tildes
		switch (cual) {
		case "productos":
			out.println("Producto;Unidades;Monto (S/)");
			for (FilaReporte f : fabrica.getReporte().topProductos(desde, hasta, 1000)) {
				out.println(celda(f.getEtiqueta()) + ";" + f.getCantidad() + ";" + f.getMonto());
			}
			break;
		case "pedidos":
			out.println("Codigo;Fecha;Cliente;Modalidad;Estado;Pago;Total (S/)");
			for (Pedido p : fabrica.getPedido().listar(null, null, null, desde, hasta, null)) {
				out.println(celda(p.getCodigo()) + ";" + Formatos.fechaHora(p.getFechaPedido()) + ";" + celda(p.getCliente())
						+ ";" + p.getModalidad() + ";" + p.getEstado() + ";" + celda(p.getMetodoPago()) + ";" + p.getTotal());
			}
			break;
		default:
			out.println("Fecha;Pedidos;Ventas (S/)");
			List<FilaReporte> filas = fabrica.getReporte().ventasDiarias(desde, hasta);
			for (FilaReporte f : filas) {
				out.println(celda(f.getEtiqueta()) + ";" + f.getCantidad() + ";" + f.getMonto());
			}
		}
	}

	/** Evita que un texto que empiece con = + - @ se ejecute como formula al abrir el CSV en Excel. */
	private static String celda(String texto) {
		if (texto == null) {
			return "";
		}
		String t = texto.replace("\"", "\"\"");
		if (!t.isEmpty() && "=+-@".indexOf(t.charAt(0)) >= 0) {
			t = "'" + t;
		}
		return "\"" + t + "\"";
	}
}
