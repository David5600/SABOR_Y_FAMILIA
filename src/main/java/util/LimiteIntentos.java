package util;

import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ConcurrentMap;

/** Frena la adivinacion de contrasenas: 5 fallos seguidos bloquean el acceso 10 minutos. */
public final class LimiteIntentos {

	private static final int MAXIMO = 5;
	private static final long BLOQUEO_MS = 10 * 60 * 1000L;

	private static final class Registro {
		int fallos;
		long bloqueadoHasta;
	}

	private static final ConcurrentMap<String, Registro> REGISTROS = new ConcurrentHashMap<>();

	private LimiteIntentos() {
	}

	public static boolean bloqueado(String clave) {
		Registro r = REGISTROS.get(clave);
		if (r == null) {
			return false;
		}
		synchronized (r) {
			if (r.bloqueadoHasta > System.currentTimeMillis()) {
				return true;
			}
			if (r.bloqueadoHasta != 0) {
				REGISTROS.remove(clave, r);
			}
			return false;
		}
	}

	public static void fallo(String clave) {
		Registro r = REGISTROS.computeIfAbsent(clave, k -> new Registro());
		synchronized (r) {
			r.fallos++;
			if (r.fallos >= MAXIMO) {
				r.bloqueadoHasta = System.currentTimeMillis() + BLOQUEO_MS;
				r.fallos = 0;
			}
		}
	}

	public static void exito(String clave) {
		REGISTROS.remove(clave);
	}

	/** Solo para pruebas. */
	public static void reiniciar() {
		REGISTROS.clear();
	}
}
