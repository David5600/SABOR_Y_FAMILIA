package modelo;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.sql.Types;
import java.time.LocalDate;
import java.util.List;

import entidad.Carrito;
import entidad.CarritoItem;
import entidad.DetallePedido;
import entidad.HistorialEstado;
import entidad.Pedido;
import entidad.SolicitudPedido;
import interfaces.PedidoInterface;
import util.Conexion;
import util.NegocioException;
import util.enums.EstadoPedido;
import util.enums.Modalidad;

public class PedidoModel extends ModeloBase implements PedidoInterface {

	/** Columnas de las listas (cliente, trabajador y administrador). */
	private static Pedido mapearResumen(ResultSet rs) throws SQLException {
		Pedido p = new Pedido();
		p.setId(rs.getInt("id_pedido"));
		p.setCodigo(rs.getString("codigo"));
		p.setIdUsuario(rs.getInt("id_usuario"));
		p.setCliente(rs.getString("cliente"));
		p.setTelefonoCliente(rs.getString("telefono_cliente"));
		p.setModalidad(rs.getString("modalidad"));
		p.setEstado(rs.getString("estado"));
		p.setSubtotal(rs.getBigDecimal("subtotal"));
		p.setDescuento(rs.getBigDecimal("descuento"));
		p.setCostoEnvio(rs.getBigDecimal("costo_envio"));
		p.setTotal(rs.getBigDecimal("total"));
		p.setFechaPedido(fechaHora(rs, "fecha_pedido"));
		p.setFechaActualizacion(fechaHora(rs, "fecha_actualizacion"));
		p.setFechaRecojo(fechaHora(rs, "fecha_recojo"));
		p.setNumeroMesa(enteroNulo(rs, "numero_mesa"));
		p.setMetodoPago(rs.getString("metodo_pago"));
		p.setEstadoPago(rs.getString("estado_pago"));
		p.setItems(rs.getInt("items"));
		return p;
	}

	private static Pedido mapearCompleto(ResultSet rs) throws SQLException {
		Pedido p = new Pedido();
		p.setId(rs.getInt("id_pedido"));
		p.setCodigo(rs.getString("codigo"));
		p.setIdUsuario(rs.getInt("id_usuario"));
		p.setNombres(rs.getString("nombres"));
		p.setApellidos(rs.getString("apellidos"));
		p.setCliente(p.getNombres() + " " + p.getApellidos());
		p.setCorreo(rs.getString("correo"));
		p.setTelefonoCliente(rs.getString("telefono_cliente"));
		p.setModalidad(rs.getString("modalidad"));
		p.setEstado(rs.getString("estado"));
		p.setSubtotal(rs.getBigDecimal("subtotal"));
		p.setDescuento(rs.getBigDecimal("descuento"));
		p.setCostoEnvio(rs.getBigDecimal("costo_envio"));
		p.setTotal(rs.getBigDecimal("total"));
		p.setIdPromocion(enteroNulo(rs, "id_promocion"));
		p.setCodigoCupon(rs.getString("codigo_cupon"));
		p.setIdMesa(enteroNulo(rs, "id_mesa"));
		p.setNumeroMesa(enteroNulo(rs, "numero_mesa"));
		p.setCapacidadMesa(enteroNulo(rs, "capacidad_mesa"));
		p.setFechaRecojo(fechaHora(rs, "fecha_recojo"));
		p.setObservaciones(rs.getString("observaciones"));
		p.setFechaPedido(fechaHora(rs, "fecha_pedido"));
		p.setFechaActualizacion(fechaHora(rs, "fecha_actualizacion"));
		p.setIdPago(enteroNulo(rs, "id_pago"));
		p.setMetodoPago(rs.getString("metodo_pago"));
		p.setEstadoPago(rs.getString("estado_pago"));
		p.setCodigoOperacion(rs.getString("codigo_operacion"));
		p.setReferenciaPago(rs.getString("referencia_pago"));
		p.setFechaPago(fechaHora(rs, "fecha_pago"));
		p.setIdZona(enteroNulo(rs, "id_zona"));
		p.setZona(rs.getString("zona"));
		p.setDireccion(rs.getString("direccion"));
		p.setReferenciaEntrega(rs.getString("referencia_entrega"));
		p.setTelefonoEntrega(rs.getString("telefono_entrega"));
		p.setFechaSalida(fechaHora(rs, "fecha_salida"));
		p.setFechaEntrega(fechaHora(rs, "fecha_entrega"));
		p.setTiempoEstimadoMin(enteroNulo(rs, "tiempo_estimado_min"));
		return p;
	}

	private static DetallePedido mapearDetalle(ResultSet rs) throws SQLException {
		DetallePedido d = new DetallePedido();
		d.setId(rs.getInt("id_detalle"));
		d.setIdPedido(rs.getInt("id_pedido"));
		d.setIdProducto(rs.getInt("id_producto"));
		d.setNombreProducto(rs.getString("nombre_producto"));
		d.setPrecioUnitario(rs.getBigDecimal("precio_unitario"));
		d.setCantidad(rs.getInt("cantidad"));
		d.setSubtotal(rs.getBigDecimal("subtotal"));
		d.setImagen(rs.getString("imagen"));
		return d;
	}

	private static HistorialEstado mapearHistorial(ResultSet rs) throws SQLException {
		HistorialEstado h = new HistorialEstado();
		h.setId(rs.getInt("id_historial"));
		h.setIdPedido(rs.getInt("id_pedido"));
		h.setEstado(rs.getString("estado"));
		h.setComentario(rs.getString("comentario"));
		h.setFecha(fechaHora(rs, "fecha"));
		h.setUsuario(rs.getString("usuario"));
		return h;
	}

	@Override
	public Pedido registrar(SolicitudPedido s, Carrito carrito) {
		if (carrito == null || carrito.isVacio()) {
			throw new NegocioException("Tu carrito está vacío");
		}
		try (Connection cn = Conexion.getConnection()) {
			cn.setAutoCommit(false);
			try {
				Pedido pedido = new Pedido();

				ejecutar(cn, "sp_crear_pedido(?,?,?,?,?,?,?)", cs -> {
					cs.setInt(1, s.getIdUsuario());
					cs.setString(2, s.getModalidad());
					setEnteroNulo(cs, 3, s.getIdMesa());
					if (s.getFechaRecojo() == null) {
						cs.setNull(4, Types.TIMESTAMP);
					} else {
						cs.setTimestamp(4, Timestamp.valueOf(s.getFechaRecojo()));
					}
					setTextoNulo(cs, 5, s.getObservaciones());
					cs.registerOutParameter(6, Types.INTEGER);
					cs.registerOutParameter(7, Types.VARCHAR);
				}, cs -> {
					pedido.setId(cs.getInt(6));
					pedido.setCodigo(cs.getString(7));
					return null;
				});

				for (CarritoItem item : carrito.getItems()) {
					ejecutar(cn, "sp_agregar_detalle_pedido(?,?,?)", cs -> {
						cs.setInt(1, pedido.getId());
						cs.setInt(2, item.getIdProducto());
						cs.setInt(3, item.getCantidad());
					});
				}

				if (Modalidad.DELIVERY.name().equals(s.getModalidad())) {
					ejecutar(cn, "sp_registrar_delivery(?,?,?,?,?)", cs -> {
						cs.setInt(1, pedido.getId());
						cs.setInt(2, s.getIdZona());
						cs.setString(3, s.getDireccion());
						setTextoNulo(cs, 4, s.getReferenciaEntrega());
						cs.setString(5, s.getTelefonoEntrega());
					});
				}

				ejecutar(cn, "sp_recalcular_total(?)", cs -> cs.setInt(1, pedido.getId()));

				if (s.getCodigoCupon() != null && !s.getCodigoCupon().isEmpty()) {
					ejecutar(cn, "sp_aplicar_cupon(?,?)", cs -> {
						cs.setInt(1, pedido.getId());
						cs.setString(2, s.getCodigoCupon());
					});
				}

				ejecutar(cn, "sp_registrar_pago(?,?,?,?,?)", cs -> {
					cs.setInt(1, pedido.getId());
					cs.setString(2, s.getMetodoPago());
					setTextoNulo(cs, 3, s.getReferenciaPago());
					cs.registerOutParameter(4, Types.VARCHAR);
					cs.registerOutParameter(5, Types.VARCHAR);
				}, cs -> {
					pedido.setCodigoOperacion(cs.getString(4));
					pedido.setEstadoPago(cs.getString(5));
					return null;
				});

				cn.commit();
				return pedido;
			} catch (RuntimeException e) {
				cn.rollback();
				throw e;
			}
		} catch (SQLException e) {
			throw traducir("registrar pedido", e);
		}
	}

	@Override
	public List<Pedido> listarPorUsuario(int idUsuario) {
		return lista("sp_listar_pedidos_usuario(?)", cs -> cs.setInt(1, idUsuario), PedidoModel::mapearResumen);
	}

	@Override
	public List<Pedido> listar(String grupo, String estado, String modalidad, LocalDate desde, LocalDate hasta,
			String buscar) {
		return lista("sp_listar_pedidos(?,?,?,?,?,?)", cs -> {
			setTextoNulo(cs, 1, grupo);
			setTextoNulo(cs, 2, estado);
			setTextoNulo(cs, 3, modalidad);
			setFechaNula(cs, 4, desde);
			setFechaNula(cs, 5, hasta);
			setTextoNulo(cs, 6, buscar);
		}, PedidoModel::mapearResumen);
	}

	@Override
	public Pedido obtener(int idPedido) {
		Pedido p = uno("sp_obtener_pedido(?)", cs -> cs.setInt(1, idPedido), PedidoModel::mapearCompleto);
		if (p == null) {
			return null;
		}
		p.setDetalle(lista("sp_listar_detalle_pedido(?)", cs -> cs.setInt(1, idPedido), PedidoModel::mapearDetalle));
		p.setHistorial(
				lista("sp_listar_historial_pedido(?)", cs -> cs.setInt(1, idPedido), PedidoModel::mapearHistorial));
		int items = 0;
		for (DetallePedido d : p.getDetalle()) {
			items += d.getCantidad();
		}
		p.setItems(items);
		return p;
	}

	@Override
	public void cambiarEstado(int idPedido, EstadoPedido nuevo, int idUsuario, String comentario) {
		Pedido actual = obtener(idPedido);
		if (actual == null) {
			throw new NegocioException("El pedido no existe");
		}
		if (!actual.getSiguientesEstados().contains(nuevo)) {
			throw new NegocioException("Un pedido " + actual.getEstadoEnum().getEtiqueta().toLowerCase()
					+ " no puede pasar a \"" + nuevo.getEtiqueta() + "\"");
		}
		ejecutar("sp_cambiar_estado_pedido(?,?,?,?)", cs -> {
			cs.setInt(1, idPedido);
			cs.setString(2, nuevo.name());
			cs.setInt(3, idUsuario);
			setTextoNulo(cs, 4, comentario);
		});
	}
}
