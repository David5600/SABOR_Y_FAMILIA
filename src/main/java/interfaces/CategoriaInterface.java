package interfaces;

import java.util.List;

import entidad.Categoria;

public interface CategoriaInterface {

	List<Categoria> listar(boolean soloActivas);

	Categoria obtener(int idCategoria);

	int registrar(Categoria categoria);

	void actualizar(Categoria categoria);

	/** 1 eliminada, 0 no existe, -1 aun tiene platos. */
	int eliminar(int idCategoria);
}
