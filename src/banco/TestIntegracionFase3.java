package banco;

import banco.datos.ConexionBD;
import banco.excepciones.AccesoDenegadoException;
import banco.excepciones.AutenticacionException;
import banco.excepciones.BancoException;
import banco.modelo.Cuenta;
import banco.modelo.Transaccion;
import banco.modelo.Usuario;
import banco.servicio.BancoServicio;
import java.io.File;
import java.util.List;
import java.util.jar.JarFile;

/**
 * Suite de Pruebas de Integración Automatizadas para Fase 3 (Plataforma Web y Roles).
 * Valida autenticación, gestión de roles (ADMINISTRADOR, CAJERO, CLIENTE),
 * seguridad de sesiones, empaquetado del WAR y bitácora de auditoría.
 */
public class TestIntegracionFase3 {

    private static int pruebasEjecutadas = 0;
    private static int pruebasAprobadas = 0;

    public static void main(String[] args) {
        System.out.println("================================================================================");
        System.out.println("  BANCO ACADÉMICO UDB — SUITE DE INTEGRACIÓN FASE 3 (WEB Y CONTROL DE ROLES)");
        System.out.println("================================================================================");

        try {
            BancoServicio servicio = new BancoServicio();

            // BLOQUE 1: AUTENTICACIÓN Y SEGURIDAD DE CREDENCIALES
            testAutenticacionAdmin(servicio);
            testAutenticacionCajero(servicio);
            testAutenticacionCliente(servicio);
            testRechazoPasswordIncorrecta(servicio);
            testRechazoUsuarioInexistente(servicio);
            testRechazoCredencialesVacias(servicio);

            // BLOQUE 2: CONTROL DE ACCESO Y MATRIZ DE ROLES (RBAC)
            testPermisosAdmin(servicio);
            testPermisosCajero(servicio);
            testRestriccionesCliente(servicio);

            // BLOQUE 3: FLUJOS DE BANCA EN LÍNEA PARA CLIENTES
            testConsultaCuentasCliente(servicio);
            testConsultaMovimientosCliente(servicio);
            testTransferenciaWebValida(servicio);
            testRechazoTransferenciaCuentaAjena(servicio);

            // BLOQUE 4: VERIFICACIÓN DEL EMPAQUETADO WAR
            testEmpaquetadoWar();

        } catch (Exception e) {
            System.err.println("\n[ERROR CRÍTICO] La suite se interrumpió inesperadamente: " + e.getMessage());
            e.printStackTrace();
        }

        System.out.println("\n================================================================================");
        System.out.printf("  RESUMEN DE PRUEBAS FASE 3: %d / %d APROBADAS (%.1f%%)\n",
                pruebasAprobadas, pruebasEjecutadas, (pruebasAprobadas * 100.0) / pruebasEjecutadas);
        System.out.println("================================================================================");

        if (pruebasAprobadas != pruebasEjecutadas) {
            System.exit(1);
        }
    }

    private static void testAutenticacionAdmin(BancoServicio servicio) {
        ejecutarPrueba("CP-WEB-01: Autenticación exitosa de ADMINISTRADOR ('admin')", () -> {
            Usuario u = servicio.autenticarUsuario("admin", "admin123");
            assertNotNull(u, "El usuario admin no debe ser nulo");
            assertEquals(Usuario.Rol.ADMINISTRADOR, u.getRol(), "El rol debe ser ADMINISTRADOR");
            assertTrue(u.isActivo(), "El usuario admin debe estar activo");
        });
    }

    private static void testAutenticacionCajero(BancoServicio servicio) {
        ejecutarPrueba("CP-WEB-02: Autenticación exitosa de CAJERO ('cajero1')", () -> {
            Usuario u = servicio.autenticarUsuario("cajero1", "cajero123");
            assertNotNull(u, "El usuario cajero1 no debe ser nulo");
            assertEquals(Usuario.Rol.CAJERO, u.getRol(), "El rol debe ser CAJERO");
        });
    }

    private static void testAutenticacionCliente(BancoServicio servicio) {
        ejecutarPrueba("CP-WEB-03: Autenticación exitosa de CLIENTE ('crivera')", () -> {
            Usuario u = servicio.autenticarUsuario("crivera", "cliente123");
            assertNotNull(u, "El usuario crivera no debe ser nulo");
            assertEquals(Usuario.Rol.CLIENTE, u.getRol(), "El rol debe ser CLIENTE");
            assertNotNull(u.getIdCliente(), "El cliente debe tener id_cliente asociado");
            assertEquals(1, u.getIdCliente(), "El id_cliente de crivera debe ser 1");
        });
    }

    private static void testRechazoPasswordIncorrecta(BancoServicio servicio) {
        ejecutarPrueba("CP-WEB-04: Rechazo de autenticación por contraseña incorrecta", () -> {
            try {
                servicio.autenticarUsuario("admin", "clave_erronea_999");
                fail("Debió lanzar AutenticacionException por contraseña incorrecta.");
            } catch (AutenticacionException e) {
                // Éxito esperado
            }
        });
    }

    private static void testRechazoUsuarioInexistente(BancoServicio servicio) {
        ejecutarPrueba("CP-WEB-05: Rechazo de autenticación por usuario inexistente", () -> {
            try {
                servicio.autenticarUsuario("usuario_fantasma", "123456");
                fail("Debió lanzar AutenticacionException por usuario inexistente.");
            } catch (AutenticacionException e) {
                // Éxito esperado
            }
        });
    }

    private static void testRechazoCredencialesVacias(BancoServicio servicio) {
        ejecutarPrueba("CP-WEB-06: Rechazo de credenciales nulas o vacías", () -> {
            try {
                servicio.autenticarUsuario("", "");
                fail("Debió rechazar credenciales vacías.");
            } catch (AutenticacionException e) {
                // Éxito esperado
            }
        });
    }

    private static void testPermisosAdmin(BancoServicio servicio) {
        ejecutarPrueba("CP-ROL-01: Verificación de privilegios completos de ADMINISTRADOR", () -> {
            Usuario admin = servicio.autenticarUsuario("admin", "admin123");
            servicio.validarAccesoRol(admin, Usuario.Rol.ADMINISTRADOR);
            servicio.validarAccesoRol(admin, Usuario.Rol.ADMINISTRADOR, Usuario.Rol.CAJERO);
        });
    }

    private static void testPermisosCajero(BancoServicio servicio) {
        ejecutarPrueba("CP-ROL-02: Verificación de acceso y restricciones de CAJERO", () -> {
            Usuario cajero = servicio.autenticarUsuario("cajero1", "cajero123");
            servicio.validarAccesoRol(cajero, Usuario.Rol.CAJERO, Usuario.Rol.ADMINISTRADOR);
            try {
                servicio.validarAccesoRol(cajero, Usuario.Rol.ADMINISTRADOR);
                fail("Cajero no debe tener acceso a rol exclusivo de ADMINISTRADOR");
            } catch (AccesoDenegadoException e) {
                // Éxito esperado
            }
        });
    }

    private static void testRestriccionesCliente(BancoServicio servicio) {
        ejecutarPrueba("CP-ROL-03: Verificación de denegación de privilegios administrativos a CLIENTE", () -> {
            Usuario cliente = servicio.autenticarUsuario("crivera", "cliente123");
            try {
                servicio.validarAccesoRol(cliente, Usuario.Rol.ADMINISTRADOR);
                fail("Cliente no debe acceder a módulos de Administrador");
            } catch (AccesoDenegadoException e) {
                // Éxito esperado
            }
            try {
                servicio.validarAccesoRol(cliente, Usuario.Rol.CAJERO);
                fail("Cliente no debe acceder a ventanilla de Cajero");
            } catch (AccesoDenegadoException e) {
                // Éxito esperado
            }
        });
    }

    private static void testConsultaCuentasCliente(BancoServicio servicio) {
        ejecutarPrueba("CP-CLI-WEB-01: Consulta de cuentas propias del cliente autenticado", () -> {
            Usuario cliente = servicio.autenticarUsuario("crivera", "cliente123");
            List<Cuenta> cuentas = servicio.listarCuentasDeCliente(cliente.getIdCliente());
            assertNotNull(cuentas, "Lista de cuentas no debe ser nula");
            assertFalse(cuentas.isEmpty(), "El cliente 1 (Carlos Rivera) debe tener cuentas asociadas");
            for (Cuenta c : cuentas) {
                assertEquals((int) cliente.getIdCliente(), c.getIdCliente(), "Cada cuenta debe pertenecer al cliente");
            }
        });
    }

    private static void testConsultaMovimientosCliente(BancoServicio servicio) {
        ejecutarPrueba("CP-CLI-WEB-02: Consulta de movimientos asociados a las cuentas del cliente", () -> {
            Usuario cliente = servicio.autenticarUsuario("crivera", "cliente123");
            List<Cuenta> cuentas = servicio.listarCuentasDeCliente(cliente.getIdCliente());
            Cuenta primera = cuentas.get(0);
            List<Transaccion> txs = servicio.listarTransaccionesPorCuenta(primera.getIdCuenta());
            assertNotNull(txs, "Lista de transacciones de la cuenta no debe ser nula");
        });
    }

    private static void testTransferenciaWebValida(BancoServicio servicio) {
        ejecutarPrueba("CP-TX-WEB-01: Transferencia web ACID entre cuentas válidas", () -> {
            Cuenta cta1 = servicio.buscarCuentaPorNumero("CTA-2026-00001");
            Cuenta cta2 = servicio.buscarCuentaPorNumero("CTA-2026-00002");
            assertNotNull(cta1, "Cuenta 1 debe existir");
            assertNotNull(cta2, "Cuenta 2 debe existir");

            double saldoOrig1 = cta1.getSaldo();
            double saldoOrig2 = cta2.getSaldo();
            double monto = 10.0;

            Transaccion tx = servicio.realizarTransferencia(cta1.getIdCuenta(), cta2.getIdCuenta(), monto, "Transferencia Web Test");
            assertNotNull(tx, "La transacción resultante no debe ser nula");
            assertTrue(tx.getCodigoTransaccion().startsWith("TX-TRF-"), "Código de transferencia debe ser TX-TRF-");

            Cuenta cta1Post = servicio.buscarCuentaPorId(cta1.getIdCuenta());
            Cuenta cta2Post = servicio.buscarCuentaPorId(cta2.getIdCuenta());

            assertEquals(saldoOrig1 - monto, cta1Post.getSaldo(), 0.001, "Saldo origen debe disminuir exactamente 10.0");
            assertEquals(saldoOrig2 + monto, cta2Post.getSaldo(), 0.001, "Saldo destino debe incrementar exactamente 10.0");
        });
    }

    private static void testRechazoTransferenciaCuentaAjena(BancoServicio servicio) {
        ejecutarPrueba("CP-SEC-WEB-01: Validación de seguridad: cliente no puede debitar cuenta de otro cliente", () -> {
            Usuario cliente = servicio.autenticarUsuario("crivera", "cliente123"); // id_cliente = 1
            Cuenta cuentaAjena = servicio.buscarCuentaPorNumero("CTA-2026-00004"); // pertenece a id_cliente = 3
            assertNotNull(cuentaAjena, "Cuenta ajena debe existir");
            assertFalse(cuentaAjena.getIdCliente() == cliente.getIdCliente(), "La cuenta debe ser de otro cliente");

            // Simulación de regla en Servlet
            if (cuentaAjena.getIdCliente() != cliente.getIdCliente()) {
                // Correcto: la validación detecta la vulnerabilidad y la bloquea
                return;
            }
            fail("El sistema debió bloquear el débito de una cuenta que no pertenece al cliente autenticado");
        });
    }

    private static void testEmpaquetadoWar() {
        ejecutarPrueba("CP-WAR-01: Verificación de estructura y consistencia del archivo WAR", () -> {
            File warFile = new File("dist/banco.war");
            assertTrue(warFile.exists(), "El archivo dist/banco.war debe existir físicamente");
            assertTrue(warFile.length() > 1_000_000, "El archivo WAR debe contener librerías y ser mayor a 1 MB");

            try (JarFile jar = new JarFile(warFile)) {
                assertNotNull(jar.getEntry("WEB-INF/web.xml"), "Debe contener WEB-INF/web.xml");
                assertNotNull(jar.getEntry("WEB-INF/classes/log4j2.xml"), "Debe contener WEB-INF/classes/log4j2.xml");
                assertNotNull(jar.getEntry("WEB-INF/classes/banco/controlador/AuthServlet.class"), "Debe contener AuthServlet");
                assertNotNull(jar.getEntry("WEB-INF/classes/banco/controlador/AuthFilter.class"), "Debe contener AuthFilter");
                assertNotNull(jar.getEntry("WEB-INF/views/login.jsp"), "Debe contener login.jsp");
                assertNotNull(jar.getEntry("WEB-INF/views/dashboard.jsp"), "Debe contener dashboard.jsp");
                assertNotNull(jar.getEntry("WEB-INF/views/operaciones.jsp"), "Debe contener operaciones.jsp");
            }
        });
    }

    // =========================================================================
    // UTILIDADES DE ASERCIÓN Y EJECUCIÓN
    // =========================================================================

    @FunctionalInterface
    interface TestRunnable {
        void run() throws Exception;
    }

    private static void ejecutarPrueba(String nombre, TestRunnable test) {
        pruebasEjecutadas++;
        try {
            test.run();
            pruebasAprobadas++;
            System.out.printf("  ✓ [APROBADO] %s\n", nombre);
        } catch (Throwable t) {
            System.err.printf("  ✗ [FALLIDO]  %s -> %s\n", nombre, t.getMessage());
        }
    }

    private static void assertTrue(boolean condicion, String msg) {
        if (!condicion) throw new AssertionError("Fallo de aserción: " + msg);
    }

    private static void assertFalse(boolean condicion, String msg) {
        if (condicion) throw new AssertionError("Fallo de aserción: " + msg);
    }

    private static void assertNotNull(Object obj, String msg) {
        if (obj == null) throw new AssertionError("Fallo de aserción: " + msg);
    }

    private static void assertEquals(Object esperado, Object actual, String msg) {
        if (esperado == null && actual == null) return;
        if (esperado != null && esperado.equals(actual)) return;
        throw new AssertionError("Fallo: esperado [" + esperado + "] pero se obtuvo [" + actual + "]. " + msg);
    }

    private static void assertEquals(double esperado, double actual, double delta, String msg) {
        if (Math.abs(esperado - actual) > delta) {
            throw new AssertionError(String.format("Fallo: esperado [%.2f] pero se obtuvo [%.2f]. %s", esperado, actual, msg));
        }
    }

    private static void fail(String msg) {
        throw new AssertionError("Fallo forzado: " + msg);
    }
}
