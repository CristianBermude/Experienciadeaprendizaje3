package banco.controlador;

import banco.excepciones.BancoException;
import banco.modelo.Cliente;
import banco.modelo.Cuenta;
import banco.modelo.CuentaAhorro;
import banco.modelo.CuentaCorriente;
import banco.modelo.EstadoCuenta;
import banco.servicio.BancoServicio;
import java.io.IOException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;

/**
 * Servlet para gestión de Cuentas Bancarias:
 * Apertura de Cuentas de Ahorro y Corrientes, y administración de estados.
 */
@WebServlet(name = "CuentasServlet", urlPatterns = {"/app/cuentas"})
public class CuentasServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final Logger logger = LogManager.getLogger(CuentasServlet.class);
    private BancoServicio bancoServicio;

    @Override
    public void init() throws ServletException {
        super.init();
        this.bancoServicio = new BancoServicio();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        try {
            List<Cuenta> cuentas = bancoServicio.listarCuentas();
            List<Cliente> clientes = bancoServicio.listarClientes();

            req.setAttribute("cuentas", cuentas);
            req.setAttribute("clientes", clientes);
            req.getRequestDispatcher("/WEB-INF/views/cuentas.jsp").forward(req, resp);

        } catch (BancoException e) {
            logger.error("Error al cargar cuentas bancarias: {}", e.getMessage(), e);
            req.setAttribute("error", "Error al cargar cuentas: " + e.getMessage());
            req.getRequestDispatcher("/WEB-INF/views/cuentas.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        String accion = req.getParameter("accion");

        try {
            if ("APERTURAR".equalsIgnoreCase(accion)) {
                String numeroCuenta = req.getParameter("numeroCuenta");
                int idCliente = Integer.parseInt(req.getParameter("idCliente"));
                String tipo = req.getParameter("tipoCuenta");
                double saldoInicial = Double.parseDouble(req.getParameter("saldoInicial").replace(",", "."));

                Cuenta nuevaCuenta;
                if ("AHORRO".equalsIgnoreCase(tipo)) {
                    nuevaCuenta = new CuentaAhorro(0, numeroCuenta, idCliente, saldoInicial, EstadoCuenta.ACTIVA, null);
                } else {
                    nuevaCuenta = new CuentaCorriente(0, numeroCuenta, idCliente, saldoInicial, EstadoCuenta.ACTIVA, null);
                }

                int id = bancoServicio.aperturarCuenta(nuevaCuenta);
                req.setAttribute("exito", "Cuenta bancaria " + nuevaCuenta.getNumeroCuenta() + " aperturada con éxito (ID: " + id + ")");

            } else if ("CAMBIAR_ESTADO".equalsIgnoreCase(accion)) {
                int idCuenta = Integer.parseInt(req.getParameter("idCuenta"));
                EstadoCuenta nuevoEstado = EstadoCuenta.desdeString(req.getParameter("nuevoEstado"));
                bancoServicio.cambiarEstadoCuenta(idCuenta, nuevoEstado);
                req.setAttribute("exito", "Estado de la cuenta actualizado a " + nuevoEstado + ".");
            }

        } catch (BancoException e) {
            logger.warn("Error en operación de cuentas: {}", e.getMessage());
            req.setAttribute("error", e.getMessage());
        } catch (Exception e) {
            logger.error("Error inesperado en cuentas: {}", e.getMessage(), e);
            req.setAttribute("error", "Error: " + e.getMessage());
        }

        doGet(req, resp);
    }
}
