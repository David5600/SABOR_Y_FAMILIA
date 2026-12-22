package servlet;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import util.DAOException;
import util.Validador;

/** Pantalla de error amigable. Los detalles tecnicos solo van al registro del servidor, nunca al navegador. */
@WebServlet(name = "ErrorServlet", urlPatterns = { "/error" })
public class ErrorServlet extends BaseServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void service(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		Integer codigo = (Integer) req.getAttribute("javax.servlet.error.status_code");
		Throwable causa = (Throwable) req.getAttribute("javax.servlet.error.exception");
		String mensajeOriginal = (String) req.getAttribute("javax.servlet.error.message");

		int estado = codigo == null ? 500 : codigo;
		if (causa != null) {
			estado = 500;
			log("Error no controlado en " + req.getAttribute("javax.servlet.error.request_uri"), causa);
		}
		String titulo;
		String mensaje;
		switch (estado) {
		case 403:
			titulo = "Acceso no permitido";
			mensaje = mensajeOriginal != null && !mensajeOriginal.isBlank() ? Validador.limpiar(mensajeOriginal)
					: "No tienes permiso para ver esta página.";
			break;
		case 404:
			titulo = "Página no encontrada";
			mensaje = "La página que buscas no existe o fue movida.";
			break;
		case 405:
			titulo = "Operación no permitida";
			mensaje = "Esa acción no está disponible desde esta dirección.";
			break;
		default:
			titulo = "Algo salió mal";
			mensaje = "Tuvimos un problema al procesar tu solicitud. Inténtalo de nuevo en unos minutos.";
			estado = 500;
		}
		req.setAttribute("errorCodigo", estado);
		req.setAttribute("errorTitulo", titulo);
		req.setAttribute("errorMensaje", mensaje);
		// Pista para quien esta configurando el proyecto (no revela datos internos)
		req.setAttribute("errorPistaConfiguracion", causa instanceof DAOException);
		resp.setStatus(estado);
		mostrar(req, resp, "error");
	}
}
