package servlet.cliente;

import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.format.DateTimeParseException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import entidad.Carrito;
import entidad.Pedido;
import entidad.Promocion;
import entidad.SolicitudPedido;
import servlet.BaseServlet;
import util.Constantes;
import util.NegocioException;
import util.SesionProject;
import util.Validador;
import util.enums.MetodoPago;
import util.enums.Modalidad;

/** Confirmacion del pedido: modalidad (delivery, recojo, mesa), metodo de pago simulado y cupon. */
@WebServlet(name = "CheckoutServlet", urlPatterns = { "/cliente/checkout" })
public class CheckoutServlet extends BaseServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		Carrito carrito = SesionProject.getCarrito(req);
		if (carrito.isVacio()) {
			error(req, "Tu carrito está vacío. Agrega algunos platos para continuar.");
			redirigir(req, resp, "/menu");
			return;
		}
		cargarFormulario(req, carrito);
		mostrar(req, resp, "cliente/checkout");
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		Carrito carrito = SesionProject.getCarrito(req);
		if ("cupon".equals(accion(req))) {
			validarCupon(req, resp, carrito);
			return;
		}
		if (carrito.isVacio()) {
			error(req, "Tu carrito está vacío");
			redirigir(req, resp, "/menu");
			return;
		}

		SolicitudPedido s = new SolicitudPedido();
		String problema = armarSolicitud(req, carrito, s);
		if (problema == null) {
			try {
				Pedido pedido = fabrica.getPedido().registrar(s, carrito);
				carrito.vaciar();
				ok(req, "¡Pedido " + pedido.getCodigo() + " registrado! Te mostramos tu comprobante.");
				redirigir(req, resp, "/cliente/pedidos?id=" + pedido.getId() + "&nuevo=1");
				return;
			} catch (NegocioException e) {
				problema = e.getMessage();
			}
		}
		req.setAttribute("error", problema);
		cargarFormulario(req, carrito);
		mostrar(req, resp, "cliente/checkout");
	}

	private void cargarFormulario(HttpServletRequest req, Carrito carrito) {
		LocalDateTime minimo = LocalDateTime.now().plusMinutes(minutosMinimosRecojo()).withSecond(0).withNano(0);
		req.setAttribute("zonas", fabrica.getZonaDelivery().listar(true));
		req.setAttribute("mesas", fabrica.getMesa().listar(true));
		req.setAttribute("minimoRecojo", minimo);
		req.setAttribute("maximoRecojo", LocalDateTime.now().plusDays(7).withSecond(0).withNano(0));
		req.setAttribute("pedidoMinimoDelivery", decimalConfig("pedido_minimo_delivery", BigDecimal.ZERO));
		req.setAttribute("metodos", MetodoPago.values());
		req.setAttribute("usuarioPedido", usuarioActual(req));
	}

	/** Valida todo el formulario en el servidor. Devuelve el mensaje de error o null si esta correcto. */
	private String armarSolicitud(HttpServletRequest req, Carrito carrito, SolicitudPedido s) {
		s.setIdUsuario(usuarioActual(req).getId());

		Modalidad modalidad = Modalidad.desde(req.getParameter("modalidad"));
		if (modalidad == null) {
			return "Elige cómo quieres recibir tu pedido";
		}
		s.setModalidad(modalidad.name());
		s.setObservaciones(texto(req, "observaciones"));
		if (s.getObservaciones().length() > 300) {
			return "Las observaciones no pueden pasar de 300 caracteres";
		}

		switch (modalidad) {
		case DELIVERY: {
			int zona = entero(req, "idZona", 0);
			String direccion = texto(req, "direccion");
			String referencia = texto(req, "referenciaEntrega");
			String telefono = texto(req, "telefonoEntrega");
			if (zona <= 0) {
				return "Elige tu zona de reparto";
			}
			if (!Validador.longitud(direccion, 5, 200)) {
				return "Escribe tu dirección completa (entre 5 y 200 caracteres)";
			}
			if (referencia.length() > 200) {
				return "La referencia no puede pasar de 200 caracteres";
			}
			if (!Validador.esTelefono(telefono)) {
				return "Escribe un teléfono de contacto válido (7 a 9 dígitos, sin espacios)";
			}
			BigDecimal minimo = decimalConfig("pedido_minimo_delivery", BigDecimal.ZERO);
			if (carrito.getSubtotal().compareTo(minimo) < 0) {
				return "El pedido mínimo para delivery es " + util.Formatos.dinero(minimo);
			}
			s.setIdZona(zona);
			s.setDireccion(direccion);
			s.setReferenciaEntrega(referencia);
			s.setTelefonoEntrega(telefono);
			break;
		}
		case RECOJO: {
			LocalDateTime cuando = Validador.fechaHora(req.getParameter("fechaRecojo"));
			if (cuando == null) {
				return "Elige la fecha y hora en que recogerás tu pedido";
			}
			String problema = validarHoraRecojo(cuando);
			if (problema != null) {
				return problema;
			}
			s.setFechaRecojo(cuando);
			break;
		}
		default: {
			int mesa = entero(req, "idMesa", 0);
			if (mesa <= 0) {
				return "Elige una mesa disponible";
			}
			s.setIdMesa(mesa);
		}
		}

		MetodoPago metodo = MetodoPago.desde(req.getParameter("metodoPago"));
		if (metodo == null) {
			return "Elige un método de pago";
		}
		s.setMetodoPago(metodo.name());
		switch (metodo) {
		case TARJETA: {
			String titular = texto(req, "titular");
			if (!titular.matches("[\\p{L} .'-]{3,60}")) {
				return "Escribe el nombre del titular (solo letras, para la simulación)";
			}
			s.setReferenciaPago("Titular: " + titular);
			break;
		}
		case YAPE:
		case PLIN: {
			String celular = texto(req, "celularPago");
			if (!Validador.esCelular(celular)) {
				return "Escribe el celular desde el que pagarás (9 dígitos, empieza con 9)";
			}
			s.setReferenciaPago("Cel. *****" + celular.substring(6));
			break;
		}
		default:
			s.setReferenciaPago(null);
		}

		String cupon = texto(req, "cupon").toUpperCase();
		if (!cupon.isEmpty()) {
			if (!Validador.esCodigoCupon(cupon)) {
				return "El cupón solo puede tener letras, números y guiones";
			}
			s.setCodigoCupon(cupon);
		}
		return null;
	}

	private String validarHoraRecojo(LocalDateTime cuando) {
		int minutos = minutosMinimosRecojo();
		if (cuando.isBefore(LocalDateTime.now().plusMinutes(minutos).minusMinutes(1))) {
			return "El recojo debe ser al menos " + minutos + " minutos después de la hora actual";
		}
		if (cuando.isAfter(LocalDateTime.now().plusDays(7))) {
			return "Solo puedes programar recojos dentro de los próximos 7 días";
		}
		try {
			LocalTime apertura = LocalTime.parse(config().getOrDefault("hora_apertura", "11:00"));
			LocalTime cierre = LocalTime.parse(config().getOrDefault("hora_cierre", "22:00"));
			LocalDate dia = cuando.toLocalDate();
			if (cuando.toLocalTime().isBefore(apertura) || cuando.toLocalTime().isAfter(cierre)) {
				return "Atendemos de " + apertura + " a " + cierre + ". Elige una hora dentro de ese horario ("
						+ util.Formatos.fecha(dia) + ")";
			}
		} catch (DateTimeParseException e) {
			// Horario mal configurado: no se bloquea al cliente por un dato del administrador
		}
		return null;
	}

	private int minutosMinimosRecojo() {
		return Validador.entero(config().get("minutos_minimos_recojo"), 30);
	}

	private BigDecimal decimalConfig(String clave, BigDecimal porDefecto) {
		BigDecimal v = Validador.decimal(config().get(clave));
		return v == null ? porDefecto : v;
	}

	/** Respuesta JSON para el boton "Aplicar cupon" del formulario. */
	private void validarCupon(HttpServletRequest req, HttpServletResponse resp, Carrito carrito) throws IOException {
		String codigo = texto(req, "cupon").toUpperCase();
		if (!Validador.esCodigoCupon(codigo)) {
			json(resp, 200, "{\"ok\":false,\"mensaje\":\"Escribe un código de cupón válido\"}");
			return;
		}
		Promocion p = fabrica.getPromocion().validarCupon(codigo, carrito.getSubtotal());
		if (p == null) {
			json(resp, 200, "{\"ok\":false,\"mensaje\":\"El cupón no existe, venció o no alcanzas la compra mínima\"}");
			return;
		}
		json(resp, 200, "{\"ok\":true,\"mensaje\":" + jsonTexto("Cupón aplicado: " + p.getTitulo())
				+ ",\"descuento\":" + p.getDescuentoCalculado().toPlainString() + "}");
	}
}
