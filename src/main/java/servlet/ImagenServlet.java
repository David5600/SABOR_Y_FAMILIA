package servlet;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import util.Archivos;

/** Entrega las fotografias subidas por el administrador (guardadas fuera de la carpeta de Tomcat). */
@WebServlet(name = "ImagenServlet", urlPatterns = { "/media/*" })
public class ImagenServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
		String info = req.getPathInfo();
		Path archivo = (info == null || info.length() < 2) ? null : Archivos.resolver(info.substring(1));
		if (archivo == null || !Files.isRegularFile(archivo)) {
			resp.sendError(HttpServletResponse.SC_NOT_FOUND);
			return;
		}
		resp.setContentType(Archivos.tipoContenido(archivo.getFileName().toString()));
		resp.setContentLengthLong(Files.size(archivo));
		resp.setHeader("Cache-Control", "public, max-age=86400");
		Files.copy(archivo, resp.getOutputStream());
	}
}
