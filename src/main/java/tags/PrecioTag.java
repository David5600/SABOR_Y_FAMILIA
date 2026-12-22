package tags;

import java.io.IOException;

import javax.servlet.jsp.JspException;
import javax.servlet.jsp.tagext.SimpleTagSupport;

import util.Formatos;

/** &lt;sf:precio valor="${p.precio}"/&gt; escribe "S/ 28.00". */
public class PrecioTag extends SimpleTagSupport {

	private Object valor;

	public void setValor(Object valor) {
		this.valor = valor;
	}

	@Override
	public void doTag() throws JspException, IOException {
		getJspContext().getOut().write(Escape.html(Formatos.dinero(valor)));
	}
}
