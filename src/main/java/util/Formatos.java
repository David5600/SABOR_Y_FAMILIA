package util;

import java.time.format.DateTimeFormatter;
import java.time.temporal.TemporalAccessor;
import java.util.Locale;

/** Formatos de fecha y dinero. Se usan desde las JSP mediante las funciones EL de sf.tld. */
public final class Formatos {

	private static final Locale PERU = Locale.forLanguageTag("es-PE");
	private static final DateTimeFormatter FECHA = DateTimeFormatter.ofPattern("dd/MM/yyyy", PERU);
	private static final DateTimeFormatter FECHA_HORA = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm", PERU);
	private static final DateTimeFormatter HORA = DateTimeFormatter.ofPattern("HH:mm", PERU);
	private static final DateTimeFormatter FECHA_LARGA = DateTimeFormatter.ofPattern("EEEE d 'de' MMMM", PERU);
	private static final DateTimeFormatter INPUT_LOCAL = DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm");
	private static final DateTimeFormatter INPUT_FECHA = DateTimeFormatter.ofPattern("yyyy-MM-dd");

	private Formatos() {
	}

	private static String dar(DateTimeFormatter f, TemporalAccessor t) {
		return t == null ? "" : f.format(t);
	}

	public static String fecha(TemporalAccessor t) {
		return dar(FECHA, t);
	}

	public static String fechaHora(TemporalAccessor t) {
		return dar(FECHA_HORA, t);
	}

	public static String hora(TemporalAccessor t) {
		return dar(HORA, t);
	}

	public static String fechaLarga(TemporalAccessor t) {
		return dar(FECHA_LARGA, t);
	}

	public static String valorInputFechaHora(TemporalAccessor t) {
		return dar(INPUT_LOCAL, t);
	}

	public static String valorInputFecha(TemporalAccessor t) {
		return dar(INPUT_FECHA, t);
	}

	/** S/ 1,250.50 (en Peru se usa coma de miles y punto decimal). */
	public static String dinero(Object monto) {
		if (monto == null) {
			return "";
		}
		java.math.BigDecimal valor = (monto instanceof java.math.BigDecimal) ? (java.math.BigDecimal) monto
				: new java.math.BigDecimal(monto.toString());
		return String.format(Locale.US, "S/ %,.2f", valor);
	}
}
