package util;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeParseException;
import java.util.regex.Pattern;

/** Validaciones de datos que llegan de formularios. Siempre se validan en el servidor. */
public final class Validador {

	private static final Pattern CORREO = Pattern.compile("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");
	private static final Pattern TELEFONO = Pattern.compile("^[0-9]{7,9}$");
	private static final Pattern CELULAR = Pattern.compile("^9[0-9]{8}$");
	private static final Pattern DNI = Pattern.compile("^[0-9]{8}$");
	private static final Pattern CODIGO_CUPON = Pattern.compile("^[A-Za-z0-9_-]{3,30}$");

	private Validador() {
	}

	/** Quita espacios y caracteres de control. Nunca devuelve null. */
	public static String limpiar(String texto) {
		if (texto == null) {
			return "";
		}
		return texto.replaceAll("[\\p{Cntrl}&&[^\\n\\r\\t]]", "").trim();
	}

	public static boolean longitud(String texto, int min, int max) {
		return texto != null && texto.length() >= min && texto.length() <= max;
	}

	public static boolean esCorreo(String texto) {
		return texto != null && texto.length() <= 120 && CORREO.matcher(texto).matches();
	}

	/** Acepta celular (9 digitos que empiezan en 9) o fijo de 7 a 9 digitos, sin espacios. */
	public static boolean esTelefono(String texto) {
		return texto != null && TELEFONO.matcher(texto).matches();
	}

	public static boolean esCelular(String texto) {
		return texto != null && CELULAR.matcher(texto).matches();
	}

	public static boolean esDni(String texto) {
		return texto != null && DNI.matcher(texto).matches();
	}

	public static boolean esCodigoCupon(String texto) {
		return texto != null && CODIGO_CUPON.matcher(texto).matches();
	}

	/** Minimo 8 caracteres, con al menos una letra y un numero. */
	public static boolean esClaveSegura(String clave) {
		return clave != null && clave.length() >= 8 && clave.length() <= 64
				&& clave.matches(".*[A-Za-z].*") && clave.matches(".*[0-9].*");
	}

	public static String mensajeClave() {
		return "La contraseña debe tener entre 8 y 64 caracteres, con al menos una letra y un número";
	}

	/** Numero entero o el valor por defecto si no se puede leer. */
	public static int entero(String texto, int porDefecto) {
		try {
			return Integer.parseInt(texto.trim());
		} catch (RuntimeException e) {
			return porDefecto;
		}
	}

	/** Decimal con maximo 2 decimales, o null si no es valido. Acepta coma o punto. */
	public static BigDecimal decimal(String texto) {
		if (texto == null || texto.isBlank()) {
			return null;
		}
		try {
			BigDecimal valor = new BigDecimal(texto.trim().replace(',', '.'));
			if (valor.scale() > 2 || valor.compareTo(BigDecimal.valueOf(100000)) > 0) {
				return null;
			}
			return valor;
		} catch (NumberFormatException e) {
			return null;
		}
	}

	public static LocalDate fecha(String texto) {
		try {
			return LocalDate.parse(texto.trim());
		} catch (RuntimeException e) {
			return null;
		}
	}

	/** Lee el valor de un input datetime-local (2026-12-17T20:30). */
	public static LocalDateTime fechaHora(String texto) {
		try {
			return LocalDateTime.parse(texto.trim());
		} catch (DateTimeParseException | NullPointerException e) {
			return null;
		}
	}
}
