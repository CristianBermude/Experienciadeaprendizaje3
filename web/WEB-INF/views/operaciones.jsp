<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="banco.modelo.Usuario" %>
<%@ page import="banco.modelo.Cuenta" %>
<%@ page import="banco.modelo.Transaccion" %>
<%@ page import="java.util.List" %>
<%
    request.setAttribute("activePage", "operaciones");
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogueado");
    String cp = request.getContextPath();
    String exito = (String) request.getAttribute("exito");
    String error = (String) request.getAttribute("error");
    List<Cuenta> cuentasOrigen = (List<Cuenta>) request.getAttribute("cuentasOrigen");
    List<Cuenta> todasLasCuentas = (List<Cuenta>) request.getAttribute("todasLasCuentas");
    List<Transaccion> historial = (List<Transaccion>) request.getAttribute("historial");
%>
<jsp:include page="layout/header.jsp">
    <jsp:param name="title" value="Operaciones Financieras — Banco Académico UDB"/>
</jsp:include>

<div class="row mb-4">
    <div class="col-12">
        <h2 class="fw-bold text-dark mb-1">Operaciones Financieras</h2>
        <p class="text-muted mb-0">Ejecución de depósitos, retiros con saldo suficiente y transferencias atómicas ACID.</p>
    </div>
</div>

<% if (exito != null) { %>
<div class="alert alert-success alert-dismissible fade show d-flex align-items-center shadow-sm" role="alert">
    <i class="bi bi-check-circle-fill fs-4 me-2 text-success"></i>
    <div><strong>Operación Exitosa:</strong> <%= exito %></div>
    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
</div>
<% } %>

<% if (error != null) { %>
<div class="alert alert-danger alert-dismissible fade show d-flex align-items-center shadow-sm" role="alert">
    <i class="bi bi-exclamation-triangle-fill fs-4 me-2 text-danger"></i>
    <div><strong>Operación Rechazada:</strong> <%= error %></div>
    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
</div>
<% } %>

<div class="row g-4 mb-4">
    <!-- FORMULARIO DE OPERACIÓN -->
    <div class="col-lg-5">
        <div class="card stat-card shadow-sm h-100">
            <div class="card-header bg-white py-3">
                <h5 class="fw-bold mb-0 text-dark"><i class="bi bi-cash-stack text-primary me-2"></i>Nueva Transacción</h5>
            </div>
            <div class="card-body">
                <ul class="nav nav-pills nav-fill mb-4" id="pills-tab" role="tablist">
                    <% if (usuario.getRol() != Usuario.Rol.CLIENTE) { %>
                    <li class="nav-item" role="presentation">
                        <button class="nav-link active fw-semibold" id="tab-deposito" data-bs-toggle="pill" data-bs-target="#pane-deposito" type="button" role="tab">
                            <i class="bi bi-arrow-down-circle me-1"></i> Depósito
                        </button>
                    </li>
                    <li class="nav-item" role="presentation">
                        <button class="nav-link fw-semibold" id="tab-retiro" data-bs-toggle="pill" data-bs-target="#pane-retiro" type="button" role="tab">
                            <i class="bi bi-arrow-up-circle me-1"></i> Retiro
                        </button>
                    </li>
                    <% } %>
                    <li class="nav-item" role="presentation">
                        <button class="nav-link <%= usuario.getRol() == Usuario.Rol.CLIENTE ? "active" : "" %> fw-semibold" 
                                id="tab-transferencia" data-bs-toggle="pill" data-bs-target="#pane-transferencia" type="button" role="tab">
                            <i class="bi bi-arrow-left-right me-1"></i> Transferencia
                        </button>
                    </li>
                </ul>

                <div class="tab-content" id="pills-tabContent">
                    <% if (usuario.getRol() != Usuario.Rol.CLIENTE) { %>
                    <!-- PANE DEPÓSITO -->
                    <div class="tab-pane fade show active" id="pane-deposito" role="tabpanel">
                        <form action="<%= cp %>/app/operaciones" method="post">
                            <input type="hidden" name="tipoOperacion" value="DEPOSITO">
                            <div class="mb-3">
                                <label class="form-label small fw-semibold">Cuenta Bancaria de Destino</label>
                                <select name="idCuenta" class="form-select" required>
                                    <option value="" disabled selected>-- Seleccione cuenta a depositar --</option>
                                    <% if (todasLasCuentas != null) { for (Cuenta c : todasLasCuentas) { %>
                                    <option value="<%= c.getIdCuenta() %>">
                                        <%= c.getNumeroCuenta() %> (<%= c.getTipoCuenta() %>) — Saldo: $<%= String.format("%.2f", c.getSaldo()) %>
                                    </option>
                                    <% } } %>
                                </select>
                            </div>
                            <div class="mb-3">
                                <label class="form-label small fw-semibold">Monto a Depositar ($)</label>
                                <div class="input-group">
                                    <span class="input-group-text">$</span>
                                    <input type="number" step="0.01" min="0.01" name="monto" class="form-control" placeholder="0.00" required>
                                </div>
                            </div>
                            <div class="mb-4">
                                <label class="form-label small fw-semibold">Descripción o Concepto</label>
                                <input type="text" name="descripcion" class="form-control" placeholder="Depósito en ventanilla" value="Depósito en ventanilla bancaria" required>
                            </div>
                            <button type="submit" class="btn btn-success w-100 py-2 fw-semibold shadow-sm">
                                <i class="bi bi-check-circle me-1"></i> Confirmar Depósito
                            </button>
                        </form>
                    </div>

                    <!-- PANE RETIRO -->
                    <div class="tab-pane fade" id="pane-retiro" role="tabpanel">
                        <form action="<%= cp %>/app/operaciones" method="post">
                            <input type="hidden" name="tipoOperacion" value="RETIRO">
                            <div class="mb-3">
                                <label class="form-label small fw-semibold">Cuenta Bancaria de Origen</label>
                                <select name="idCuenta" class="form-select" required>
                                    <option value="" disabled selected>-- Seleccione cuenta a debitar --</option>
                                    <% if (todasLasCuentas != null) { for (Cuenta c : todasLasCuentas) { %>
                                    <option value="<%= c.getIdCuenta() %>">
                                        <%= c.getNumeroCuenta() %> (<%= c.getTipoCuenta() %>) — Saldo disponible: $<%= String.format("%.2f", c.getSaldo()) %>
                                    </option>
                                    <% } } %>
                                </select>
                            </div>
                            <div class="mb-3">
                                <label class="form-label small fw-semibold">Monto a Retirar ($)</label>
                                <div class="input-group">
                                    <span class="input-group-text">$</span>
                                    <input type="number" step="0.01" min="0.01" name="monto" class="form-control" placeholder="0.00" required>
                                </div>
                                <small class="text-muted">El sistema validará fondos suficientes antes de autorizar el retiro.</small>
                            </div>
                            <div class="mb-4">
                                <label class="form-label small fw-semibold">Descripción o Concepto</label>
                                <input type="text" name="descripcion" class="form-control" placeholder="Retiro en ventanilla" value="Retiro de efectivo en ventanilla" required>
                            </div>
                            <button type="submit" class="btn btn-danger w-100 py-2 fw-semibold shadow-sm">
                                <i class="bi bi-dash-circle me-1"></i> Confirmar Retiro
                            </button>
                        </form>
                    </div>
                    <% } %>

                    <!-- PANE TRANSFERENCIA (ACID) -->
                    <div class="tab-pane fade <%= usuario.getRol() == Usuario.Rol.CLIENTE ? "show active" : "" %>" id="pane-transferencia" role="tabpanel">
                        <form action="<%= cp %>/app/operaciones" method="post">
                            <input type="hidden" name="tipoOperacion" value="TRANSFERENCIA">
                            
                            <div class="mb-3">
                                <label class="form-label small fw-semibold">Cuenta de Origen (a Debitar)</label>
                                <select name="idCuentaOrigen" class="form-select" required>
                                    <option value="" disabled selected>-- Seleccione cuenta de origen --</option>
                                    <% if (cuentasOrigen != null) { for (Cuenta c : cuentasOrigen) { %>
                                    <option value="<%= c.getIdCuenta() %>">
                                        <%= c.getNumeroCuenta() %> (<%= c.getTipoCuenta() %>) — Saldo: $<%= String.format("%.2f", c.getSaldo()) %>
                                    </option>
                                    <% } } %>
                                </select>
                            </div>

                            <div class="mb-3">
                                <label class="form-label small fw-semibold">Cuenta de Destino (a Acreditar)</label>
                                <select name="idCuentaDestino" class="form-select" required>
                                    <option value="" disabled selected>-- Seleccione cuenta de destino --</option>
                                    <% if (todasLasCuentas != null) { for (Cuenta c : todasLasCuentas) { %>
                                    <option value="<%= c.getIdCuenta() %>">
                                        <%= c.getNumeroCuenta() %> (<%= c.getTipoCuenta() %>)
                                    </option>
                                    <% } } %>
                                </select>
                            </div>

                            <div class="mb-3">
                                <label class="form-label small fw-semibold">Monto a Transferir ($)</label>
                                <div class="input-group">
                                    <span class="input-group-text">$</span>
                                    <input type="number" step="0.01" min="0.01" name="monto" class="form-control" placeholder="0.00" required>
                                </div>
                            </div>

                            <div class="mb-4">
                                <label class="form-label small fw-semibold">Motivo o Concepto</label>
                                <input type="text" name="descripcion" class="form-control" placeholder="Transferencia electrónica" value="Transferencia bancaria en línea" required>
                            </div>

                            <button type="submit" class="btn btn-primary w-100 py-2 fw-semibold shadow-sm">
                                <i class="bi bi-shield-check me-1"></i> Transferir Fondos (ACID)
                            </button>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- TABLA DE MOVIMIENTOS RECIENTES -->
    <div class="col-lg-7">
        <div class="card stat-card shadow-sm h-100">
            <div class="card-header bg-white py-3 d-flex justify-content-between align-items-center">
                <h5 class="fw-bold mb-0 text-dark"><i class="bi bi-journal-check text-primary me-2"></i>Historial de Operaciones Realizadas</h5>
                <span class="badge bg-secondary"><%= historial != null ? historial.size() : 0 %> movimientos</span>
            </div>
            <div class="card-body p-0">
                <div class="table-responsive" style="max-height: 480px; overflow-y: auto;">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="table-light small sticky-top">
                            <tr>
                                <th>Código</th>
                                <th>Fecha</th>
                                <th>Tipo</th>
                                <th>Origen</th>
                                <th>Destino</th>
                                <th class="text-end">Monto</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (historial != null && !historial.isEmpty()) { 
                                for (Transaccion tx : historial) { %>
                            <tr>
                                <td class="fw-semibold small text-primary"><%= tx.getCodigoTransaccion() %></td>
                                <td class="small text-muted"><%= tx.getFechaHora() != null ? tx.getFechaHora().toString().substring(0, 16) : "" %></td>
                                <td>
                                    <% if (tx.getTipo() == Transaccion.Tipo.DEPOSITO) { %>
                                    <span class="badge bg-success">DEPÓSITO</span>
                                    <% } else if (tx.getTipo() == Transaccion.Tipo.RETIRO) { %>
                                    <span class="badge bg-danger">RETIRO</span>
                                    <% } else { %>
                                    <span class="badge bg-primary">TRANSFERENCIA</span>
                                    <% } %>
                                </td>
                                <td class="small"><%= tx.getNumeroCuentaOrigen() != null ? tx.getNumeroCuentaOrigen() : ("#" + tx.getIdCuentaOrigen()) %></td>
                                <td class="small"><%= tx.getNumeroCuentaDestino() != null ? tx.getNumeroCuentaDestino() : (tx.getIdCuentaDestino() != null ? "#" + tx.getIdCuentaDestino() : "-") %></td>
                                <td class="text-end fw-bold">$<%= String.format("%.2f", tx.getMonto()) %></td>
                            </tr>
                            <% } } else { %>
                            <tr><td colspan="6" class="text-center text-muted py-4">No hay operaciones registradas.</td></tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</div>

<jsp:include page="layout/footer.jsp"/>
