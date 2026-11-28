<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="banco.modelo.Usuario" %>
<%@ page import="banco.modelo.Cuenta" %>
<%@ page import="banco.modelo.Cliente" %>
<%@ page import="banco.modelo.EstadoCuenta" %>
<%@ page import="java.util.List" %>
<%
    request.setAttribute("activePage", "cuentas");
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogueado");
    String cp = request.getContextPath();
    String exito = (String) request.getAttribute("exito");
    String error = (String) request.getAttribute("error");
    List<Cuenta> cuentas = (List<Cuenta>) request.getAttribute("cuentas");
    List<Cliente> clientes = (List<Cliente>) request.getAttribute("clientes");
%>
<jsp:include page="layout/header.jsp">
    <jsp:param name="title" value="Cuentas Bancarias — Banco Académico UDB"/>
</jsp:include>

<div class="row mb-4 align-items-center">
    <div class="col-md-7">
        <h2 class="fw-bold text-dark mb-1">Cuentas Bancarias</h2>
        <p class="text-muted mb-0">Apertura y administración de cuentas de Ahorro y Corrientes con rendimientos polimórficos.</p>
    </div>
    <div class="col-md-5 text-md-end mt-3 mt-md-0">
        <button type="button" class="btn btn-primary fw-semibold shadow-sm" data-bs-toggle="modal" data-bs-target="#modalNuevaCuenta">
            <i class="bi bi-wallet-fill me-1"></i> Aperturar Cuenta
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

<div class="card stat-card shadow-sm mb-4">
    <div class="card-header bg-white py-3 d-flex justify-content-between align-items-center">
        <h5 class="fw-bold mb-0 text-dark"><i class="bi bi-credit-card text-primary me-2"></i>Listado de Cuentas</h5>
        <span class="badge bg-secondary"><%= cuentas != null ? cuentas.size() : 0 %> cuentas</span>
    </div>
    <div class="card-body p-0">
        <div class="table-responsive">
            <table class="table table-hover align-middle mb-0">
                <thead class="table-light small">
                    <tr>
                        <th>Número de Cuenta</th>
                        <th>Titular (ID Cliente)</th>
                        <th>Tipo</th>
                        <th>Estado</th>
                        <th>Rendimiento Estimado</th>
                        <th class="text-end">Saldo Actual</th>
                        <th class="text-end">Acciones</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (cuentas != null && !cuentas.isEmpty()) { 
                        for (Cuenta c : cuentas) { %>
                    <tr>
                        <td class="fw-bold text-primary"><%= c.getNumeroCuenta() %></td>
                        <td>
                            <% 
                                String nombreTitular = "Cliente #" + c.getIdCliente();
                                if (clientes != null) {
                                    for (Cliente cli : clientes) {
                                        if (cli.getId() == c.getIdCliente()) {
                                            nombreTitular = cli.getNombreCompleto() + " (" + cli.getCodigoCliente() + ")";
                                            break;
                                        }
                                    }
                                }
                            %>
                            <%= nombreTitular %>
                        </td>
                        <td>
                            <span class="badge <%= "AHORRO".equals(c.getTipoCuenta().name()) ? "bg-info text-dark" : "bg-warning text-dark" %>">
                                <%= c.getTipoCuenta() %>
                            </span>
                        </td>
                        <td>
                            <span class="badge <%= c.getEstado() == EstadoCuenta.ACTIVA ? "badge-estado-activa" : "badge-estado-bloqueada" %>">
                                <%= c.getEstado() %>
                            </span>
                        </td>
                        <td class="small text-muted">
                            +$<%= String.format("%.2f", c.calcularRendimientoEstimadoMensual()) %>/mes
                        </td>
                        <td class="text-end fw-bold text-success">$<%= String.format("%.2f", c.getSaldo()) %></td>
                        <td class="text-end">
                            <form action="<%= cp %>/app/cuentas" method="post" class="d-inline">
                                <input type="hidden" name="accion" value="CAMBIAR_ESTADO">
                                <input type="hidden" name="idCuenta" value="<%= c.getIdCuenta() %>">
                                <% if (c.getEstado() == EstadoCuenta.ACTIVA) { %>
                                <input type="hidden" name="nuevoEstado" value="BLOQUEADA">
                                <button type="submit" class="btn btn-sm btn-outline-warning" title="Bloquear cuenta" onclick="return confirm('¿Desea bloquear esta cuenta?');">
                                    <i class="bi bi-lock-fill"></i> Bloquear
                                </button>
                                <% } else { %>
                                <input type="hidden" name="nuevoEstado" value="ACTIVA">
                                <button type="submit" class="btn btn-sm btn-outline-success" title="Activar cuenta" onclick="return confirm('¿Desea reactivar esta cuenta?');">
                                    <i class="bi bi-unlock-fill"></i> Activar
                                </button>
                                <% } %>
                            </form>
                        </td>
                    </tr>
                    <% } } else { %>
                    <tr><td colspan="7" class="text-center text-muted py-4">No hay cuentas bancarias registradas.</td></tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>
</div>

<!-- MODAL APERTURAR CUENTA -->
<div class="modal fade" id="modalNuevaCuenta" tabindex="-1">
    <div class="modal-dialog">
        <div class="modal-content">
            <form action="<%= cp %>/app/cuentas" method="post">
                <input type="hidden" name="accion" value="APERTURAR">
                <div class="modal-header">
                    <h5 class="modal-title fw-bold"><i class="bi bi-wallet2 text-primary me-2"></i>Aperturar Cuenta Bancaria</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body row g-3">
                    <div class="col-12">
                        <label class="form-label small fw-semibold">Titular de la Cuenta (Cliente)</label>
                        <select name="idCliente" class="form-select" required>
                            <option value="" disabled selected>-- Seleccione cliente titular --</option>
                            <% if (clientes != null) { for (Cliente cli : clientes) { %>
                            <option value="<%= cli.getId() %>">
                                <%= cli.getCodigoCliente() %> — <%= cli.getNombreCompleto() %> (DUI: <%= cli.getDui() %>)
                            </option>
                            <% } } %>
                        </select>
                    </div>

                    <div class="col-md-6">
                        <label class="form-label small fw-semibold">Número de Cuenta</label>
                        <input type="text" name="numeroCuenta" class="form-control" placeholder="CTA-2026-00006" value="CTA-2026-000<%= System.currentTimeMillis() % 10000 %>" required>
                    </div>

                    <div class="col-md-6">
                        <label class="form-label small fw-semibold">Tipo de Cuenta</label>
                        <select name="tipoCuenta" class="form-select" required>
                            <option value="AHORRO" selected>Cuenta de Ahorro</option>
                            <option value="CORRIENTE">Cuenta Corriente</option>
                        </select>
                    </div>

                    <div class="col-md-12">
                        <label class="form-label small fw-semibold">Saldo de Apertura ($)</label>
                        <div class="input-group">
                            <span class="input-group-text">$</span>
                            <input type="number" step="0.01" min="0.00" name="saldoInicial" class="form-control" placeholder="100.00" value="100.00" required>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancelar</button>
                    <button type="submit" class="btn btn-primary fw-semibold"><i class="bi bi-check-circle me-1"></i> Aperturar Cuenta</button>
                </div>
            </form>
        </div>
    </div>
</div>

<jsp:include page="layout/footer.jsp"/>
