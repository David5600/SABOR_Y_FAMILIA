package tags;

import java.time.temporal.TemporalAccessor;

import util.Formatos;
import util.enums.EstadoMesa;
import util.enums.EstadoPago;
import util.enums.EstadoPedido;
import util.enums.MetodoPago;
import util.enums.Modalidad;
import util.enums.Turno;

/** Funciones que las JSP llaman como ${sf:fecha(x)} (declaradas en WEB-INF/sf.tld). */
public final class FuncionesEL {

	private FuncionesEL() {
	}

	public static String fecha(TemporalAccessor t) {
		return Formatos.fecha(t);
	}

	public static String fechaHora(TemporalAccessor t) {
		return Formatos.fechaHora(t);
	}

	public static String hora(TemporalAccessor t) {
		return Formatos.hora(t);
	}

	public static String fechaLarga(TemporalAccessor t) {
		return Formatos.fechaLarga(t);
	}

	public static String inputFechaHora(TemporalAccessor t) {
		return Formatos.valorInputFechaHora(t);
	}

	public static String inputFecha(TemporalAccessor t) {
		return Formatos.valorInputFecha(t);
	}

	public static String dinero(Object monto) {
		return Formatos.dinero(monto);
	}

	public static String etiquetaEstado(String codigo) {
		EstadoPedido e = EstadoPedido.desde(codigo);
		return e == null ? String.valueOf(codigo) : e.getEtiqueta();
	}

	public static String claseEstado(String codigo) {
		EstadoPedido e = EstadoPedido.desde(codigo);
		return e == null ? "" : e.getClaseCss();
	}

	public static String etiquetaModalidad(String codigo) {
		Modalidad m = Modalidad.desde(codigo);
		return m == null ? String.valueOf(codigo) : m.getEtiqueta();
	}

	public static String iconoModalidad(String codigo) {
		Modalidad m = Modalidad.desde(codigo);
		return m == null ? "bi-question-circle" : m.getIcono();
	}

	public static String etiquetaMetodo(String codigo) {
		MetodoPago m = MetodoPago.desde(codigo);
		return m == null ? String.valueOf(codigo) : m.getEtiqueta();
	}

	public static String iconoMetodo(String codigo) {
		MetodoPago m = MetodoPago.desde(codigo);
		return m == null ? "bi-wallet2" : m.getIcono();
	}

	public static String etiquetaEstadoPago(String codigo) {
		EstadoPago e = EstadoPago.desde(codigo);
		return e == null ? String.valueOf(codigo) : e.getEtiqueta();
	}

	public static String claseEstadoPago(String codigo) {
		EstadoPago e = EstadoPago.desde(codigo);
		return e == null ? "" : e.getClaseCss();
	}

	public static String etiquetaEstadoMesa(String codigo) {
		EstadoMesa e = EstadoMesa.desde(codigo);
		return e == null ? String.valueOf(codigo) : e.getEtiqueta();
	}

	public static String claseEstadoMesa(String codigo) {
		EstadoMesa e = EstadoMesa.desde(codigo);
		return e == null ? "" : e.getClaseCss();
	}

	public static String etiquetaTurno(String codigo) {
		Turno t = Turno.desde(codigo);
		return t == null ? String.valueOf(codigo) : t.getEtiqueta();
	}

	/** "Camila Torres" -> "CT" para los avatares. */
	public static String iniciales(String nombre) {
		if (nombre == null || nombre.isBlank()) {
			return "?";
		}
		String[] partes = nombre.trim().split("\\s+");
		String a = partes[0].substring(0, 1);
		String b = partes.length > 1 ? partes[partes.length - 1].substring(0, 1) : "";
		return (a + b).toUpperCase();
	}

	/** Primer nombre para saludar. */
	public static String primerNombre(String nombres) {
		if (nombres == null || nombres.isBlank()) {
			return "";
		}
		return nombres.trim().split("\\s+")[0];
	}

	/** Valor seguro para usar dentro de un atributo data-* o de un texto. */
	public static String escapar(String texto) {
		return Escape.html(texto);
	}
}
