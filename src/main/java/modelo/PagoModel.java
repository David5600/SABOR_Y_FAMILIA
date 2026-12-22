package modelo;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.List;

import entidad.Pago;
import interfaces.PagoInterface;

public class PagoModel extends ModeloBase implements PagoInterface {

	private static Pago mapear(ResultSet rs) throws SQLException {
		Pago p = new Pago();
		p.setId(rs.getInt("id_pago"));
		p.setIdPedido(rs.getInt("id_pedido"));
		p.setCodigoPedido(rs.getString("codigo_pedido"));
		p.setCliente(rs.getString("cliente"));
		p.setMetodo(rs.getString("metodo"));
		p.setImporte(rs.getBigDecimal("importe"));
		p.setEstado(rs.getString("estado"));
		p.setCodigoOperacion(rs.getString("codigo_operacion"));
		p.setReferencia(rs.getString("referencia"));
		p.setFechaRegistro(fechaHora(rs, "fecha_registro"));
		p.setFechaPago(fechaHora(rs, "fecha_pago"));
		return p;
	}

	@Override
	public List<Pago> listar(String metodo, String estado, LocalDate desde, LocalDate hasta) {
		return lista("sp_listar_pagos(?,?,?,?)", cs -> {
			setTextoNulo(cs, 1, metodo);
			setTextoNulo(cs, 2, estado);
			setFechaNula(cs, 3, desde);
			setFechaNula(cs, 4, hasta);
		}, PagoModel::mapear);
	}

	@Override
	public void actualizarEstado(int idPago, String estado) {
		ejecutar("sp_actualizar_estado_pago(?,?)", cs -> {
			cs.setInt(1, idPago);
			cs.setString(2, estado);
		});
	}
}
