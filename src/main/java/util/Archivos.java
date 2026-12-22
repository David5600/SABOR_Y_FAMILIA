package util;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.UUID;
import java.util.regex.Pattern;

import javax.servlet.http.Part;

/**
 * Fotografias subidas por el administrador. Se guardan FUERA de la carpeta de despliegue de Tomcat
 * para que no se pierdan al limpiar el servidor. Solo se aceptan JPG, PNG y WEBP (se comprueba el
 * contenido del archivo, no solo la extension).
 */
public final class Archivos {

	public static final String PREFIJO_WEB = "media/";
	private static final Pattern NOMBRE_SEGURO = Pattern.compile("^[a-f0-9-]{36}\\.(jpg|png|webp)$");

	private Archivos() {
	}

	/** Carpeta de subidas: -Dsf.uploads=RUTA o, por defecto, <carpeta del usuario>/SABOR_FAMILIA_uploads. */
	public static Path directorio() {
		String ruta = System.getProperty("sf.uploads");
		Path dir = (ruta != null && !ruta.isBlank()) ? Paths.get(ruta)
				: Paths.get(System.getProperty("user.home"), "SABOR_FAMILIA_uploads");
		try {
			Files.createDirectories(dir);
		} catch (IOException e) {
			throw new DAOException("No se pudo crear la carpeta de imagenes: " + dir, e);
		}
		return dir;
	}

	/** Guarda la imagen y devuelve su ruta web (media/xxxx.jpg), o null si no se envio archivo. */
	public static String guardarImagen(Part parte) throws IOException {
		if (parte == null || parte.getSize() == 0) {
			return null;
		}
		if (parte.getSize() > Constantes.MAX_BYTES_IMAGEN) {
			throw new NegocioException("La imagen supera los 3 MB permitidos");
		}
		byte[] cabecera = new byte[12];
		int leidos;
		try (InputStream in = parte.getInputStream()) {
			leidos = in.readNBytes(cabecera, 0, cabecera.length);
		}
		String extension = extensionSegunContenido(cabecera, leidos);
		if (extension == null) {
			throw new NegocioException("El archivo no es una imagen válida (usa JPG, PNG o WEBP)");
		}
		String nombre = UUID.randomUUID() + "." + extension;
		try (InputStream in = parte.getInputStream()) {
			Files.copy(in, directorio().resolve(nombre), StandardCopyOption.REPLACE_EXISTING);
		}
		return PREFIJO_WEB + nombre;
	}

	private static String extensionSegunContenido(byte[] b, int n) {
		if (n >= 3 && (b[0] & 0xFF) == 0xFF && (b[1] & 0xFF) == 0xD8 && (b[2] & 0xFF) == 0xFF) {
			return "jpg";
		}
		if (n >= 8 && (b[0] & 0xFF) == 0x89 && b[1] == 'P' && b[2] == 'N' && b[3] == 'G') {
			return "png";
		}
		if (n >= 12 && b[0] == 'R' && b[1] == 'I' && b[2] == 'F' && b[3] == 'F'
				&& b[8] == 'W' && b[9] == 'E' && b[10] == 'B' && b[11] == 'P') {
			return "webp";
		}
		return null;
	}

	/** Borra la imagen solo si fue subida por el administrador (las incluidas en el proyecto no se tocan). */
	public static void eliminar(String rutaWeb) {
		if (rutaWeb == null || !rutaWeb.startsWith(PREFIJO_WEB)) {
			return;
		}
		Path archivo = resolver(rutaWeb.substring(PREFIJO_WEB.length()));
		if (archivo != null) {
			try {
				Files.deleteIfExists(archivo);
			} catch (IOException e) {
				System.err.println("No se pudo borrar la imagen " + archivo + ": " + e.getMessage());
			}
		}
	}

	/** Ruta real de un archivo subido, o null si el nombre no es de los que genera esta clase (evita ../). */
	public static Path resolver(String nombre) {
		if (nombre == null || !NOMBRE_SEGURO.matcher(nombre).matches()) {
			return null;
		}
		return directorio().resolve(nombre);
	}

	public static String tipoContenido(String nombre) {
		if (nombre.endsWith(".png")) {
			return "image/png";
		}
		if (nombre.endsWith(".webp")) {
			return "image/webp";
		}
		return "image/jpeg";
	}
}
