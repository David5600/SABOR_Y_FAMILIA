package interfaces;

import java.math.BigDecimal;
import java.util.List;

import entidad.Producto;
import entidad.ProductoImagen;

public interface ProductoInterface {

	/** Carta publica con filtros (cualquier filtro puede ir null). orden: PRECIO_ASC, PRECIO_DESC o NOMBRE. */
	List<Producto> buscar(String texto, Integer idCategoria, BigDecimal precioMin, BigDecimal precioMax, String orden);

	List<Producto> destacados(int limite);

	List<Producto> listarAdmin(Integer idCategoria, String texto);

	Producto obtener(int idProducto);

	int registrar(Producto producto, int stockInicial, int stockMinimo);

	/** Si producto.getImagen() es null se conserva la foto actual. */
	void actualizar(Producto producto);

	void cambiarDisponibilidad(int idProducto, boolean disponible);

	/** 1 eliminado, 2 retirado de la carta (ya tenia ventas), 0 no existe. */
	int eliminar(int idProducto);

	List<ProductoImagen> galeria(int idProducto);

	void agregarImagen(int idProducto, String ruta);

	ProductoImagen obtenerImagen(int idImagen);

	void eliminarImagen(int idImagen);
}
