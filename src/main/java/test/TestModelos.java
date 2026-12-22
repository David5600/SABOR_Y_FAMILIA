package test;

import java.math.BigDecimal;
import java.time.LocalDate;

import dao.DAOFactory;
import entidad.Carrito;
import entidad.Pedido;
import entidad.Producto;
import entidad.SolicitudPedido;
import entidad.Usuario;
import util.NegocioException;
import util.Seguridad;
import util.enums.EstadoPedido;

/**
 * Prueba de humo de la capa de datos contra la base real (no usa JUnit para no agregar librerias).
 * Ejecutar como Java Application con la base BD_SABOR_FAMILIA recien creada con el script.
 * Termina con un codigo distinto de cero si algo falla.
 */
public class TestModelos {

	private static int fallos = 0;

	private static void comprobar(String nombre, boolean condicion) {
		System.out.println((condicion ? "  OK   " : "  FALLA ") + nombre);
		if (!condicion) {
			fallos++;
		}
	}

	public static void main(String[] args) {
		DAOFactory f = DAOFactory.getDaoFactory(DAOFactory.MYSQL);

		System.out.println("== Seguridad");
		String hash = Seguridad.hashClave("Prueba123");
		comprobar("hash distinto cada vez (sal)", !hash.equals(Seguridad.hashClave("Prueba123")));
		comprobar("clave correcta verifica", Seguridad.verificarClave("Prueba123", hash));
		comprobar("clave incorrecta no verifica", !Seguridad.verificarClave("otra", hash));

		System.out.println("== Cuentas");
		Usuario admin = f.getUsuario().autenticar("admin@saborfamilia.pe", "Admin123*");
		comprobar("login administrador", admin != null && admin.isAdministrador() && admin.getClave() == null);
		Usuario trab = f.getUsuario().autenticar("trabajador@saborfamilia.pe", "Trabajador123*");
		comprobar("login trabajador", trab != null && trab.isTrabajador());
		Usuario cli = f.getUsuario().autenticar("cliente@saborfamilia.pe", "Cliente123*");
		comprobar("login cliente", cli != null && cli.isCliente());
		comprobar("clave mala rechazada", f.getUsuario().autenticar("cliente@saborfamilia.pe", "mala") == null);
		comprobar("correo inexistente rechazado", f.getUsuario().autenticar("nadie@x.pe", "Cliente123*") == null);
		comprobar("inyeccion SQL en correo no entra", f.getUsuario().autenticar("' OR '1'='1", "x") == null);

		System.out.println("== Carta");
		comprobar("9 categorias activas", f.getCategoria().listar(true).size() == 9);
		Producto lomo = f.getProducto().buscar("lomo saltado", null, null, null, null).get(0);
		comprobar("lomo saltado cuesta 28.00", lomo.getPrecio().compareTo(new BigDecimal("28.00")) == 0);
		var asc = f.getProducto().buscar(null, null, null, null, "PRECIO_ASC");
		comprobar("orden por precio ascendente", asc.get(0).getPrecio().compareTo(asc.get(asc.size() - 1).getPrecio()) <= 0);
		comprobar("filtro de precio", f.getProducto().buscar(null, null, new BigDecimal("20"), new BigDecimal("25"), null)
				.stream().allMatch(p -> p.getPrecio().compareTo(new BigDecimal("20")) >= 0 && p.getPrecio().compareTo(new BigDecimal("25")) <= 0));

		System.out.println("== Pedido completo (delivery + cupon + Yape)");
		Producto ceviche = f.getProducto().buscar("ceviche", null, null, null, null).get(0);
		Integer stockAntes = ceviche.getStockActual();
		Carrito carrito = new Carrito();
		carrito.agregar(lomo, 2);
		carrito.agregar(ceviche, 1);
		SolicitudPedido s = new SolicitudPedido();
		s.setIdUsuario(cli.getId());
		s.setModalidad("DELIVERY");
		s.setIdZona(1);
		s.setDireccion("Av. Prueba 123");
		s.setTelefonoEntrega("987654321");
		s.setMetodoPago("YAPE");
		s.setReferenciaPago("Cel. *****321");
		s.setCodigoCupon("BIENVENIDO10");
		Pedido creado = f.getPedido().registrar(s, carrito);
		Pedido p = f.getPedido().obtener(creado.getId());
		BigDecimal esperadoSub = new BigDecimal("86.00"); // 2 x 28 + 30
		comprobar("subtotal 86.00", p.getSubtotal().compareTo(esperadoSub) == 0);
		comprobar("descuento 10% = 8.60", p.getDescuento().compareTo(new BigDecimal("8.60")) == 0);
		comprobar("envio de la zona = 4.00", p.getCostoEnvio().compareTo(new BigDecimal("4.00")) == 0);
		comprobar("total 81.40", p.getTotal().compareTo(new BigDecimal("81.40")) == 0);
		comprobar("pago Yape queda PAGADO", "PAGADO".equals(p.getEstadoPago()) && p.getCodigoOperacion().startsWith("SIM-YAP"));
		comprobar("estado inicial PENDIENTE con historial", "PENDIENTE".equals(p.getEstado()) && p.getHistorial().size() == 1);
		comprobar("se descontó el stock", f.getProducto().obtener(ceviche.getId()).getStockActual() == stockAntes - 1);

		System.out.println("== Flujo de estados");
		try {
			f.getPedido().cambiarEstado(p.getId(), EstadoPedido.ENTREGADO, trab.getId(), null);
			comprobar("no se puede saltar de Pendiente a Entregado", false);
		} catch (NegocioException e) {
			comprobar("no se puede saltar de Pendiente a Entregado", true);
		}
		for (EstadoPedido e : new EstadoPedido[] { EstadoPedido.CONFIRMADO, EstadoPedido.EN_PREPARACION, EstadoPedido.LISTO,
				EstadoPedido.EN_CAMINO, EstadoPedido.ENTREGADO }) {
			f.getPedido().cambiarEstado(p.getId(), e, trab.getId(), null);
		}
		comprobar("pedido llega a Entregado", "ENTREGADO".equals(f.getPedido().obtener(p.getId()).getEstado()));

		System.out.println("== Pedido en mesa + cancelacion devuelve stock y libera mesa");
		Carrito c2 = new Carrito();
		c2.agregar(lomo, 1);
		SolicitudPedido m = new SolicitudPedido();
		m.setIdUsuario(cli.getId());
		m.setModalidad("MESA");
		m.setIdMesa(1);
		m.setMetodoPago("EFECTIVO");
		Integer stockLomo = f.getProducto().obtener(lomo.getId()).getStockActual();
		Pedido pm = f.getPedido().registrar(m, c2);
		comprobar("mesa 1 queda ocupada", "OCUPADA".equals(f.getMesa().obtener(1).getEstado()));
		try {
			f.getPedido().registrar(m, c2);
			comprobar("no se puede pedir una mesa ocupada", false);
		} catch (NegocioException e) {
			comprobar("no se puede pedir una mesa ocupada", true);
		}
		comprobar("la transaccion fallida no dejo stock descontado", f.getProducto().obtener(lomo.getId()).getStockActual() == stockLomo - 1);
		f.getPedido().cambiarEstado(pm.getId(), EstadoPedido.CANCELADO, cli.getId(), "prueba");
		comprobar("mesa liberada al cancelar", "DISPONIBLE".equals(f.getMesa().obtener(1).getEstado()));
		comprobar("stock devuelto al cancelar", f.getProducto().obtener(lomo.getId()).getStockActual() == stockLomo);
		comprobar("pago anulado al cancelar", "ANULADO".equals(f.getPedido().obtener(pm.getId()).getEstadoPago()));

		System.out.println("== Reportes");
		comprobar("dashboard responde", f.getReporte().dashboard().getTotalUsuarios() >= 3);
		LocalDate hoy = LocalDate.now();
		comprobar("reporte de ventas responde", f.getReporte().resumen(hoy.minusDays(30), hoy).getPedidos() > 0);

		System.out.println(fallos == 0 ? "\nTODO CORRECTO" : "\nHAY " + fallos + " FALLO(S)");
		System.exit(fallos == 0 ? 0 : 1);
	}
}
