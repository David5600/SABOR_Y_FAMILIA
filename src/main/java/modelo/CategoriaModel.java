package modelo;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.List;

import entidad.Categoria;
import interfaces.CategoriaInterface;

public class CategoriaModel extends ModeloBase implements CategoriaInterface {

	private static Categoria mapear(ResultSet rs) throws SQLException {
		Categoria c = new Categoria();
		c.setId(rs.getInt("id_categoria"));
		c.setNombre(rs.getString("nombre"));
		c.setDescripcion(rs.getString("descripcion"));
		c.setImagen(rs.getString("imagen"));
		c.setOrden(rs.getInt("orden"));
		c.setEstado(rs.getBoolean("estado"));
		c.setTotalPlatos(rs.getInt("total_platos"));
		return c;
	}

	@Override
	public List<Categoria> listar(boolean soloActivas) {
		return lista("sp_listar_categorias(?)", cs -> cs.setInt(1, soloActivas ? 1 : 0), CategoriaModel::mapear);
	}

	@Override
	public Categoria obtener(int idCategoria) {
		return uno("sp_obtener_categoria(?)", cs -> cs.setInt(1, idCategoria), CategoriaModel::mapear);
	}

	@Override
	public int registrar(Categoria c) {
		return ejecutar("sp_registrar_categoria(?,?,?,?,?)", cs -> {
			cs.setString(1, c.getNombre());
			setTextoNulo(cs, 2, c.getDescripcion());
			setTextoNulo(cs, 3, c.getImagen());
			cs.setInt(4, c.getOrden());
			cs.registerOutParameter(5, Types.INTEGER);
		}, cs -> cs.getInt(5));
	}

	@Override
	public void actualizar(Categoria c) {
		ejecutar("sp_actualizar_categoria(?,?,?,?,?,?)", cs -> {
			cs.setInt(1, c.getId());
			cs.setString(2, c.getNombre());
			setTextoNulo(cs, 3, c.getDescripcion());
			setTextoNulo(cs, 4, c.getImagen());
			cs.setInt(5, c.getOrden());
			cs.setInt(6, c.isEstado() ? 1 : 0);
		});
	}

	@Override
	public int eliminar(int idCategoria) {
		return ejecutar("sp_eliminar_categoria(?,?)", cs -> {
			cs.setInt(1, idCategoria);
			cs.registerOutParameter(2, Types.INTEGER);
		}, cs -> cs.getInt(2));
	}
}
