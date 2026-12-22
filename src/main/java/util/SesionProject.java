package util;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

import entidad.Carrito;
import entidad.Usuario;

/** Todo lo que se hace con la sesion HTTP pasa por aqui. */
public final class SesionProject {

	private SesionProject() {
	}

	/** Abre una sesion nueva (evita la fijacion de sesion) conservando el carrito del visitante. */
	public static void iniciar(HttpServletRequest request, Usuario usuario) {
		Carrito carritoPrevio = null;
		String destino = null;
		HttpSession anterior = request.getSession(false);
		if (anterior != null) {
			carritoPrevio = (Carrito) anterior.getAttribute(Constantes.SESION_CARRITO);
			destino = (String) anterior.getAttribute(Constantes.SESION_DESTINO);
			anterior.invalidate();
		}
		HttpSession sesion = request.getSession(true);
		sesion.setMaxInactiveInterval(Constantes.TIEMPO_INACTIVIDAD);
		usuario.setClave(null); // el hash nunca viaja en la sesion
		sesion.setAttribute(Constantes.SESION_USUARIO, usuario);
		sesion.setAttribute(Constantes.SESION_CSRF, Seguridad.generarToken());
		if (carritoPrevio != null) {
			sesion.setAttribute(Constantes.SESION_CARRITO, carritoPrevio);
		}
		if (destino != null) {
			sesion.setAttribute(Constantes.SESION_DESTINO, destino);
		}
	}

	public static Usuario getUsuario(HttpServletRequest request) {
		HttpSession sesion = request.getSession(false);
		return sesion == null ? null : (Usuario) sesion.getAttribute(Constantes.SESION_USUARIO);
	}

	public static void actualizarUsuario(HttpServletRequest request, Usuario usuario) {
		HttpSession sesion = request.getSession(false);
		if (sesion != null) {
			usuario.setClave(null);
			sesion.setAttribute(Constantes.SESION_USUARIO, usuario);
		}
	}

	public static void cerrar(HttpServletRequest request) {
		HttpSession sesion = request.getSession(false);
		if (sesion != null) {
			sesion.invalidate();
		}
	}

	/** Carrito de la sesion (se crea vacio la primera vez). */
	public static Carrito getCarrito(HttpServletRequest request) {
		HttpSession sesion = request.getSession(true);
		Carrito carrito = (Carrito) sesion.getAttribute(Constantes.SESION_CARRITO);
		if (carrito == null) {
			carrito = new Carrito();
			sesion.setAttribute(Constantes.SESION_CARRITO, carrito);
		}
		return carrito;
	}

	/** Token CSRF de la sesion; se crea si todavia no existe. */
	public static String getCsrf(HttpServletRequest request) {
		HttpSession sesion = request.getSession(true);
		String token = (String) sesion.getAttribute(Constantes.SESION_CSRF);
		if (token == null) {
			token = Seguridad.generarToken();
			sesion.setAttribute(Constantes.SESION_CSRF, token);
		}
		return token;
	}

	/** Panel al que debe ir cada tipo de cuenta despues de iniciar sesion. */
	public static String inicioSegunRol(Usuario usuario) {
		if (usuario.isAdministrador()) {
			return "/admin/dashboard";
		}
		if (usuario.isTrabajador()) {
			return "/trabajador/pedidos";
		}
		return "/inicio";
	}
}
