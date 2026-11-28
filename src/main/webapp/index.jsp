<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"
    session="false"%>
<%@ page import="javax.servlet.http.HttpSession" %>
<%@ page import="sproutbuddy.model.User" %>
<%
    // Home page: signed-in users go to their dashboard,
    // everyone else goes to the log-in page.
    // (session="false" above so this page never creates a new session by itself.)
    HttpSession existing = request.getSession(false);
    boolean signedIn = existing != null
            && existing.getAttribute("user") instanceof User;

    response.sendRedirect(request.getContextPath()
            + (signedIn ? "/garden#reminders" : "/login.html"));
%>
