package interfaces;

import java.time.LocalDate;
import java.util.List;

import entidad.Carrito;
import entidad.Pedido;
import entidad.SolicitudPedido;
import util.enums.EstadoPedido;

public interface PedidoInterface {

	/**
	 * Registra pedido, detalle, delivery, cupon y pago en UNA transaccion.
	 * Devuelve el pedido creado (id y codigo). Lanza NegocioException si algo no se puede cumplir.
	 */
	Pedido registrar(SolicitudPedido solicitud, Carrito carrito);

	List<Pedido> listarPorUsuario(int idUsuario);

	/** grupo: POR_ATENDER, EN_CURSO, FINALIZADOS o null (todos). Los demas filtros pueden ir null. */
	List<Pedido> listar(String grupo, String estado, String modalidad, LocalDate desde, LocalDate hasta, String buscar);

	/** Pedido completo: cabecera, pago, delivery, lineas e historial. */
	Pedido obtener(int idPedido);

	void cambiarEstado(int idPedido, EstadoPedido nuevo, int idUsuario, String comentario);
}
