package servlet;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import entidad.MensajeContacto;
import util.Validador;

/** Paginas informativas: Nosotros, Promociones y Contacto (con su formulario). */
@WebServlet(name = "PaginaServlet", urlPatterns = { "/nosotros", "/promociones", "/contacto" })
public class PaginaServlet extends BaseServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		switch (req.getServletPath()) {
		case "/promociones":
			req.setAttribute("promociones", fabrica.getPromocion().listar(true));
			mostrar(req, resp, "publico/promociones");
			break;
		case "/contacto":
			mostrar(req, resp, "publico/contacto");
			break;
		default:
			req.setAttribute("categorias", fabrica.getCategoria().listar(true));
			mostrar(req, resp, "publico/nosotros");
		}
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		if (!"/contacto".equals(req.getServletPath())) {
			resp.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
			return;
		}
		MensajeContacto m = new MensajeContacto();
		m.setNombre(texto(req, "nombre"));
		m.setCorreo(texto(req, "correo").toLowerCase());
		m.setTelefono(texto(req, "telefono"));
		m.setAsunto(texto(req, "asunto"));
		m.setMensaje(texto(req, "mensaje"));

		String problema = null;
		if (!Validador.longitud(m.getNombre(), 2, 100)) {
			problema = "Escribe tu nombre (entre 2 y 100 caracteres)";
		} else if (!Validador.esCorreo(m.getCorreo())) {
			problema = "Escribe un correo válido";
		} else if (!m.getTelefono().isEmpty() && !Validador.esTelefono(m.getTelefono())) {
			problema = "El teléfono debe tener entre 7 y 9 dígitos, sin espacios";
		} else if (!Validador.longitud(m.getAsunto(), 3, 120)) {
			problema = "Escribe el asunto (entre 3 y 120 caracteres)";
		} else if (!Validador.longitud(m.getMensaje(), 10, 1000)) {
			problema = "El mensaje debe tener entre 10 y 1000 caracteres";
		}
		if (problema != null) {
			req.setAttribute("error", problema);
			mostrar(req, resp, "publico/contacto");
			return;
		}
		fabrica.getContacto().registrar(m);
		ok(req, "¡Gracias! Recibimos tu mensaje y te responderemos pronto.");
		redirigir(req, resp, "/contacto");
	}
}
