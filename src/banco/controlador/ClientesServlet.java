package banco.controlador;

import banco.excepciones.BancoException;
import banco.modelo.Cliente;
import banco.modelo.EstadoCliente;
import banco.modelo.Usuario;
import banco.servicio.BancoServicio;
import java.io.IOException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;

/**
 * Servlet para gestión de Clientes (CRUD y búsquedas en entorno Web).
 */
@WebServlet(name = "ClientesServlet", urlPatterns = {"/app/clientes"})
public class ClientesServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final Logger logger = LogManager.getLogger(ClientesServlet.class);
    private BancoServicio bancoServicio;

    @Override
    public void init() throws ServletException {
        super.init();
        this.bancoServicio = new BancoServicio();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String buscar = req.getParameter("buscar");
        try {
            List<Cliente> clientes = (buscar != null && !buscar.trim().isEmpty())
                    ? bancoServicio.buscarClientes(buscar.trim())
                    : bancoServicio.listarClientes();

            req.setAttribute("clientes", clientes);
            req.setAttribute("terminoBusqueda", buscar);
            req.getRequestDispatcher("/WEB-INF/views/clientes.jsp").forward(req, resp);

        } catch (BancoException e) {
            logger.error("Error al listar clientes: {}", e.getMessage(), e);
            req.setAttribute("error", "Error al cargar clientes: " + e.getMessage());
            req.getRequestDispatcher("/WEB-INF/views/clientes.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        String accion = req.getParameter("accion");

        try {
            if ("CREAR".equalsIgnoreCase(accion)) {
                Cliente c = new Cliente();
                c.setCodigoCliente(req.getParameter("codigoCliente"));
                c.setDui(req.getParameter("dui"));
                c.setNombreCompleto(req.getParameter("nombreCompleto"));
                c.setTelefono(req.getParameter("telefono"));
                c.setCorreoElectronico(req.getParameter("correoElectronico"));
                c.setDireccion(req.getParameter("direccion"));
                c.setEstado(EstadoCliente.desdeString(req.getParameter("estado")));

                int id = bancoServicio.registrarCliente(c);
                req.setAttribute("exito", "Cliente registrado exitosamente con código " + c.getCodigoCliente() + " (ID: " + id + ")");

            } else if ("ACTUALIZAR".equalsIgnoreCase(accion)) {
                int id = Integer.parseInt(req.getParameter("idCliente"));
                Cliente c = bancoServicio.buscarClientePorId(id);
                if (c == null) {
                    throw new BancoException("El cliente con ID " + id + " no existe.");
                }

                c.setDui(req.getParameter("dui"));
                c.setNombreCompleto(req.getParameter("nombreCompleto"));
                c.setTelefono(req.getParameter("telefono"));
                c.setCorreoElectronico(req.getParameter("correoElectronico"));
                c.setDireccion(req.getParameter("direccion"));
                c.setEstado(EstadoCliente.desdeString(req.getParameter("estado")));

                bancoServicio.actualizarCliente(c);
                req.setAttribute("exito", "Cliente " + c.getCodigoCliente() + " actualizado correctamente.");

            } else if ("ELIMINAR".equalsIgnoreCase(accion)) {
                int id = Integer.parseInt(req.getParameter("idCliente"));
                bancoServicio.eliminarCliente(id);
                req.setAttribute("exito", "Cliente eliminado / inactivado exitosamente.");
            }

        } catch (BancoException e) {
            logger.warn("Error en operación de cliente: {}", e.getMessage());
            req.setAttribute("error", e.getMessage());
        } catch (Exception e) {
            logger.error("Error inesperado en clientes: {}", e.getMessage(), e);
            req.setAttribute("error", "Error: " + e.getMessage());
        }

        doGet(req, resp);
    }
}
