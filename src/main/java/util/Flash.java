package util;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

/** Mensajes que sobreviven a una redireccion (se muestran una sola vez). */
public final class Flash {

	private Flash() {
	}

	public static void ok(HttpServletRequest request, String mensaje) {
		request.getSession(true).setAttribute(Constantes.FLASH_OK, mensaje);
	}

	public static void error(HttpServletRequest request, String mensaje) {
		request.getSession(true).setAttribute(Constantes.FLASH_ERROR, mensaje);
	}

	/** Pasa los mensajes pendientes de la sesion al request para que la JSP los muestre, y los borra. */
	public static void transferir(HttpServletRequest request) {
		HttpSession sesion = request.getSession(false);
		if (sesion == null) {
			return;
		}
		for (String clave : new String[] { Constantes.FLASH_OK, Constantes.FLASH_ERROR }) {
			Object valor = sesion.getAttribute(clave);
			if (valor != null) {
				request.setAttribute(clave, valor);
				sesion.removeAttribute(clave);
			}
		}
	}
}
