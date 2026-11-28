package banco.controlador;

import banco.modelo.Usuario;
import java.io.IOException;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;

/**
 * Filtro de seguridad que intercepta las peticiones a rutas protegidas (/app/*).
 * Verifica que el usuario haya iniciado sesión y cuente con los roles autorizados.
 */
@WebFilter(filterName = "AuthFilter", urlPatterns = {"/app/*"})
public class AuthFilter implements Filter {

    private static final Logger logger = LogManager.getLogger(AuthFilter.class);

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {}

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;
        HttpSession session = req.getSession(false);

        Usuario usuario = (session != null) ? (Usuario) session.getAttribute("usuarioLogueado") : null;
        String path = req.getRequestURI();

        // 1. Verificación de sesión activa
        if (usuario == null) {
            logger.warn("Intento de acceso no autenticado a ruta protegida: {}", path);
            resp.sendRedirect(req.getContextPath() + "/login?error=sesion_requerida");
            return;
        }

        // 2. Control de acceso granular según Rol
        Usuario.Rol rol = usuario.getRol();

        // Rutas exclusivas para ADMINISTRADOR
        if (path.contains("/app/logs") || path.contains("/app/usuarios")) {
            if (rol != Usuario.Rol.ADMINISTRADOR) {
                logger.warn("Acceso denegado a usuario '{}' (Rol: {}) para ruta administrativa: {}", usuario.getUsername(), rol, path);
                resp.sendRedirect(req.getContextPath() + "/app/dashboard?error=acceso_denegado");
                return;
            }
        }

        // Rutas para ADMINISTRADOR y CAJERO (Gestión de clientes y reportes globales)
        if (path.contains("/app/clientes") || path.contains("/app/reportes")) {
            if (rol != Usuario.Rol.ADMINISTRADOR && rol != Usuario.Rol.CAJERO) {
                logger.warn("Acceso denegado a usuario '{}' (Rol: {}) para gestión bancaria: {}", usuario.getUsername(), rol, path);
                resp.sendRedirect(req.getContextPath() + "/app/dashboard?error=acceso_denegado");
                return;
            }
        }

        // Usuario autenticado y con rol permitido: continuar cadena
        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {}
}
