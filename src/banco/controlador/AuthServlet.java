package banco.controlador;

import banco.excepciones.AutenticacionException;
import banco.excepciones.BancoException;
import banco.modelo.Usuario;
import banco.servicio.BancoServicio;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;

/**
 * Servlet de autenticación: gestiona el inicio y cierre de sesión de usuarios.
 */
@WebServlet(name = "AuthServlet", urlPatterns = {"/login", "/logout"})
public class AuthServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final Logger logger = LogManager.getLogger(AuthServlet.class);
    private BancoServicio bancoServicio;

    @Override
    public void init() throws ServletException {
        super.init();
        this.bancoServicio = new BancoServicio();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String path = req.getServletPath();

        if ("/logout".equals(path)) {
            HttpSession session = req.getSession(false);
            if (session != null) {
                Usuario u = (Usuario) session.getAttribute("usuarioLogueado");
                if (u != null) {
                    logger.info("Cierre de sesión de usuario '{}'.", u.getUsername());
                }
                session.invalidate();
            }
            resp.sendRedirect(req.getContextPath() + "/login?msg=sesion_cerrada");
            return;
        }

        // Si ya está autenticado, redirigir al Dashboard
        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute("usuarioLogueado") != null) {
            resp.sendRedirect(req.getContextPath() + "/app/dashboard");
            return;
        }

        req.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        String username = req.getParameter("username");
        String pass = req.getParameter("password");

        try {
            Usuario usuario = bancoServicio.autenticarUsuario(username, pass);

            HttpSession session = req.getSession(true);
            session.setAttribute("usuarioLogueado", usuario);
            session.setMaxInactiveInterval(30 * 60); // 30 minutos

            logger.info("Inicio de sesión exitoso en plataforma web: usuario='{}', rol={}.", usuario.getUsername(), usuario.getRol());
            resp.sendRedirect(req.getContextPath() + "/app/dashboard");

        } catch (AutenticacionException e) {
            logger.warn("Error de autenticación web para '{}': {}", username, e.getMessage());
            req.setAttribute("error", e.getMessage());
            req.setAttribute("usernameAnterior", username);
            req.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(req, resp);
        } catch (BancoException e) {
            logger.error("Error general en proceso de autenticación: {}", e.getMessage(), e);
            req.setAttribute("error", "Error interno al procesar el inicio de sesión. Verifique la base de datos.");
            req.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(req, resp);
        }
    }
}
