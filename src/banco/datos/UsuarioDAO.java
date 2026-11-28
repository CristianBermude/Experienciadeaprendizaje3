package banco.datos;

import banco.excepciones.AutenticacionException;
import banco.excepciones.BancoException;
import banco.modelo.Usuario;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;

/**
 * DAO para gestión de credenciales, roles y sesiones de usuarios del sistema bancario.
 * Soporta roles ADMINISTRADOR, CAJERO y CLIENTE.
 */
public class UsuarioDAO {

    private static final Logger logger = LogManager.getLogger(UsuarioDAO.class);

    public Usuario autenticar(String username, String password) throws BancoException {
        if (username == null || username.trim().isEmpty() || password == null) {
            throw new AutenticacionException("Debe ingresar usuario y contraseña.");
        }

        String sql = "SELECT id_usuario, username, password_hash, nombre_completo, rol, id_cliente, estado, fecha_creacion "
                   + "FROM usuarios WHERE username = ?";

        try (Connection conn = ConexionBD.obtenerConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, username.trim());

            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    logger.warn("Intento de inicio de sesión fallido: usuario '{}' no existe.", username);
                    throw new AutenticacionException("Credenciales inválidas. Usuario no encontrado.");
                }

                String passwordHash = rs.getString("password_hash");
                String estado = rs.getString("estado");

                if (!"ACTIVO".equalsIgnoreCase(estado)) {
                    logger.warn("Intento de acceso rechazado: el usuario '{}' está INACTIVO o BLOQUEADO.", username);
                    throw new AutenticacionException("El usuario se encuentra inactivo. Comuníquese con el administrador.");
                }

                // En este alcance académico se valida igualdad directa de texto plano
                if (!password.equals(passwordHash)) {
                    logger.warn("Intento de inicio de sesión fallido: contraseña incorrecta para usuario '{}'.", username);
                    throw new AutenticacionException("Credenciales inválidas. Contraseña incorrecta.");
                }

                Usuario usuario = mapearUsuario(rs);
                logger.info("Autenticación exitosa para usuario '{}' con rol '{}'.", usuario.getUsername(), usuario.getRol());
                return usuario;
            }
        } catch (SQLException e) {
            logger.error("Error al autenticar usuario '{}': {}", username, e.getMessage(), e);
            throw new BancoException("Error en base de datos al autenticar usuario.", e);
        }
    }

    public Usuario buscarPorId(int idUsuario) throws BancoException {
        String sql = "SELECT id_usuario, username, password_hash, nombre_completo, rol, id_cliente, estado, fecha_creacion "
                   + "FROM usuarios WHERE id_usuario = ?";

        try (Connection conn = ConexionBD.obtenerConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, idUsuario);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapearUsuario(rs);
                }
                return null;
            }
        } catch (SQLException e) {
            logger.error("Error al buscar usuario por ID {}: {}", idUsuario, e.getMessage(), e);
            throw new BancoException("Error en base de datos al buscar usuario.", e);
        }
    }

    public Usuario buscarPorUsername(String username) throws BancoException {
        String sql = "SELECT id_usuario, username, password_hash, nombre_completo, rol, id_cliente, estado, fecha_creacion "
                   + "FROM usuarios WHERE username = ?";

        try (Connection conn = ConexionBD.obtenerConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapearUsuario(rs);
                }
                return null;
            }
        } catch (SQLException e) {
            logger.error("Error al buscar usuario por username '{}': {}", username, e.getMessage(), e);
            throw new BancoException("Error en base de datos al buscar usuario.", e);
        }
    }

    public Usuario buscarPorCliente(int idCliente) throws BancoException {
        String sql = "SELECT id_usuario, username, password_hash, nombre_completo, rol, id_cliente, estado, fecha_creacion "
                   + "FROM usuarios WHERE id_cliente = ?";

        try (Connection conn = ConexionBD.obtenerConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, idCliente);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapearUsuario(rs);
                }
                return null;
            }
        } catch (SQLException e) {
            logger.error("Error al buscar usuario por id_cliente {}: {}", idCliente, e.getMessage(), e);
            throw new BancoException("Error en base de datos al buscar usuario de cliente.", e);
        }
    }

    public List<Usuario> listarTodos() throws BancoException {
        List<Usuario> usuarios = new ArrayList<>();
        String sql = "SELECT id_usuario, username, password_hash, nombre_completo, rol, id_cliente, estado, fecha_creacion "
                   + "FROM usuarios ORDER BY id_usuario ASC";

        try (Connection conn = ConexionBD.obtenerConexion();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {

            while (rs.next()) {
                usuarios.add(mapearUsuario(rs));
            }
            return usuarios;
        } catch (SQLException e) {
            logger.error("Error al listar usuarios: {}", e.getMessage(), e);
            throw new BancoException("Error en base de datos al listar usuarios.", e);
        }
    }

    public int crear(Usuario usuario) throws BancoException {
        if (usuario == null) {
            throw new BancoException("El usuario a registrar no puede ser nulo.");
        }

        String sql = "INSERT INTO usuarios (username, password_hash, nombre_completo, rol, id_cliente, estado) "
                   + "VALUES (?, ?, ?, ?, ?, ?)";

        try (Connection conn = ConexionBD.obtenerConexion();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setString(1, usuario.getUsername().trim());
            ps.setString(2, usuario.getPasswordHash());
            ps.setString(3, usuario.getNombreCompleto().trim());
            ps.setString(4, usuario.getRol().name());
            if (usuario.getIdCliente() != null && usuario.getIdCliente() > 0) {
                ps.setInt(5, usuario.getIdCliente());
            } else {
                ps.setNull(5, java.sql.Types.INTEGER);
            }
            ps.setString(6, usuario.isActivo() ? "ACTIVO" : "INACTIVO");

            ps.executeUpdate();

            try (ResultSet rsKeys = ps.getGeneratedKeys()) {
                if (rsKeys.next()) {
                    int id = rsKeys.getInt(1);
                    usuario.setIdUsuario(id);
                    logger.info("Usuario creado con éxito: id={}, username='{}', rol={}", id, usuario.getUsername(), usuario.getRol());
                    return id;
                }
            }
            throw new BancoException("No se obtuvo el identificador generado para el usuario.");
        } catch (SQLException e) {
            logger.error("Error al insertar usuario '{}': {}", usuario.getUsername(), e.getMessage(), e);
            throw new BancoException("Error al registrar usuario: " + e.getMessage(), e);
        }
    }

    public boolean actualizar(Usuario usuario) throws BancoException {
        if (usuario == null || usuario.getIdUsuario() <= 0) {
            throw new BancoException("Usuario inválido para actualizar.");
        }

        String sql = "UPDATE usuarios SET nombre_completo = ?, rol = ?, estado = ?, id_cliente = ? "
                   + "WHERE id_usuario = ?";

        try (Connection conn = ConexionBD.obtenerConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, usuario.getNombreCompleto());
            ps.setString(2, usuario.getRol().name());
            ps.setString(3, usuario.isActivo() ? "ACTIVO" : "INACTIVO");
            if (usuario.getIdCliente() != null && usuario.getIdCliente() > 0) {
                ps.setInt(4, usuario.getIdCliente());
            } else {
                ps.setNull(4, java.sql.Types.INTEGER);
            }
            ps.setInt(5, usuario.getIdUsuario());

            int filas = ps.executeUpdate();
            logger.info("Usuario id={} actualizado. Filas afectadas: {}", usuario.getIdUsuario(), filas);
            return filas > 0;
        } catch (SQLException e) {
            logger.error("Error al actualizar usuario {}: {}", usuario.getIdUsuario(), e.getMessage(), e);
            throw new BancoException("Error al actualizar usuario: " + e.getMessage(), e);
        }
    }

    public boolean cambiarPassword(int idUsuario, String nuevaPassword) throws BancoException {
        if (nuevaPassword == null || nuevaPassword.trim().isEmpty()) {
            throw new BancoException("La nueva contraseña no puede estar vacía.");
        }

        String sql = "UPDATE usuarios SET password_hash = ? WHERE id_usuario = ?";

        try (Connection conn = ConexionBD.obtenerConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, nuevaPassword);
            ps.setInt(2, idUsuario);

            int filas = ps.executeUpdate();
            logger.info("Contraseña actualizada para usuario id={}.", idUsuario);
            return filas > 0;
        } catch (SQLException e) {
            logger.error("Error al cambiar contraseña de usuario {}: {}", idUsuario, e.getMessage(), e);
            throw new BancoException("Error al cambiar contraseña.", e);
        }
    }

    private Usuario mapearUsuario(ResultSet rs) throws SQLException {
        int id = rs.getInt("id_usuario");
        String username = rs.getString("username");
        String pass = rs.getString("password_hash");
        String nombre = rs.getString("nombre_completo");
        Usuario.Rol rol = Usuario.Rol.desdeString(rs.getString("rol"));
        int idCliInt = rs.getInt("id_cliente");
        Integer idCliente = rs.wasNull() ? null : idCliInt;
        boolean activo = "ACTIVO".equalsIgnoreCase(rs.getString("estado"));
        java.sql.Timestamp fecha = rs.getTimestamp("fecha_creacion");

        return new Usuario(id, username, pass, nombre, rol, idCliente, activo, fecha);
    }
}
