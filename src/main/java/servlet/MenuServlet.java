package servlet;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import entidad.Producto;
import entidad.ProductoImagen;
import util.Validador;

/** Carta publica: buscador, filtros, orden y galeria de fotos de cada plato (JSON para el modal). */
@WebServlet(name = "MenuServlet", urlPatterns = { "/menu", "/menu/galeria" })
public class MenuServlet extends BaseServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		if ("/menu/galeria".equals(req.getServletPath())) {
			galeria(req, resp);
			return;
		}

		String q = texto(req, "q");
		if (q.length() > 100) {
			q = q.substring(0, 100);
		}
		int cat = entero(req, "cat", 0);
		BigDecimal min = Validador.decimal(req.getParameter("min"));
		BigDecimal max = Validador.decimal(req.getParameter("max"));
		if (min != null && max != null && min.compareTo(max) > 0) {
			BigDecimal tmp = min;
			min = max;
			max = tmp;
		}
		String orden = texto(req, "orden");
		if (!"PRECIO_ASC".equals(orden) && !"PRECIO_DESC".equals(orden)) {
			orden = "NOMBRE";
		}

		List<Producto> productos = fabrica.getProducto().buscar(q, cat > 0 ? cat : null, min, max, orden);

		// Sin orden por precio, la carta se muestra por secciones (una por categoria)
		boolean porPrecio = !"NOMBRE".equals(orden);
		Map<String, List<Producto>> grupos = new LinkedHashMap<>();
		if (!porPrecio) {
			for (Producto p : productos) {
				grupos.computeIfAbsent(p.getCategoria(), k -> new ArrayList<>()).add(p);
			}
		}

		req.setAttribute("productos", productos);
		req.setAttribute("grupos", grupos);
		req.setAttribute("porPrecio", porPrecio);
		req.setAttribute("categorias", fabrica.getCategoria().listar(true));
		req.setAttribute("fq", q);
		req.setAttribute("fcat", cat);
		req.setAttribute("fmin", min == null ? "" : min.toPlainString());
		req.setAttribute("fmax", max == null ? "" : max.toPlainString());
		req.setAttribute("forden", orden);
		req.setAttribute("hayFiltros", !q.isEmpty() || cat > 0 || min != null || max != null || porPrecio);
		mostrar(req, resp, "publico/menu");
	}

	/** Fotos del plato (la principal y las de galeria) para el carrusel del modal. */
	private void galeria(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		int id = entero(req, "id", 0);
		Producto p = id > 0 ? fabrica.getProducto().obtener(id) : null;
		if (p == null) {
			json(resp, 404, "{\"fotos\":[]}");
			return;
		}
		StringBuilder sb = new StringBuilder("{\"fotos\":[");
		boolean primero = true;
		if (p.getImagen() != null) {
			sb.append(jsonTexto(p.getImagen()));
			primero = false;
		}
		for (ProductoImagen i : fabrica.getProducto().galeria(id)) {
			if (!primero) {
				sb.append(',');
			}
			sb.append(jsonTexto(i.getRuta()));
			primero = false;
		}
		json(resp, 200, sb.append("]}").toString());
	}
}
