package modelo;

import java.sql.Date;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.List;

import entidad.FilaReporte;
import entidad.Inventario;
import entidad.ResumenDashboard;
import entidad.ResumenReporte;
import interfaces.ReporteInterface;
import util.Formatos;
import util.enums.MetodoPago;
import util.enums.Modalidad;

public class ReporteModel extends ModeloBase implements ReporteInterface {

	private static FilaReporte fila(String etiqueta, long cantidad, java.math.BigDecimal monto) {
		FilaReporte f = new FilaReporte();
		f.setEtiqueta(etiqueta);
		f.setCantidad(cantidad);
		f.setMonto(monto);
		return f;
	}

	private static void rango(java.sql.CallableStatement cs, LocalDate desde, LocalDate hasta) throws SQLException {
		cs.setDate(1, Date.valueOf(desde));
		cs.setDate(2, Date.valueOf(hasta));
	}

	@Override
	public ResumenDashboard dashboard() {
		return uno("sp_dashboard_resumen()", cs -> {
		}, rs -> {
			ResumenDashboard r = new ResumenDashboard();
			r.setTotalUsuarios(rs.getInt("total_usuarios"));
			r.setTotalTrabajadores(rs.getInt("total_trabajadores"));
			r.setPedidosHoy(rs.getInt("pedidos_hoy"));
			r.setPedidosPendientes(rs.getInt("pedidos_pendientes"));
			r.setPedidosEnCurso(rs.getInt("pedidos_en_curso"));
			r.setPedidosCompletados(rs.getInt("pedidos_completados"));
			r.setIngresos(rs.getBigDecimal("ingresos"));
			r.setIngresosHoy(rs.getBigDecimal("ingresos_hoy"));
			r.setProductosDisponibles(rs.getInt("productos_disponibles"));
			r.setProductosPocoStock(rs.getInt("productos_poco_stock"));
			return r;
		});
	}

	@Override
	public List<Inventario> pocoStock(int limite) {
		return lista("sp_listar_poco_stock(?)", cs -> cs.setInt(1, limite), InventarioModel::mapear);
	}

	@Override
	public ResumenReporte resumen(LocalDate desde, LocalDate hasta) {
		return uno("sp_reporte_resumen(?,?)", cs -> rango(cs, desde, hasta), rs -> {
			ResumenReporte r = new ResumenReporte();
			r.setPedidos(rs.getInt("pedidos"));
			r.setVentas(rs.getBigDecimal("ventas"));
			r.setTicketPromedio(rs.getBigDecimal("ticket_promedio"));
			r.setCancelados(rs.getInt("cancelados"));
			r.setEntregados(rs.getInt("entregados"));
			return r;
		});
	}

	@Override
	public List<FilaReporte> ventasDiarias(LocalDate desde, LocalDate hasta) {
		return lista("sp_reporte_ventas_diarias(?,?)", cs -> rango(cs, desde, hasta),
				rs -> fila(Formatos.fecha(rs.getDate("fecha").toLocalDate()), rs.getLong("pedidos"),
						rs.getBigDecimal("ventas")));
	}

	@Override
	public List<FilaReporte> topProductos(LocalDate desde, LocalDate hasta, int limite) {
		return lista("sp_reporte_top_productos(?,?,?)", cs -> {
			rango(cs, desde, hasta);
			cs.setInt(3, limite);
		}, rs -> fila(rs.getString("producto"), rs.getLong("unidades"), rs.getBigDecimal("monto")));
	}

	@Override
	public List<FilaReporte> porModalidad(LocalDate desde, LocalDate hasta) {
		return lista("sp_reporte_por_modalidad(?,?)", cs -> rango(cs, desde, hasta), rs -> {
			Modalidad m = Modalidad.desde(rs.getString("modalidad"));
			return fila(m == null ? rs.getString("modalidad") : m.getEtiqueta(), rs.getLong("pedidos"),
					rs.getBigDecimal("ventas"));
		});
	}

	@Override
	public List<FilaReporte> porMetodoPago(LocalDate desde, LocalDate hasta) {
		return lista("sp_reporte_por_metodo(?,?)", cs -> rango(cs, desde, hasta), rs -> {
			MetodoPago m = MetodoPago.desde(rs.getString("metodo"));
			return fila(m == null ? rs.getString("metodo") : m.getEtiqueta(), rs.getLong("pagos"),
					rs.getBigDecimal("monto"));
		});
	}

	@Override
	public List<FilaReporte> porCategoria(LocalDate desde, LocalDate hasta) {
		return lista("sp_reporte_por_categoria(?,?)", cs -> rango(cs, desde, hasta),
				rs -> fila(rs.getString("categoria"), rs.getLong("unidades"), rs.getBigDecimal("monto")));
	}
}
