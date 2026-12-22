package servlet.admin;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import entidad.Categoria;
import util.Archivos;
import util.NegocioException;
import util.Validador;

@WebServlet(name = "CategoriaAdminServlet", urlPatterns = { "/admin/categorias" })
@MultipartConfig(maxFileSize = 3 * 1024 * 1024, maxRequestSize = 4 * 1024 * 1024)
public class CategoriaAdminServlet extends AdminServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		String accion = accion(req);
		if ("nueva".equals(accion)) {
			Categoria c = new Categoria();
			c.setEstado(true);
			c.setOrden(fabrica.getCategoria().listar(false).size() + 1);
			req.setAttribute("c", c);
			req.setAttribute("modo", "nueva");
			vista(req, resp, "categoria-form", "categorias", "Nueva categoría");
			return;
		}
		if ("editar".equals(accion)) {
			Categoria c = fabrica.getCategoria().obtener(entero(req, "id", 0));
			if (c == null) {
				error(req, "No encontramos esa categoría");
				redirigir(req, resp, "/admin/categorias");
				return;
			}
			req.setAttribute("c", c);
			req.setAttribute("modo", "editar");
			vista(req, resp, "categoria-form", "categorias", "Editar categoría");
			return;
		}
		req.setAttribute("categorias", fabrica.getCategoria().listar(false));
		vista(req, resp, "categorias", "categorias", "Categorías");
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		switch (accion(req)) {
		case "guardar":
			guardar(req, resp);
			return;
		case "eliminar": {
			Categoria c = fabrica.getCategoria().obtener(entero(req, "id", 0));
			int r = fabrica.getCategoria().eliminar(entero(req, "id", 0));
			if (r == 1) {
				if (c != null) {
					Archivos.eliminar(c.getImagen());
				}
				ok(req, "Categoría eliminada");
			} else if (r == -1) {
				error(req, "La categoría todavía tiene platos. Mueve o elimina los platos primero, o desactívala.");
			} else {
				error(req, "No encontramos esa categoría");
			}
			break;
		}
		default:
			error(req, "Acción no válida");
		}
		redirigir(req, resp, "/admin/categorias");
	}

	private void guardar(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		int id = entero(req, "id", 0);
		boolean nueva = id == 0;
		Categoria c = new Categoria();
		c.setId(id);
		c.setNombre(texto(req, "nombre"));
		c.setDescripcion(texto(req, "descripcion"));
		c.setOrden(entero(req, "orden", 0));
		c.setEstado(nueva || marcado(req, "activa"));

		String problema = null;
		if (!Validador.longitud(c.getNombre(), 2, 60)) {
			problema = "El nombre debe tener entre 2 y 60 caracteres";
		} else if (c.getDescripcion().length() > 255) {
			problema = "La descripción no puede pasar de 255 caracteres";
		} else if (c.getOrden() < 0 || c.getOrden() > 999) {
			problema = "El orden debe estar entre 0 y 999";
		}

		String nuevaImagen = null;
		if (problema == null) {
			try {
				nuevaImagen = Archivos.guardarImagen(req.getPart("imagen"));
			} catch (NegocioException e) {
				problema = e.getMessage();
			}
		}
		if (problema == null) {
			try {
				c.setImagen(nuevaImagen);
				String anterior = nueva ? null : fabrica.getCategoria().obtener(id).getImagen();
				if (nueva) {
					fabrica.getCategoria().registrar(c);
					ok(req, "Categoría creada");
				} else {
					fabrica.getCategoria().actualizar(c);
					if (nuevaImagen != null) {
						Archivos.eliminar(anterior);
					}
					ok(req, "Categoría actualizada");
				}
				redirigir(req, resp, "/admin/categorias");
				return;
			} catch (NegocioException e) {
				Archivos.eliminar(nuevaImagen); // no dejar la foto huerfana
				problema = e.getMessage();
			}
		}
		if (!nueva) {
			Categoria actual = fabrica.getCategoria().obtener(id);
			c.setImagen(actual == null ? null : actual.getImagen());
		} else {
			c.setImagen(null);
		}
		req.setAttribute("error", problema);
		req.setAttribute("c", c);
		req.setAttribute("modo", nueva ? "nueva" : "editar");
		vista(req, resp, "categoria-form", "categorias", nueva ? "Nueva categoría" : "Editar categoría");
	}
}
