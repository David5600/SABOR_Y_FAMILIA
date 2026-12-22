package servlet.admin;

import java.io.IOException;
import java.time.LocalTime;
import java.time.format.DateTimeParseException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import entidad.ConfigItem;
import listeners.AppListener;
import util.Validador;

/** Configuracion general del restaurante y bandeja de mensajes del formulario de contacto. */
@WebServlet(name = "ConfiguracionAdminServlet", urlPatterns = { "/admin/configuracion" })
public class ConfiguracionAdminServlet extends AdminServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		req.setAttribute("items", fabrica.getConfiguracion().listar());
		req.setAttribute("mensajes", fabrica.getContacto().listar());
		vista(req, resp, "configuracion", "configuracion", "Configuración");
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		switch (accion(req)) {
		case "guardar":
			guardar(req, resp);
			return;
		case "leido":
			fabrica.getContacto().marcarLeido(entero(req, "id", 0), marcado(req, "valor"));
			break;
		case "eliminar-mensaje":
			fabrica.getContacto().eliminar(entero(req, "id", 0));
			ok(req, "Mensaje eliminado");
			break;
		default:
			error(req, "Acción no válida");
		}
		redirigir(req, resp, "/admin/configuracion#mensajes");
	}

	private void guardar(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		java.util.Map<String, String> nuevos = new java.util.LinkedHashMap<>();
		String problema = null;
		for (ConfigItem item : fabrica.getConfiguracion().listar()) {
			String valor = texto(req, "c_" + item.getClave());
			if (valor.isEmpty() || valor.length() > 300) {
				problema = "\"" + item.getDescripcion() + "\" debe tener entre 1 y 300 caracteres";
				break;
			}
			String clave = item.getClave();
			if (("hora_apertura".equals(clave) || "hora_cierre".equals(clave)) && !horaValida(valor)) {
				problema = "La hora debe tener el formato HH:mm (por ejemplo 11:00)";
				break;
			}
			if ("minutos_minimos_recojo".equals(clave)
					&& (Validador.entero(valor, -1) < 0 || Validador.entero(valor, -1) > 600)) {
				problema = "Los minutos mínimos de recojo deben estar entre 0 y 600";
				break;
			}
			if ("pedido_minimo_delivery".equals(clave) && Validador.decimal(valor) == null) {
				problema = "El pedido mínimo de delivery debe ser un monto válido (por ejemplo 25.00)";
				break;
			}
			if ("correo".equals(clave) && !Validador.esCorreo(valor)) {
				problema = "El correo de contacto no es válido";
				break;
			}
			nuevos.put(clave, valor);
		}
		if (problema != null) {
			error(req, problema);
		} else {
			nuevos.forEach((k, v) -> fabrica.getConfiguracion().guardar(k, v));
			AppListener.cargarConfiguracion(getServletContext());
			ok(req, "Configuración guardada");
		}
		redirigir(req, resp, "/admin/configuracion");
	}

	private boolean horaValida(String texto) {
		try {
			LocalTime.parse(texto);
			return true;
		} catch (DateTimeParseException e) {
			return false;
		}
	}
}
