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
import modelo.CategoriaModel;
import modelo.ConfiguracionModel;
import modelo.ContactoModel;
import modelo.DeliveryModel;
import modelo.InventarioModel;
import modelo.MesaModel;
import modelo.PagoModel;
import modelo.PedidoModel;
import modelo.ProductoModel;
import modelo.PromocionModel;
import modelo.ReporteModel;
import modelo.TrabajadorModel;
import modelo.UsuarioModel;
import modelo.ZonaDeliveryModel;

public class MysqlDAOFactory extends DAOFactory {

	@Override
	public UsuarioInterface getUsuario() {
		return new UsuarioModel();
	}

	@Override
	public TrabajadorInterface getTrabajador() {
		return new TrabajadorModel();
	}

	@Override
	public CategoriaInterface getCategoria() {
		return new CategoriaModel();
	}

	@Override
	public ProductoInterface getProducto() {
		return new ProductoModel();
	}

	@Override
	public MesaInterface getMesa() {
		return new MesaModel();
	}

	@Override
	public ZonaDeliveryInterface getZonaDelivery() {
		return new ZonaDeliveryModel();
	}

	@Override
	public PromocionInterface getPromocion() {
		return new PromocionModel();
	}

	@Override
	public InventarioInterface getInventario() {
		return new InventarioModel();
	}

	@Override
	public PedidoInterface getPedido() {
		return new PedidoModel();
	}

	@Override
	public PagoInterface getPago() {
		return new PagoModel();
	}

	@Override
	public DeliveryInterface getDelivery() {
		return new DeliveryModel();
	}

	@Override
	public ReporteInterface getReporte() {
		return new ReporteModel();
	}

	@Override
	public ConfiguracionInterface getConfiguracion() {
		return new ConfiguracionModel();
	}

	@Override
	public ContactoInterface getContacto() {
		return new ContactoModel();
	}
}
