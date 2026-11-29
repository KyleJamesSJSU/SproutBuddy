
package sproutbuddy.servlet;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import sproutbuddy.dao.UserPlantDAO;
import sproutbuddy.dao.CareTaskDAO;
import sproutbuddy.model.User;
import sproutbuddy.model.UserPlant;

@WebServlet("/plant-profile")
public class PlantProfileServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    // Allowed sunshine / water labels (must match the choices in
    // plantProfile.jsp).
    private static final java.util.List<String> LIGHT_CHOICES =
        java.util.Arrays.asList(
            "Low light",
            "Low to bright indirect light",
            "Bright indirect light",
            "Direct sunlight");

    private static final java.util.List<String> WATER_CHOICES =
        java.util.Arrays.asList("Low", "Moderate", "High");

    private UserPlantDAO userPlantDAO;
    private CareTaskDAO careTaskDAO;

    @Override
    public void init() {
        userPlantDAO = new UserPlantDAO();
        careTaskDAO = new CareTaskDAO();
    }

    // =====================================
    // GET: Display an individual plant
    // =====================================
    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null ||
                !(session.getAttribute("user") instanceof User)) {

            response.sendRedirect(
                    request.getContextPath() + "/login");
            return;
        }

        User user = (User) session.getAttribute("user");
        int userId = user.getId();

        int plantId;

        try {
            plantId = Integer.parseInt(
                    request.getParameter("id"));

            if (plantId <= 0) {
                response.sendError(
                        HttpServletResponse.SC_BAD_REQUEST,
                        "Invalid plant ID.");
                return;
            }

        } catch (NumberFormatException e) {
            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "A valid plant ID is required.");
            return;
        }

        try {
            UserPlant plant =
                    userPlantDAO.getPlantById(plantId, userId);

            if (plant == null) {
                response.sendError(
                        HttpServletResponse.SC_NOT_FOUND,
                        "Plant not found.");
                return;
            }

            request.setAttribute("plant", plant);

            // Calendar data (open + completed tasks). If this cannot be
            // loaded the profile still opens, just without marks.
            try {
                request.setAttribute(
                    "plantCalendar",
                    careTaskDAO.getCalendarEntriesForPlant(plantId, userId));
            } catch (Exception e) {
                log("Error retrieving plant calendar", e);
            }
            

	         // Retrieve open reminders for this specific plant.
	         request.setAttribute(
	             "plantReminders",
	             careTaskDAO.getOpenTasksForPlant(
	                 plantId,
	                 userId
	             )
	         );

            

	         // Retrieve open reminders for this specific plant.
	         request.setAttribute(
	             "plantReminders",
	             careTaskDAO.getOpenTasksForPlant(
	                 plantId,
	                 userId
	             )
	         );

            
         // Create a CSRF token once per authenticated session.
            String csrfToken = (String) session.getAttribute("csrfToken");

            if (csrfToken == null) {
                byte[] randomBytes = new byte[32];

                new java.security.SecureRandom()
                    .nextBytes(randomBytes);

                csrfToken = java.util.Base64.getUrlEncoder()
                    .withoutPadding()
                    .encodeToString(randomBytes);

                session.setAttribute("csrfToken", csrfToken);
            }

            request.setAttribute("csrfToken", csrfToken);
            

            request.getRequestDispatcher("/plantProfile.jsp")
                   .forward(request, response);

        } catch (Exception e) {
            log("Error retrieving plant profile", e);

            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Unable to load plant profile.");
        }
    }

    // =====================================
    // POST: Update plant information
    // =====================================
    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);

        if (session == null ||
                !(session.getAttribute("user") instanceof User)) {

            response.sendRedirect(
                    request.getContextPath() + "/login");
            return;
        }

        User user = (User) session.getAttribute("user");
        int userId = user.getId();

        int plantId;

        try {
            plantId = Integer.parseInt(
                    request.getParameter("id"));

            if (plantId <= 0) {
                response.sendError(
                        HttpServletResponse.SC_BAD_REQUEST,
                        "Invalid plant ID.");
                return;
            }

        } catch (NumberFormatException e) {
            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "A valid plant ID is required.");
            return;
        }

        // Determine which field the user is updating
        String action = request.getParameter("action");

        try {
            boolean updated;

            // =====================================
            // UPDATE NICKNAME
            // =====================================
            if ("rename".equals(action)) {

                String nickname =
                        request.getParameter("nickname");

                if (nickname == null ||
                        nickname.trim().isEmpty() ||
                        nickname.trim().length() > 100) {

                    response.sendError(
                            HttpServletResponse.SC_BAD_REQUEST,
                            "Invalid plant nickname.");
                    return;
                }

                updated = userPlantDAO.updatePlantNickname(
                        plantId,
                        userId,
                        nickname.trim());

            // =====================================
            // UPDATE LOCATION AND NOTES
            // =====================================
            } else if ("updateDetails".equals(action)) {

                String location =
                        request.getParameter("location");

                String notes =
                        request.getParameter("notes");

                location = location == null
                        ? "" : location.trim();

                notes = notes == null
                        ? "" : notes.trim();

                if (location.length() > 100 ||
                        notes.length() > 5000) {

                    response.sendError(
                            HttpServletResponse.SC_BAD_REQUEST,
                            "Plant details exceed allowed length.");
                    return;
                }

                updated = userPlantDAO.updatePlantDetails(
                        plantId,
                        userId,
                        location,
                        notes);

            // =====================================
            // UPDATE SUNSHINE AND WATER LABELS
            // =====================================
            } else if ("updateCare".equals(action)) {

                String light = request.getParameter("light");
                String water = request.getParameter("water");

                // Empty means "use the species default".
                light = light == null ? "" : light.trim();
                water = water == null ? "" : water.trim();

                if ((!light.isEmpty() && !LIGHT_CHOICES.contains(light)) ||
                        (!water.isEmpty() && !WATER_CHOICES.contains(water))) {

                    response.sendError(
                            HttpServletResponse.SC_BAD_REQUEST,
                            "Invalid sunshine or water choice.");
                    return;
                }

                updated = userPlantDAO.updatePlantCare(
                        plantId,
                        userId,
                        light.isEmpty() ? null : light,
                        water.isEmpty() ? null : water);

            } else {

                response.sendError(
                        HttpServletResponse.SC_BAD_REQUEST,
                        "Unknown update action.");
                return;
            }

            if (!updated) {
                response.sendError(
                        HttpServletResponse.SC_NOT_FOUND,
                        "Plant not found or access denied.");
                return;
            }

            // Redirect back to the updated plant profile
            response.sendRedirect(
                    request.getContextPath()
                    + "/plant-profile?id=" + plantId);

        } catch (Exception e) {
            log("Error updating plant profile", e);

            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Unable to update plant profile.");
        }
    }
}
