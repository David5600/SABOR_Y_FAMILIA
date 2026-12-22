package listeners;

import java.util.concurrent.atomic.AtomicInteger;

import javax.servlet.ServletContext;
import javax.servlet.annotation.WebListener;
import javax.servlet.http.HttpSessionEvent;
import javax.servlet.http.HttpSessionListener;

import util.Constantes;

/** Lleva la cuenta de sesiones abiertas (se muestra en el panel del administrador). */
@WebListener
public class SesionListener implements HttpSessionListener {

	@Override
	public void sessionCreated(HttpSessionEvent evento) {
		contador(evento).incrementAndGet();
	}

	@Override
	public void sessionDestroyed(HttpSessionEvent evento) {
		contador(evento).updateAndGet(n -> Math.max(0, n - 1));
	}

	private AtomicInteger contador(HttpSessionEvent evento) {
		ServletContext contexto = evento.getSession().getServletContext();
		synchronized (contexto) {
			AtomicInteger c = (AtomicInteger) contexto.getAttribute(Constantes.CONTEXTO_CONECTADOS);
			if (c == null) {
				c = new AtomicInteger(0);
				contexto.setAttribute(Constantes.CONTEXTO_CONECTADOS, c);
			}
			return c;
		}
	}
}
