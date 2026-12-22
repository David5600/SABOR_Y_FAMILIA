package servlet.admin;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;
import java.util.regex.Pattern;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import entidad.Producto;
import entidad.ProductoImagen;
import util.Archivos;
import util.NegocioException;
import util.Validador;

/** Gestion de platos: datos, precio, disponibilidad, fotografia principal y galeria. */
@WebServlet(name = "ProductoAdminServlet", urlPatterns = { "/admin/platos" })
@MultipartConfig(maxFileSize = 3 * 1024 * 1024, maxRequestSize = 5 * 1024 * 1024)
public class ProductoAdminServlet extends AdminServlet {
	private static final long serialVersionUID = 1L;

	private static final Pattern RUTA_PROYECTO = Pattern.compile("^(img|media)/[A-Za-z0-9_./-]{1,240}$");

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		String accion = accion(req);
		if ("nuevo".equals(accion)) {
			Producto p = new Producto();
			p.setDisponible(true);
			p.setPrecio(BigDecimal.ZERO);
			req.setAttribute("p", p);
			req.setAttribute("modo", "nuevo");
			formulario(req, resp, "Nuevo plato");
			return;
		}
		if ("editar".equals(accion)) {
			Producto p = fabrica.getProducto().obtener(entero(req, "id", 0));
			if (p == null) {
				error(req, "No encontramos ese plato");
				redirigir(req, resp, "/admin/platos");
				return;
			}
			p.setGaleria(fabrica.getProducto().galeria(p.getId()));
			req.setAttribute("p", p);
			req.setAttribute("modo", "editar");
			formulario(req, resp, "Editar plato");
			return;
		}
		int cat = entero(req, "cat", 0);
		String q = texto(req, "q");
		req.setAttribute("cat", cat);
		req.setAttribute("q", q);
		req.setAttribute("platos", fabrica.getProducto().listarAdmin(cat > 0 ? cat : null, q));
		req.setAttribute("categorias", fabrica.getCategoria().listar(false));
		vista(req, resp, "platos", "platos", "Platos");
	}

	private void formulario(HttpServletRequest req, HttpServletResponse resp, String titulo)
			throws ServletException, IOException {
		req.setAttribute("categorias", fabrica.getCategoria().listar(false));
		vista(req, resp, "plato-form", "platos", titulo);
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		switch (accion(req)) {
		case "guardar":
			guardar(req, resp);
			return;
		case "disponibilidad": {
			int id = entero(req, "id", 0);
			Producto p = fabrica.getProducto().obtener(id);
			if (p != null) {
				fabrica.getProducto().cambiarDisponibilidad(id, !p.isDisponible());
				ok(req, "\"" + p.getNombre() + "\" ahora está " + (p.isDisponible() ? "no disponible" : "disponible"));
			}
			redirigir(req, resp, "/admin/platos" + volver(req));
			return;
		}
		case "eliminar": {
			int id = entero(req, "id", 0);
			Producto p = fabrica.getProducto().obtener(id);
			List<ProductoImagen> fotos = p == null ? List.of() : fabrica.getProducto().galeria(id);
			int r = fabrica.getProducto().eliminar(id);
			if (r == 1) {
				Archivos.eliminar(p.getImagen());
				fotos.forEach(f -> Archivos.eliminar(f.getRuta()));
				ok(req, "Plato eliminado");
			} else if (r == 2) {
				ok(req, "El plato ya tenía ventas: se retiró de la carta pero se conserva en el historial de pedidos.");
			} else {
				error(req, "No encontramos ese plato");
			}
			redirigir(req, resp, "/admin/platos" + volver(req));
			return;
		}
		case "galeria-agregar":
			galeriaAgregar(req, resp);
			return;
		case "galeria-eliminar": {
			int idProducto = entero(req, "id", 0);
			ProductoImagen img = fabrica.getProducto().obtenerImagen(entero(req, "idImagen", 0));
			if (img != null && img.getIdProducto() == idProducto) {
				fabrica.getProducto().eliminarImagen(img.getId());
				Archivos.eliminar(img.getRuta());
				ok(req, "Foto eliminada de la galería");
			}
			redirigir(req, resp, "/admin/platos?accion=editar&id=" + idProducto);
			return;
		}
		default:
			error(req, "Acción no válida");
			redirigir(req, resp, "/admin/platos");
		}
	}

	/** Conserva el filtro de categoria al volver a la lista. */
	private String volver(HttpServletRequest req) {
		int cat = entero(req, "cat", 0);
		return cat > 0 ? "?cat=" + cat : "";
	}

	private void galeriaAgregar(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		int id = entero(req, "id", 0);
		Producto p = fabrica.getProducto().obtener(id);
		if (p == null) {
			error(req, "No encontramos ese plato");
			redirigir(req, resp, "/admin/platos");
			return;
		}
		try {
			String ruta = Archivos.guardarImagen(req.getPart("foto"));
			if (ruta == null) {
				error(req, "Elige una imagen para agregar");
			} else {
				try {
					fabrica.getProducto().agregarImagen(id, ruta);
				} catch (RuntimeException e) {
					Archivos.eliminar(ruta);
					throw e;
				}
				ok(req, "Foto agregada a la galería");
			}
		} catch (NegocioException e) {
			error(req, e.getMessage());
		}
		redirigir(req, resp, "/admin/platos?accion=editar&id=" + id);
	}

	private void guardar(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		int id = entero(req, "id", 0);
		boolean nuevo = id == 0;
		Producto p = new Producto();
		p.setId(id);
		p.setIdCategoria(entero(req, "idCategoria", 0));
		p.setNombre(texto(req, "nombre"));
		p.setDescripcion(texto(req, "descripcion"));
		p.setPrecio(Validador.decimal(req.getParameter("precio")));
		p.setDisponible(marcado(req, "disponible"));
		p.setDestacado(marcado(req, "destacado"));
		int stockInicial = entero(req, "stockInicial", 0);
		int stockMinimo = entero(req, "stockMinimo", 5);
		String rutaTexto = texto(req, "imagenRuta");

		String problema = null;
		if (p.getIdCategoria() <= 0 || fabrica.getCategoria().obtener(p.getIdCategoria()) == null) {
			problema = "Elige una categoría";
		} else if (!Validador.longitud(p.getNombre(), 2, 100)) {
			problema = "El nombre debe tener entre 2 y 100 caracteres";
		} else if (p.getDescripcion().length() > 500) {
			problema = "La descripción no puede pasar de 500 caracteres";
		} else if (p.getPrecio() == null || p.getPrecio().signum() <= 0 || p.getPrecio().compareTo(new BigDecimal("9999.99")) > 0) {
			problema = "El precio debe ser mayor que 0 y no pasar de S/ 9,999.99 (máximo 2 decimales)";
		} else if (nuevo && (stockInicial < 0 || stockInicial > 100000 || stockMinimo < 0 || stockMinimo > 100000)) {
			problema = "El stock debe ser un número entre 0 y 100,000";
		} else if (!rutaTexto.isEmpty() && (!RUTA_PROYECTO.matcher(rutaTexto).matches() || rutaTexto.contains(".."))) {
			problema = "La ruta de imagen debe empezar con img/ o media/ y no puede llevar caracteres especiales";
		}

		String subida = null;
		if (problema == null) {
			try {
				subida = Archivos.guardarImagen(req.getPart("imagen"));
			} catch (NegocioException e) {
				problema = e.getMessage();
			}
		}
		if (problema == null) {
			String anterior = null;
			try {
				p.setImagen(subida != null ? subida : (rutaTexto.isEmpty() ? null : rutaTexto));
				if (nuevo) {
					fabrica.getProducto().registrar(p, stockInicial, stockMinimo);
					ok(req, "Plato registrado");
				} else {
					Producto actual = fabrica.getProducto().obtener(id);
					anterior = actual == null ? null : actual.getImagen();
					fabrica.getProducto().actualizar(p);
					if (subida != null) {
						Archivos.eliminar(anterior);
					}
					ok(req, "Plato actualizado");
				}
				redirigir(req, resp, "/admin/platos");
				return;
			} catch (NegocioException e) {
				Archivos.eliminar(subida);
				problema = e.getMessage();
			}
		}
		if (!nuevo) {
			Producto actual = fabrica.getProducto().obtener(id);
			if (actual != null) {
				p.setImagen(actual.getImagen());
				p.setGaleria(fabrica.getProducto().galeria(id));
			}
		}
		req.setAttribute("error", problema);
		req.setAttribute("p", p);
		req.setAttribute("modo", nuevo ? "nuevo" : "editar");
		formulario(req, resp, nuevo ? "Nuevo plato" : "Editar plato");
	}
}
