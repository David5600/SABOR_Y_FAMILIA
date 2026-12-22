package util.enums;

import java.util.ArrayList;
import java.util.List;

/** Estados de un pedido y las transiciones permitidas (unica fuente de verdad del flujo). */
public enum EstadoPedido {
	PENDIENTE("Pendiente", "estado-pendiente"),
	CONFIRMADO("Confirmado", "estado-confirmado"),
	EN_PREPARACION("En preparación", "estado-preparacion"),
	LISTO("Listo", "estado-listo"),
	EN_CAMINO("En camino", "estado-camino"),
	ENTREGADO("Entregado", "estado-entregado"),
	CANCELADO("Cancelado", "estado-cancelado");

	private final String etiqueta;
	private final String claseCss;

	EstadoPedido(String etiqueta, String claseCss) {
		this.etiqueta = etiqueta;
		this.claseCss = claseCss;
	}

	public String getCodigo() {
		return name();
	}

	public String getEtiqueta() {
		return etiqueta;
	}

	public String getClaseCss() {
		return claseCss;
	}

	public boolean isFinal() {
		return this == ENTREGADO || this == CANCELADO;
	}

	/** A que estados se puede pasar desde este, segun la modalidad del pedido. */
	public List<EstadoPedido> siguientes(Modalidad modalidad) {
		List<EstadoPedido> lista = new ArrayList<>();
		switch (this) {
		case PENDIENTE:
			lista.add(CONFIRMADO);
			lista.add(CANCELADO);
			break;
		case CONFIRMADO:
			lista.add(EN_PREPARACION);
			lista.add(CANCELADO);
			break;
		case EN_PREPARACION:
			lista.add(LISTO);
			lista.add(CANCELADO);
			break;
		case LISTO:
			lista.add(modalidad == Modalidad.DELIVERY ? EN_CAMINO : ENTREGADO);
			lista.add(CANCELADO);
			break;
		case EN_CAMINO:
			lista.add(ENTREGADO);
			lista.add(CANCELADO);
			break;
		default:
			break;
		}
		return lista;
	}

	public boolean puedePasarA(EstadoPedido destino, Modalidad modalidad) {
		return siguientes(modalidad).contains(destino);
	}

	/** Devuelve el estado o null si el texto no corresponde a ninguno (nunca lanza excepcion). */
	public static EstadoPedido desde(String texto) {
		if (texto == null) {
			return null;
		}
		try {
			return valueOf(texto.trim().toUpperCase());
		} catch (IllegalArgumentException e) {
			return null;
		}
	}
}
