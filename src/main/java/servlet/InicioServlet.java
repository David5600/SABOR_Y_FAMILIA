package servlet;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "InicioServlet", urlPatterns = { "/inicio" })
public class InicioServlet extends BaseServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		req.setAttribute("destacados", fabrica.getProducto().destacados(8));
		req.setAttribute("categorias", fabrica.getCategoria().listar(true));
		req.setAttribute("promociones", fabrica.getPromocion().listar(true));
		mostrar(req, resp, "publico/inicio");
	}
}
