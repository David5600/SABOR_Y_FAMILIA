package servlet.admin;

import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDate;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import entidad.Promocion;
import util.Archivos;
import util.NegocioException;
import util.Validador;
import util.enums.TipoPromocion;

@WebServlet(name = "PromocionAdminServlet", urlPatterns = { "/admin/promociones" })
@MultipartConfig(maxFileSize = 3 * 1024 * 1024, maxRequestSize = 4 * 1024 * 1024)
public class PromocionAdminServlet extends AdminServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		String accion = accion(req);
		if ("nueva".equals(accion)) {
			Promocion p = new Promocion();
			p.setTipo("PORCENTAJE");
			p.setActiva(true);
			p.setValor(BigDecimal.TEN);
			p.setMinimoCompra(BigDecimal.ZERO);
			p.setFechaInicio(LocalDate.now());
			p.setFechaFin(LocalDate.now().plusMonths(1));
			req.setAttribute("p", p);
			req.setAttribute("modo", "nueva");
			formulario(req, resp, "Nueva promoción");
			return;
		}
		if ("editar".equals(accion)) {
			Promocion p = fabrica.getPromocion().obtener(entero(req, "id", 0));
			if (p == null) {
				error(req, "No encontramos esa promoción");
				redirigir(req, resp, "/admin/promociones");
				return;
			}
			req.setAttribute("p", p);
			req.setAttribute("modo", "editar");
			formulario(req, resp, "Editar promoción");
			return;
		}
		req.setAttribute("promociones", fabrica.getPromocion().listar(false));
		vista(req, resp, "promociones", "promociones", "Promociones");
	}

	private void formulario(HttpServletRequest req, HttpServletResponse resp, String titulo)
			throws ServletException, IOException {
		req.setAttribute("tipos", TipoPromocion.values());
		vista(req, resp, "promocion-form", "promociones", titulo);
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		switch (accion(req)) {
		case "guardar":
			guardar(req, resp);
			return;
		case "estado": {
			Promocion p = fabrica.getPromocion().obtener(entero(req, "id", 0));
			if (p != null) {
				p.setActiva(!p.isActiva());
				p.setImagen(null); // null = conservar la imagen
				fabrica.getPromocion().actualizar(p);
				ok(req, "La promoción ahora está " + (p.isActiva() ? "activa" : "desactivada"));
			}
			break;
		}
		case "eliminar": {
			Promocion p = fabrica.getPromocion().obtener(entero(req, "id", 0));
			if (p != null) {
				fabrica.getPromocion().eliminar(p.getId());
				Archivos.eliminar(p.getImagen());
				ok(req, "Promoción eliminada");
			}
			break;
		}
		default:
			error(req, "Acción no válida");
		}
		redirigir(req, resp, "/admin/promociones");
	}

	private void guardar(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		int id = entero(req, "id", 0);
		boolean nueva = id == 0;
		Promocion p = new Promocion();
		p.setId(id);
		p.setTitulo(texto(req, "titulo"));
		p.setDescripcion(texto(req, "descripcion"));
		TipoPromocion tipo = TipoPromocion.desde(req.getParameter("tipo"));
		p.setTipo(tipo == null ? "" : tipo.name());
		p.setValor(Validador.decimal(req.getParameter("valor")));
		p.setCodigo(texto(req, "codigo").toUpperCase());
		p.setMinimoCompra(Validador.decimal(req.getParameter("minimoCompra")));
		p.setFechaInicio(Validador.fecha(req.getParameter("fechaInicio")));
		p.setFechaFin(Validador.fecha(req.getParameter("fechaFin")));
		p.setActiva(marcado(req, "activa"));

		String problema = null;
		if (!Validador.longitud(p.getTitulo(), 3, 100)) {
			problema = "El título debe tener entre 3 y 100 caracteres";
		} else if (p.getDescripcion().length() > 300) {
			problema = "La descripción no puede pasar de 300 caracteres";
		} else if (tipo == null) {
			problema = "Elige el tipo de descuento";
		} else if (p.getValor() == null || p.getValor().signum() <= 0) {
			problema = "El valor del descuento debe ser mayor que 0";
		} else if (tipo == TipoPromocion.PORCENTAJE && p.getValor().compareTo(new BigDecimal("90")) > 0) {
			problema = "El descuento porcentual no puede pasar de 90%";
		} else if (!Validador.esCodigoCupon(p.getCodigo())) {
			problema = "El código debe tener entre 3 y 30 caracteres (letras, números, guiones)";
		} else if (p.getMinimoCompra() == null || p.getMinimoCompra().signum() < 0) {
			problema = "La compra mínima debe ser 0 o más";
		} else if (p.getFechaInicio() == null || p.getFechaFin() == null) {
			problema = "Indica las fechas de inicio y fin";
		} else if (p.getFechaFin().isBefore(p.getFechaInicio())) {
			problema = "La fecha de fin no puede ser anterior a la de inicio";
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
			try {
				p.setImagen(subida);
				if (nueva) {
					fabrica.getPromocion().registrar(p);
					ok(req, "Promoción creada");
				} else {
					Promocion anterior = fabrica.getPromocion().obtener(id);
					fabrica.getPromocion().actualizar(p);
					if (subida != null && anterior != null) {
						Archivos.eliminar(anterior.getImagen());
					}
					ok(req, "Promoción actualizada");
				}
				redirigir(req, resp, "/admin/promociones");
				return;
			} catch (NegocioException e) {
				Archivos.eliminar(subida);
				problema = e.getMessage();
			}
		}
		if (!nueva) {
			Promocion actual = fabrica.getPromocion().obtener(id);
			p.setImagen(actual == null ? null : actual.getImagen());
		} else {
			p.setImagen(null);
		}
		if (p.getMinimoCompra() == null) {
			p.setMinimoCompra(BigDecimal.ZERO);
		}
		req.setAttribute("error", problema);
		req.setAttribute("p", p);
		req.setAttribute("modo", nueva ? "nueva" : "editar");
		formulario(req, resp, nueva ? "Nueva promoción" : "Editar promoción");
	}
}
