<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Redirección inmediata al controlador de autenticación o dashboard
    response.sendRedirect(request.getContextPath() + "/login");
%>
