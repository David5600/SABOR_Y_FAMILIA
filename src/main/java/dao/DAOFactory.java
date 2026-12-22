package dao;

import interfaces.CategoriaInterface;
import interfaces.ConfiguracionInterface;
import interfaces.ContactoInterface;
import interfaces.DeliveryInterface;
import interfaces.InventarioInterface;
import interfaces.MesaInterface;
import interfaces.PagoInterface;
import interfaces.PedidoInterface;
import interfaces.ProductoInterface;
import interfaces.PromocionInterface;
import interfaces.ReporteInterface;
import interfaces.TrabajadorInterface;
import interfaces.UsuarioInterface;
import interfaces.ZonaDeliveryInterface;

/** Fabrica abstracta: cada motor de base de datos tiene su propia fabrica concreta. */
public abstract class DAOFactory {

	public static final int MYSQL = 1;

	public abstract UsuarioInterface getUsuario();

	public abstract TrabajadorInterface getTrabajador();

	public abstract CategoriaInterface getCategoria();

	public abstract ProductoInterface getProducto();

	public abstract MesaInterface getMesa();

	public abstract ZonaDeliveryInterface getZonaDelivery();

	public abstract PromocionInterface getPromocion();

	public abstract InventarioInterface getInventario();

	public abstract PedidoInterface getPedido();

	public abstract PagoInterface getPago();

	public abstract DeliveryInterface getDelivery();

	public abstract ReporteInterface getReporte();

	public abstract ConfiguracionInterface getConfiguracion();

	public abstract ContactoInterface getContacto();

	public static DAOFactory getDaoFactory(int tipo) {
		switch (tipo) {
		case MYSQL:
			return new MysqlDAOFactory();
		default:
			throw new IllegalArgumentException("Tipo de base de datos no soportado: " + tipo);
		}
	}
}
