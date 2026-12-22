package modelo;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;

import entidad.EnvioDelivery;
import interfaces.DeliveryInterface;

public class DeliveryModel extends ModeloBase implements DeliveryInterface {

	private static EnvioDelivery mapear(ResultSet rs) throws SQLException {
		EnvioDelivery e = new EnvioDelivery();
		e.setIdPedido(rs.getInt("id_pedido"));
		e.setCodigo(rs.getString("codigo"));
		e.setCliente(rs.getString("cliente"));
		e.setDireccion(rs.getString("direccion"));
		e.setReferencia(rs.getString("referencia"));
		e.setTelefono(rs.getString("telefono"));
		e.setZona(rs.getString("zona"));
		e.setCostoEnvio(rs.getBigDecimal("costo_envio"));
		e.setEstado(rs.getString("estado"));
		e.setTotal(rs.getBigDecimal("total"));
		e.setFechaPedido(fechaHora(rs, "fecha_pedido"));
		e.setFechaSalida(fechaHora(rs, "fecha_salida"));
		e.setFechaEntrega(fechaHora(rs, "fecha_entrega"));
		return e;
	}

	@Override
	public List<EnvioDelivery> listar(Integer idZona, boolean soloActivos) {
		return lista("sp_listar_delivery(?,?)", cs -> {
			setEnteroNulo(cs, 1, idZona);
			cs.setInt(2, soloActivos ? 1 : 0);
		}, DeliveryModel::mapear);
	}
}
