package modelo;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;

import entidad.Inventario;
import entidad.MovimientoInventario;
import interfaces.InventarioInterface;

public class InventarioModel extends ModeloBase implements InventarioInterface {

	static Inventario mapear(ResultSet rs) throws SQLException {
		Inventario i = new Inventario();
		i.setIdProducto(rs.getInt("id_producto"));
		i.setNombre(rs.getString("nombre"));
		i.setCategoria(rs.getString("categoria"));
		i.setStockActual(rs.getInt("stock_actual"));
		i.setStockMinimo(rs.getInt("stock_minimo"));
		i.setUnidad(rs.getString("unidad"));
		i.setBajo(rs.getBoolean("bajo"));
		return i;
	}

	private static MovimientoInventario mapearMovimiento(ResultSet rs) throws SQLException {
		MovimientoInventario m = new MovimientoInventario();
		m.setId(rs.getInt("id_movimiento"));
		m.setIdProducto(rs.getInt("id_producto"));
		m.setProducto(rs.getString("producto"));
		m.setTipo(rs.getString("tipo"));
		m.setCantidad(rs.getInt("cantidad"));
		m.setStockResultante(rs.getInt("stock_resultante"));
		m.setMotivo(rs.getString("motivo"));
		m.setIdPedido(enteroNulo(rs, "id_pedido"));
		m.setIdUsuario(enteroNulo(rs, "id_usuario"));
		m.setUsuario(rs.getString("usuario"));
		m.setFecha(fechaHora(rs, "fecha"));
		return m;
	}

	@Override
	public List<Inventario> listar(boolean soloBajoMinimo, String buscar) {
		return lista("sp_listar_inventario(?,?)", cs -> {
			cs.setInt(1, soloBajoMinimo ? 1 : 0);
			setTextoNulo(cs, 2, buscar);
		}, InventarioModel::mapear);
	}

	@Override
	public Inventario obtener(int idProducto) {
		return uno("sp_obtener_inventario(?)", cs -> cs.setInt(1, idProducto), InventarioModel::mapear);
	}

	@Override
	public void registrarMovimiento(int idProducto, String tipo, int cantidad, String motivo, int idUsuario) {
		ejecutar("sp_registrar_movimiento(?,?,?,?,?)", cs -> {
			cs.setInt(1, idProducto);
			cs.setString(2, tipo);
			cs.setInt(3, cantidad);
			setTextoNulo(cs, 4, motivo);
			cs.setInt(5, idUsuario);
		});
	}

	@Override
	public void actualizarMinimo(int idProducto, int stockMinimo, String unidad) {
		ejecutar("sp_actualizar_stock_minimo(?,?,?)", cs -> {
			cs.setInt(1, idProducto);
			cs.setInt(2, stockMinimo);
			cs.setString(3, unidad);
		});
	}

	@Override
	public List<MovimientoInventario> movimientos(Integer idProducto, int limite) {
		return lista("sp_listar_movimientos(?,?)", cs -> {
			setEnteroNulo(cs, 1, idProducto);
			cs.setInt(2, limite);
		}, InventarioModel::mapearMovimiento);
	}
}
