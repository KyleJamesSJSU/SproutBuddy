package sproutbuddy.servlet;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import sproutbuddy.dao.CareTaskDAO;
import sproutbuddy.model.User;

/**
 * Reminders are shown on the dashboard's Reminders tab (/garden#reminders).
 * This servlet only handles marking a care task as done.
 */
@WebServlet("/reminders")
public class ReminderServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private CareTaskDAO careTaskDAO;

    @Override
    public void init() {
        careTaskDAO = new CareTaskDAO();
    }

    // The old standalone reminders page is gone, so send anyone who
    // opens /reminders to the Reminders tab on the dashboard.
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = getUser(request.getSession(false));
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.html");
            return;
        }
        response.sendRedirect(request.getContextPath() + "/garden#reminders");
    }

    // Mark one care task as done, then return to the Reminders tab.
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = getUser(session);
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.html");
            return;
        }

        // CSRF check (same token the dashboard puts in its forms)
        String expectedToken = (String) session.getAttribute("csrfToken");
        String submittedToken = request.getParameter("csrfToken");
        if (expectedToken == null || submittedToken == null
                || !MessageDigest.isEqual(
                        expectedToken.getBytes(StandardCharsets.UTF_8),
                        submittedToken.getBytes(StandardCharsets.UTF_8))) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Invalid request.");
            return;
        }

        try {
            careTaskDAO.completeTask(Integer.parseInt(request.getParameter("taskId")), user.getId());
        } catch (NumberFormatException exception) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid care task.");
            return;
        } catch (IllegalArgumentException exception) {
            // Task not found or already completed (for example a double click).
            // Nothing to do; just show the up-to-date list.
        } catch (Exception exception) {
            throw new ServletException("Unable to complete care reminder.", exception);
        }

        response.sendRedirect(request.getContextPath() + "/garden#reminders");
    }

    private User getUser(HttpSession session) {
        Object user = session == null ? null : session.getAttribute("user");
        return user instanceof User ? (User) user : null;
    }
}
