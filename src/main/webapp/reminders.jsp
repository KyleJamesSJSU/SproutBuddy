<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.time.LocalDate,java.util.List,sproutbuddy.model.CareTask"%>
<%!
    // Escape database text before displaying it in HTML
    private String escapeHtml(String value) {
        if (value == null) return "";

        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }

    // "water" -> "Water"
    private String taskLabel(String type) {
        if (type == null || type.isEmpty()) return "";
        return type.substring(0, 1).toUpperCase() + type.substring(1);
    }
%>
<%
    @SuppressWarnings("unchecked")
    List<CareTask> careTasks = (List<CareTask>) request.getAttribute("careTasks");
    LocalDate today = LocalDate.now();
    String contextPath = request.getContextPath();

    // Same token the dashboard puts in its reminder forms (if the session has one).
    String reminderCsrf = (String) session.getAttribute("csrfToken");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Plant Schedule | SproutBuddy</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700&display=swap"
          rel="stylesheet">

    <link rel="stylesheet" href="<%= contextPath %>/css/auth.css">
    <link rel="stylesheet" href="<%= contextPath %>/css/app.css">
    <link rel="stylesheet" href="<%= contextPath %>/css/seasons.css">
    <script src="<%= contextPath %>/js/theme.js"></script>
</head>
<body>
<main class="app-screen">

    <header class="topbar between">
        <a class="icon-btn"
           href="<%= contextPath %>/garden#reminders"
           aria-label="Back to your reminders">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M15 5l-7 7 7 7"/></svg>
        </a>
    </header>

    <h1 class="page-title">Plant schedule</h1>

    <div class="page-scroll">
    <% if (careTasks == null || careTasks.isEmpty()) { %>

        <div class="garden-tab-message" style="text-align:center;">
            <h2>You&#39;re all caught up!</h2>
            <p>Your plants have no open reminders.</p>
        </div>

    <% } else { %>

        <ul class="reminder-list">
        <% for (CareTask task : careTasks) {
            LocalDate due = task.getDueDate().toLocalDate();
            boolean overdue = due.isBefore(today);
            boolean dueToday = due.isEqual(today);
            boolean dropIcon = "water".equals(task.getTaskType())
                            || "mist".equals(task.getTaskType());

            String dueText = overdue ? "Overdue since " + due
                           : (dueToday ? "Due today" : "Due " + due);
        %>
            <li class="reminder<%= overdue ? " overdue" : "" %>">
                <div class="reminder-body">

                    <span class="task-icon" aria-hidden="true">
                        <% if (dropIcon) { %>
                            <svg viewBox="0 0 24 24"><path d="M12 3S5.5 10.2 5.5 14.8a6.5 6.5 0 0 0 13 0C18.5 10.2 12 3 12 3z" fill="#4AA8F0"/></svg>
                        <% } else { %>
                            <svg viewBox="0 0 24 24"><path d="M5 19C5 10 10 5 20 4c0 10-5 15-14 15z" fill="#6DB85F"/><path d="M5 19L13 11" stroke="#fff" stroke-width="1.6" stroke-linecap="round"/></svg>
                        <% } %>
                    </span>

                    <span class="reminder-text">
                        <strong><%= escapeHtml(taskLabel(task.getTaskType())) %></strong>
                        <span>
                            <%= escapeHtml(task.getNickname()) %>
                            &middot;
                            <%= escapeHtml(task.getCommonName()) %>
                        </span>
                        <span class="reminder-due">
                            Every <%= task.getIntervalDays() %>
                            <%= task.getIntervalDays() == 1 ? "day" : "days" %>
                            &middot;
                            <%= dueText %>
                        </span>
                    </span>

                    <form class="reminder-form" method="post"
                          action="<%= contextPath %>/reminders">
                        <input type="hidden" name="taskId"
                               value="<%= task.getTaskId() %>">
                        <input type="hidden" name="csrfToken"
                               value="<%= escapeHtml(reminderCsrf) %>">
                        <button type="submit" class="mark-done"
                                aria-label="Mark done: <%= escapeHtml(taskLabel(task.getTaskType())) %> for <%= escapeHtml(task.getNickname()) %>">
                            Done
                        </button>
                    </form>

                </div>
            </li>
        <% } %>
        </ul>

    <% } %>
    </div>

</main>
</body>
</html>
