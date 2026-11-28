<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="banco.modelo.Usuario" %>
<%@ page import="banco.modelo.Cliente" %>
<%@ page import="banco.modelo.EstadoCliente" %>
<%@ page import="java.util.List" %>
<%
    request.setAttribute("activePage", "clientes");
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogueado");
    String cp = request.getContextPath();
    String exito = (String) request.getAttribute("exito");
    String error = (String) request.getAttribute("error");
    List<Cliente> clientes = (List<Cliente>) request.getAttribute("clientes");
    String termino = (String) request.getAttribute("terminoBusqueda");
    if (termino == null) termino = "";
%>
<jsp:include page="layout/header.jsp">
    <jsp:param name="title" value="Gestión de Clientes — Banco Académico UDB"/>
</jsp:include>

<div class="row mb-4 align-items-center">
    <div class="col-md-7">
        <h2 class="fw-bold text-dark mb-1">Gestión de Clientes</h2>
        <p class="text-muted mb-0">Administración de clientes bancarios con validación de DUI salvadoreño.</p>
    </div>
    <div class="col-md-5 text-md-end mt-3 mt-md-0">
        <button type="button" class="btn btn-primary fw-semibold shadow-sm" data-bs-toggle="modal" data-bs-target="#modalNuevoCliente">
            <i class="bi bi-person-plus-fill me-1"></i> Registrar Cliente
        </button>
    </div>
</div>

<% if (exito != null) { %>
<div class="alert alert-success alert-dismissible fade show" role="alert">
    <i class="bi bi-check-circle-fill me-2"></i><%= exito %>
    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
</div>
<% } %>

<% if (error != null) { %>
<div class="alert alert-danger alert-dismissible fade show" role="alert">
    <i class="bi bi-exclamation-triangle-fill me-2"></i><%= error %>
    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
</div>
<% } %>

<!-- BARRA DE BÚSQUEDA -->
<div class="card stat-card shadow-sm mb-4">
    <div class="card-body p-3">
        <form action="<%= cp %>/app/clientes" method="get" class="row g-2">
            <div class="col-md-10">
                <div class="input-group">
                    <span class="input-group-text bg-light"><i class="bi bi-search"></i></span>
                    <input type="text" name="buscar" class="form-control" placeholder="Buscar cliente por código, DUI o nombre completo..." value="<%= termino %>">
                </div>
            </div>
            <div class="col-md-2 d-flex gap-2">
                <button type="submit" class="btn btn-primary w-100">Buscar</button>
                <% if (!termino.isEmpty()) { %>
                <a href="<%= cp %>/app/clientes" class="btn btn-outline-secondary" title="Limpiar"><i class="bi bi-x-lg"></i></a>
                <% } %>
            </div>
        </form>
    </div>
</div>

<!-- TABLA DE CLIENTES -->
<div class="card stat-card shadow-sm mb-4">
    <div class="card-header bg-white py-3 d-flex justify-content-between align-items-center">
        <h5 class="fw-bold mb-0 text-dark"><i class="bi bi-people text-primary me-2"></i>Clientes Registrados</h5>
        <span class="badge bg-secondary"><%= clientes != null ? clientes.size() : 0 %> registros</span>
    </div>
    <div class="card-body p-0">
        <div class="table-responsive">
            <table class="table table-hover align-middle mb-0">
                <thead class="table-light small">
                    <tr>
                        <th>Código</th>
                        <th>DUI</th>
                        <th>Nombre Completo</th>
                        <th>Teléfono</th>
                        <th>Correo</th>
                        <th>Estado</th>
                        <th class="text-end">Acciones</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (clientes != null && !clientes.isEmpty()) { 
                        for (Cliente c : clientes) { %>
                    <tr>
                        <td class="fw-bold text-primary"><%= c.getCodigoCliente() %></td>
                        <td class="font-monospace small"><%= c.getDui() %></td>
                        <td class="fw-semibold"><%= c.getNombreCompleto() %></td>
                        <td><%= c.getTelefono() %></td>
                        <td class="small text-muted"><%= c.getCorreoElectronico() %></td>
                        <td>
                            <% if (c.isActivo()) { %>
                            <span class="badge badge-estado-activa">ACTIVO</span>
                            <% } else if (c.isBloqueado()) { %>
                            <span class="badge badge-estado-bloqueada">BLOQUEADO</span>
                            <% } else { %>
                            <span class="badge bg-secondary">INACTIVO</span>
                            <% } %>
                        </td>
                        <td class="text-end">
                            <button type="button" class="btn btn-sm btn-outline-primary me-1" 
                                    onclick="editarCliente(<%= c.getId() %>, '<%= c.getCodigoCliente() %>', '<%= c.getDui() %>', '<%= c.getNombreCompleto().replace("'", "\\'") %>', '<%= c.getTelefono() %>', '<%= c.getCorreoElectronico() %>', '<%= c.getDireccion().replace("'", "\\'") %>', '<%= c.getEstado() %>')">
                                <i class="bi bi-pencil-square"></i>
                            </button>
                            <% if (usuario.getRol() == Usuario.Rol.ADMINISTRADOR) { %>
                            <form action="<%= cp %>/app/clientes" method="post" class="d-inline" onsubmit="return confirm('¿Seguro que desea inactivar este cliente?');">
                                <input type="hidden" name="accion" value="ELIMINAR">
                                <input type="hidden" name="idCliente" value="<%= c.getId() %>">
                                <button type="submit" class="btn btn-sm btn-outline-danger" title="Inactivar cliente">
                                    <i class="bi bi-trash"></i>
                                </button>
                            </form>
                            <% } %>
                        </td>
                    </tr>
                    <% } } else { %>
                    <tr><td colspan="7" class="text-center text-muted py-4">No se encontraron clientes.</td></tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>
</div>

<!-- MODAL REGISTRAR CLIENTE -->
<div class="modal fade" id="modalNuevoCliente" tabindex="-1">
    <div class="modal-dialog modal-lg">
        <div class="modal-content">
            <form action="<%= cp %>/app/clientes" method="post">
                <input type="hidden" name="accion" value="CREAR">
                <div class="modal-header">
                    <h5 class="modal-title fw-bold"><i class="bi bi-person-plus text-primary me-2"></i>Registrar Nuevo Cliente</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body row g-3">
                    <div class="col-md-4">
                        <label class="form-label small fw-semibold">Código Cliente</label>
                        <input type="text" name="codigoCliente" class="form-control" placeholder="CLI-006" required>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label small fw-semibold">DUI Salvadoreño (con guion)</label>
                        <input type="text" name="dui" class="form-control" placeholder="01234567-8" pattern="[0-9]{8}-[0-9]{1}" title="Formato requerido: 12345678-9" required>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label small fw-semibold">Estado</label>
                        <select name="estado" class="form-select">
                            <option value="ACTIVO" selected>ACTIVO</option>
                            <option value="BLOQUEADO">BLOQUEADO</option>
                            <option value="INACTIVO">INACTIVO</option>
                        </select>
                    </div>
                    <div class="col-md-12">
                        <label class="form-label small fw-semibold">Nombre Completo</label>
                        <input type="text" name="nombreCompleto" class="form-control" placeholder="Nombre y Apellidos" required>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label small fw-semibold">Teléfono</label>
                        <input type="text" name="telefono" class="form-control" placeholder="7890-1234" required>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label small fw-semibold">Correo Electrónico</label>
                        <input type="email" name="correoElectronico" class="form-control" placeholder="cliente@ejemplo.com" required>
                    </div>
                    <div class="col-md-12">
                        <label class="form-label small fw-semibold">Dirección Residencial</label>
                        <textarea name="direccion" class="form-control" rows="2" placeholder="Dirección completa..." required></textarea>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancelar</button>
                    <button type="submit" class="btn btn-primary fw-semibold"><i class="bi bi-save me-1"></i> Guardar Cliente</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- MODAL EDITAR CLIENTE -->
<div class="modal fade" id="modalEditarCliente" tabindex="-1">
    <div class="modal-dialog modal-lg">
        <div class="modal-content">
            <form action="<%= cp %>/app/clientes" method="post">
                <input type="hidden" name="accion" value="ACTUALIZAR">
                <input type="hidden" name="idCliente" id="editIdCliente">
                <div class="modal-header">
                    <h5 class="modal-title fw-bold"><i class="bi bi-pencil-square text-primary me-2"></i>Actualizar Cliente: <span id="editCodigoClienteSpan"></span></h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body row g-3">
                    <div class="col-md-6">
                        <label class="form-label small fw-semibold">DUI</label>
                        <input type="text" name="dui" id="editDui" class="form-control" required>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label small fw-semibold">Estado</label>
                        <select name="estado" id="editEstado" class="form-select">
                            <option value="ACTIVO">ACTIVO</option>
                            <option value="BLOQUEADO">BLOQUEADO</option>
                            <option value="INACTIVO">INACTIVO</option>
                        </select>
                    </div>
                    <div class="col-md-12">
                        <label class="form-label small fw-semibold">Nombre Completo</label>
                        <input type="text" name="nombreCompleto" id="editNombre" class="form-control" required>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label small fw-semibold">Teléfono</label>
                        <input type="text" name="telefono" id="editTelefono" class="form-control" required>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label small fw-semibold">Correo Electrónico</label>
                        <input type="email" name="correoElectronico" id="editCorreo" class="form-control" required>
                    </div>
                    <div class="col-md-12">
                        <label class="form-label small fw-semibold">Dirección</label>
                        <textarea name="direccion" id="editDireccion" class="form-control" rows="2" required></textarea>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancelar</button>
                    <button type="submit" class="btn btn-primary fw-semibold"><i class="bi bi-check-lg me-1"></i> Actualizar Cambios</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
function editarCliente(id, codigo, dui, nombre, telefono, correo, direccion, estado) {
    document.getElementById('editIdCliente').value = id;
    document.getElementById('editCodigoClienteSpan').innerText = codigo;
    document.getElementById('editDui').value = dui;
    document.getElementById('editNombre').value = nombre;
    document.getElementById('editTelefono').value = telefono;
    document.getElementById('editCorreo').value = correo;
    document.getElementById('editDireccion').value = direccion;
    document.getElementById('editEstado').value = estado;
    new bootstrap.Modal(document.getElementById('modalEditarCliente')).show();
}
</script>

<jsp:include page="layout/footer.jsp"/>
