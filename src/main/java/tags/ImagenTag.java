package tags;

import java.io.IOException;
import java.net.URI;
import java.util.Arrays;
import java.util.HashSet;
import java.util.Set;
import java.util.regex.Pattern;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.jsp.JspException;
import javax.servlet.jsp.PageContext;
import javax.servlet.jsp.tagext.SimpleTagSupport;

/**
 * &lt;sf:imagen ruta="${p.imagen}" alt="${p.nombre}" clase="card-img"/&gt;
 * Dibuja la foto con la ruta relativa a la raiz web. Si la ruta no es valida o el archivo no existe,
 * js/app.js la cambia por img/placeholder.svg.
 */
public class ImagenTag extends SimpleTagSupport {

	private static final Pattern RUTA_SEGURA = Pattern.compile("^[A-Za-z0-9_./ -]{1,255}$");
	private static final Set<String> HOSTS_IMAGENES_EXTERNAS = new HashSet<String>(Arrays.asList(
			"olenkacooks.com", "www.peru.travel", "img0.didiglobal.com", "jameaperu.com", "tofuu.getjusto.com"));

	private static boolean urlExternaSegura(String valor) {
		try {
			URI uri = new URI(valor);
			return "https".equalsIgnoreCase(uri.getScheme()) && uri.getHost() != null
					&& HOSTS_IMAGENES_EXTERNAS.contains(uri.getHost().toLowerCase());
		} catch (Exception e) {
			return false;
		}
	}

	private String ruta;
	private String alt = "";
	private String clase;
	private boolean eager;

	public void setRuta(String ruta) {
		this.ruta = ruta;
	}

	public void setAlt(String alt) {
		this.alt = alt;
	}

	public void setClase(String clase) {
		this.clase = clase;
	}

	public void setEager(boolean eager) {
		this.eager = eager;
	}

	@Override
	public void doTag() throws JspException, IOException {
		PageContext pc = (PageContext) getJspContext();
		String contexto = ((HttpServletRequest) pc.getRequest()).getContextPath();
		boolean externa = ruta != null && urlExternaSegura(ruta);
		boolean local = ruta != null && RUTA_SEGURA.matcher(ruta).matches() && !ruta.contains("..")
				&& !ruta.startsWith("/");
		String src = externa ? ruta : contexto + "/" + (local ? ruta.replace(" ", "%20") : "img/placeholder.svg");
		StringBuilder sb = new StringBuilder("<img src=\"").append(Escape.html(src)).append("\" alt=\"")
				.append(Escape.html(alt)).append("\"");
		if (clase != null) {
			sb.append(" class=\"").append(Escape.html(clase)).append("\"");
		}
		if (!eager) {
			sb.append(" loading=\"lazy\"");
		}
		sb.append(" data-fallback=\"").append(Escape.html(contexto + "/img/placeholder.svg")).append("\">");
		getJspContext().getOut().write(sb.toString());
	}
}
