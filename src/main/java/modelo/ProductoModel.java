package modelo;

import java.math.BigDecimal;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.List;

import entidad.Producto;
import entidad.ProductoImagen;
import interfaces.ProductoInterface;

public class ProductoModel extends ModeloBase implements ProductoInterface {

	private static Producto mapear(ResultSet rs) throws SQLException {
		Producto p = new Producto();
		p.setId(rs.getInt("id_producto"));
		p.setIdCategoria(rs.getInt("id_categoria"));
		p.setCategoria(rs.getString("categoria"));
		p.setNombre(rs.getString("nombre"));
		p.setDescripcion(rs.getString("descripcion"));
		p.setPrecio(rs.getBigDecimal("precio"));
		p.setImagen(rs.getString("imagen"));
		p.setDisponible(rs.getBoolean("disponible"));
		p.setDestacado(rs.getBoolean("destacado"));
		p.setEstado(rs.getBoolean("estado"));
		p.setStockActual(enteroNulo(rs, "stock_actual"));
		p.setStockMinimo(enteroNulo(rs, "stock_minimo"));
		return p;
	}

	private static ProductoImagen mapearImagen(ResultSet rs) throws SQLException {
		ProductoImagen i = new ProductoImagen();
		i.setId(rs.getInt("id_imagen"));
		i.setIdProducto(rs.getInt("id_producto"));
		i.setRuta(rs.getString("ruta"));
		i.setOrden(rs.getInt("orden"));
		return i;
	}

	@Override
	public List<Producto> buscar(String texto, Integer idCategoria, BigDecimal min, BigDecimal max, String orden) {
		return lista("sp_buscar_productos(?,?,?,?,?)", cs -> {
			setTextoNulo(cs, 1, texto);
			setEnteroNulo(cs, 2, idCategoria);
			if (min == null) {
				cs.setNull(3, Types.DECIMAL);
			} else {
				cs.setBigDecimal(3, min);
			}
			if (max == null) {
				cs.setNull(4, Types.DECIMAL);
			} else {
				cs.setBigDecimal(4, max);
			}
			setTextoNulo(cs, 5, orden);
		}, ProductoModel::mapear);
	}

	@Override
	public List<Producto> destacados(int limite) {
		return lista("sp_listar_destacados(?)", cs -> cs.setInt(1, limite), ProductoModel::mapear);
	}

	@Override
	public List<Producto> listarAdmin(Integer idCategoria, String texto) {
		return lista("sp_listar_productos_admin(?,?)", cs -> {
			setEnteroNulo(cs, 1, idCategoria);
			setTextoNulo(cs, 2, texto);
		}, ProductoModel::mapear);
	}

	@Override
	public Producto obtener(int idProducto) {
		return uno("sp_obtener_producto(?)", cs -> cs.setInt(1, idProducto), ProductoModel::mapear);
	}

	@Override
	public int registrar(Producto p, int stockInicial, int stockMinimo) {
		return ejecutar("sp_registrar_producto(?,?,?,?,?,?,?,?,?,?)", cs -> {
			cs.setInt(1, p.getIdCategoria());
			cs.setString(2, p.getNombre());
			setTextoNulo(cs, 3, p.getDescripcion());
			cs.setBigDecimal(4, p.getPrecio());
			setTextoNulo(cs, 5, p.getImagen());
			cs.setInt(6, p.isDisponible() ? 1 : 0);
			cs.setInt(7, p.isDestacado() ? 1 : 0);
			cs.setInt(8, stockInicial);
			cs.setInt(9, stockMinimo);
			cs.registerOutParameter(10, Types.INTEGER);
		}, cs -> cs.getInt(10));
	}

	@Override
	public void actualizar(Producto p) {
		ejecutar("sp_actualizar_producto(?,?,?,?,?,?,?,?)", cs -> {
			cs.setInt(1, p.getId());
			cs.setInt(2, p.getIdCategoria());
			cs.setString(3, p.getNombre());
			setTextoNulo(cs, 4, p.getDescripcion());
			cs.setBigDecimal(5, p.getPrecio());
			setTextoNulo(cs, 6, p.getImagen());
			cs.setInt(7, p.isDisponible() ? 1 : 0);
			cs.setInt(8, p.isDestacado() ? 1 : 0);
		});
	}

	@Override
	public void cambiarDisponibilidad(int idProducto, boolean disponible) {
		ejecutar("sp_cambiar_disponibilidad(?,?)", cs -> {
			cs.setInt(1, idProducto);
			cs.setInt(2, disponible ? 1 : 0);
		});
	}

	@Override
	public int eliminar(int idProducto) {
		return ejecutar("sp_eliminar_producto(?,?)", cs -> {
			cs.setInt(1, idProducto);
			cs.registerOutParameter(2, Types.INTEGER);
		}, cs -> cs.getInt(2));
	}

	@Override
	public List<ProductoImagen> galeria(int idProducto) {
		return lista("sp_listar_imagenes_producto(?)", cs -> cs.setInt(1, idProducto), ProductoModel::mapearImagen);
	}

	@Override
	public void agregarImagen(int idProducto, String ruta) {
		ejecutar("sp_agregar_imagen_producto(?,?)", cs -> {
			cs.setInt(1, idProducto);
			cs.setString(2, ruta);
		});
	}

	@Override
	public ProductoImagen obtenerImagen(int idImagen) {
		return uno("sp_obtener_imagen_producto(?)", cs -> cs.setInt(1, idImagen), ProductoModel::mapearImagen);
	}

	@Override
	public void eliminarImagen(int idImagen) {
		ejecutar("sp_eliminar_imagen_producto(?)", cs -> cs.setInt(1, idImagen));
	}
}
