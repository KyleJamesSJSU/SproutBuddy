
<%@ page contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" %>

<%@ page import="java.util.List" %>
<%@ page import="sproutbuddy.model.CareTask" %>
<%@ page import="java.time.LocalDate" %>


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
%>

<%
    // Retrieve the plant provided by PlantProfileServlet
    sproutbuddy.model.UserPlant plant =
        (sproutbuddy.model.UserPlant)
            request.getAttribute("plant");

    if (plant == null || plant.getSpecies() == null) {
        response.sendError(
            javax.servlet.http.HttpServletResponse.SC_NOT_FOUND,
            "Plant profile not found."
        );
        return;
    }
%>

<%
    @SuppressWarnings("unchecked")
    List<CareTask> plantReminders =
        (List<CareTask>)
            request.getAttribute("plantReminders");

    LocalDate today = LocalDate.now();

    // Every care task for this plant (open + completed), for the calendar.
    @SuppressWarnings("unchecked")
    List<String[]> plantCalendar =
        (List<String[]>) request.getAttribute("plantCalendar");
%>


<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1, viewport-fit=cover">

    <meta name="theme-color" content="#FFFFFF">

    <title>
        <%= escapeHtml(plant.getNickname()) %> | SproutBuddy
    </title>

    <link rel="preconnect"
          href="https://fonts.googleapis.com">

    <link rel="preconnect"
          href="https://fonts.gstatic.com"
          crossorigin>

    <link
        href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700&display=swap"
        rel="stylesheet">

    <link rel="stylesheet"
          href="<%= request.getContextPath() %>/css/auth.css">

    <link rel="stylesheet"
          href="<%= request.getContextPath() %>/css/app.css">
    <link rel="stylesheet"
          href="<%= request.getContextPath() %>/css/seasons.css">

    <!-- Seasonal theme: loads in <head> so the colours are right before anything draws -->
    <script src="<%= request.getContextPath() %>/js/theme.js"></script>

    <style>
        /* Hide editing forms by default */
        #rename-form[hidden],
        #details-form[hidden],
        #details-display[hidden] {
            display: none !important;
        }

        /* Form styling */
        #rename-form,
        #details-form {
            margin: 16px auto 24px;
            max-width: 320px;
        }

        #rename-form .form-actions,
        #details-form .form-actions {
            display: flex;
            gap: 10px;
        }

        #rename-form .form-actions button,
        #details-form .form-actions button {
            flex: 1;
        }

        #edit-name,
        #edit-details,
        #edit-care {
            cursor: pointer;
            vertical-align: middle;
        }

        /* Sunshine / water edit form */
        #care-form[hidden],
        #care-display[hidden] {
            display: none !important;
        }

        #care-form {
            margin: 16px auto 24px;
            max-width: 320px;
        }

        #care-form .field {
            margin-bottom: 18px;
        }

        #care-form .field label {
            font-size: 0.95rem;
            margin-bottom: 6px;
        }

        #care-form select {
            width: 100%;
            height: 48px;
            padding: 0 20px;
            font: inherit;
            font-size: 1rem;
            color: var(--ink);
            background: #FFFFFF;
            border: 1px solid #111;
            border-radius: 999px;
        }

        #care-form select:focus {
            outline: none;
            border-color: var(--teal);
            box-shadow: 0 0 0 3px var(--ring);
        }

        #care-form .form-actions {
            display: flex;
            gap: 10px;
        }

        #care-form .form-actions button {
            flex: 1;
        }

        #plant-name {
            vertical-align: middle;
        }

        /* Preserve line breaks in personal notes */
        .plant-notes {
            white-space: pre-wrap;
            overflow-wrap: anywhere;
        }
        
		#delete-plant-form {
		    margin-top: 16px;
		}
		
		#delete-plant-button {
		    width: 100%;
		    background-color: #dc3545;
		    color: white;
		}
    </style>
</head>

<body>

<main class="app-screen white">

    <!-- =====================================
         TOP NAVIGATION
         ===================================== -->

    <header class="topbar between">

        <a class="icon-btn"
           id="btn-back"
           href="<%= request.getContextPath() %>/garden#garden"
           aria-label="Back to your garden">
            &#8592;
        </a>

        <div class="topbar-right">

            <button class="icon-btn"
                    id="btn-settings"
                    type="button"
                    aria-label="Settings">
            </button>

            <button class="avatar-btn"
                    id="btn-account"
                    type="button"
                    aria-label="Account"
                    disabled>
                <%
                    Object sessionUser = session.getAttribute("user");
                    String avatarLetter = "?";

                    if (sessionUser instanceof sproutbuddy.model.User) {
                        String uname =
                            ((sproutbuddy.model.User) sessionUser).getUsername();

                        if (uname != null && !uname.isEmpty()) {
                            avatarLetter = uname.substring(0, 1).toUpperCase();
                        }
                    }
                %><%= escapeHtml(avatarLetter) %>
            </button>

        </div>

    </header>

    <div class="page-scroll">

        <!-- =====================================
             PLANT NAME AND PHOTO
             ===================================== -->

        <div class="plant-head">

            <!-- Plant name with edit pencil -->
            <h1 class="plant-title">

                <span id="plant-name">
                    <%= escapeHtml(plant.getNickname()) %>
                </span>

                <button
                    type="button"
                    class="edit-btn"
                    id="edit-name"
                    aria-label="Rename plant"
                    aria-controls="rename-form"
                    aria-expanded="false"
                    title="Edit plant name">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M17 3a2.83 2.83 0 1 1 4 4L7.5 20.5 2 22l1.5-5.5L17 3z"/></svg>
                </button>

            </h1>

            <!-- RENAME FORM -->
            <form
                id="rename-form"
                action="<%= request.getContextPath() %>/plant-profile"
                method="post"
                class="sheet-form"
                hidden>

                <input type="hidden"
                       name="id"
                       value="<%= plant.getPlantId() %>">

                <input type="hidden"
                       name="action"
                       value="rename">

                <div class="field">

                    <label for="nickname">
                        New Plant Name
                    </label>

                    <input
                        type="text"
                        id="nickname"
                        name="nickname"
                        maxlength="100"
                        required
                        value="<%= escapeHtml(plant.getNickname()) %>">

                </div>

                <div class="form-actions">

                    <button type="button"
                            class="btn"
                            id="cancel-rename">
                        Cancel
                    </button>

                    <button type="submit"
                            class="btn">
                        Save Name
                    </button>

                </div>

            </form>

            <!-- Scientific species name -->
            <p class="plant-scientific-name">
                <%= escapeHtml(
                    plant.getSpecies().getScientificName()
                ) %>
            </p>

            <!-- Plant photo placeholder -->
            <div class="photo-wrap">

                <div id="photo-slot">
                    <div class="photo">
                        <div class="placeholder"
                             role="img"
                             aria-label="Plant photo placeholder">
                            <svg viewBox="0 0 24 18" shape-rendering="crispEdges" aria-hidden="true"><g fill="#B8E62A"><rect x="4" y="0" width="6" height="1"/><rect x="14" y="0" width="6" height="1"/></g><g fill="#8FD43A"><rect x="2" y="1" width="9" height="1"/><rect x="13" y="1" width="9" height="1"/></g><g fill="#5FB83A"><rect x="3" y="2" width="8" height="1"/><rect x="13" y="2" width="8" height="1"/></g><rect x="11" y="2" width="2" height="12" fill="#3E9E3A"/><g fill="#B8E62A"><rect x="7" y="13" width="10" height="1"/><rect x="5" y="14" width="14" height="1"/><rect x="4" y="15" width="16" height="1"/><rect x="5" y="16" width="14" height="1"/><rect x="7" y="17" width="10" height="1"/></g></svg>
                        </div>
                    </div>
                </div>

                <label class="photo-edit"
                       title="Photo upload coming soon">

                    <span id="camera-icon" style="display:contents"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M23 19a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h4l2-3h6l2 3h4a2 2 0 0 1 2 2z"/><circle cx="12" cy="13" r="4"/></svg></span>

                    <input type="file"
                           id="photo-input"
                           accept="image/*"
                           aria-label="Change plant photo"
                           disabled>

                </label>

            </div>

        </div>

        <!-- =====================================
             STREAK CALENDAR
             ===================================== -->

        <section class="section">

            <div class="section-head">

                <span class="pill">Streak</span>

                <span class="streak-count"
                      id="streak-count">
                    Coming soon
                </span>

            </div>

            <div class="cal-nav">

                <button type="button"
                        id="cal-prev"
                        aria-label="Previous month">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M15 5l-7 7 7 7"/></svg>
                </button>

                <strong id="cal-title">
                    Care Calendar
                </strong>

                <button type="button"
                        id="cal-next"
                        aria-label="Next month">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9 5l7 7-7 7"/></svg>
                </button>

            </div>

            <div class="calendar" id="calendar"></div>

            <div class="legend" id="legend"></div>

        </section>

        <!-- =====================================
             PLANT DETAILS
             ===================================== -->

        <section class="section">

            <div class="section-head">

                <span class="pill">Plant Details</span>

                <button
                    type="button"
                    class="edit-btn"
                    id="edit-care"
                    aria-label="Edit sunshine and water"
                    aria-controls="care-form"
                    aria-expanded="false"
                    title="Edit sunshine and water">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M17 3a2.83 2.83 0 1 1 4 4L7.5 20.5 2 22l1.5-5.5L17 3z"/></svg>
                </button>

            </div>

            <div id="care-display">

            <%
                String lightLabel = plant.getLightOverride();

                if (lightLabel == null || lightLabel.trim().isEmpty()) {
                    lightLabel = plant.getSpecies().getLightRequirement();
                }
            %>

            <!-- Sunshine -->
            <div class="detail">

                <p class="detail-label">Sunshine</p>

                <span class="detail-pill sun">
                    <%= escapeHtml(lightLabel) %>
                </span>

            </div>

            <!-- Watering -->
            <div class="detail">

                <p class="detail-label">Water</p>

                <span class="detail-pill water">

                    <%
                        Integer interval =
                            plant.getWateringIntervalDays();

                        String waterOverride = plant.getWaterOverride();

                        if (waterOverride != null
                                && !waterOverride.trim().isEmpty()) {
                    %>

                        <%= escapeHtml(waterOverride) %>

                    <%
                        } else if (interval != null && interval > 0) {
                    %>

                        Every <%= interval %> days

                    <%
                        } else {
                    %>

                        <%= escapeHtml(
                            plant.getSpecies().getWaterRequirement()
                        ) %>

                    <%
                        }
                    %>

                </span>

            </div>

            </div><%-- /#care-display --%>

            <!-- EDIT SUNSHINE AND WATER FORM -->
            <form
                id="care-form"
                action="<%= request.getContextPath() %>/plant-profile"
                method="post"
                class="sheet-form"
                hidden>

                <input type="hidden" name="id"
                       value="<%= plant.getPlantId() %>">

                <input type="hidden" name="action" value="updateCare">

                <%
                    String[] lightChoices = {
                        "Low light",
                        "Low to bright indirect light",
                        "Bright indirect light",
                        "Direct sunlight"
                    };

                    String[] waterChoices = { "Low", "Moderate", "High" };

                    String savedLight = plant.getLightOverride();
                    String savedWater = plant.getWaterOverride();
                %>

                <div class="field">

                    <label for="care-light">Sunshine</label>

                    <select id="care-light" name="light">

                        <option value="">
                            Plant default
                            (<%= escapeHtml(plant.getSpecies().getLightRequirement()) %>)
                        </option>

                        <% for (String choice : lightChoices) { %>
                            <option value="<%= escapeHtml(choice) %>"
                                <%= choice.equals(savedLight) ? "selected" : "" %>>
                                <%= escapeHtml(choice) %>
                            </option>
                        <% } %>

                    </select>

                </div>

                <div class="field">

                    <label for="care-water">Water</label>

                    <select id="care-water" name="water">

                        <option value="">
                            Plant default
                            (<%= escapeHtml(plant.getSpecies().getWaterRequirement()) %>)
                        </option>

                        <% for (String choice : waterChoices) { %>
                            <option value="<%= escapeHtml(choice) %>"
                                <%= choice.equals(savedWater) ? "selected" : "" %>>
                                <%= escapeHtml(choice) %>
                            </option>
                        <% } %>

                    </select>

                </div>

                <div class="form-actions">

                    <button type="button" class="btn" id="cancel-care">
                        Cancel
                    </button>

                    <button type="submit" class="btn">
                        Save Changes
                    </button>

                </div>

            </form>

        </section>

		
		<!-- =====================================
		     PLANT-SPECIFIC CARE REMINDERS
		     ===================================== -->
		
		<section class="section">
		
		    <div class="section-head">
		        <span class="pill">Care Reminders</span>
		    </div>
		
		    <% if (plantReminders == null ||
		           plantReminders.isEmpty()) { %>
		
		        <div class="detail">
		            <p>
		                No upcoming care reminders for this plant.
		            </p>
		        </div>
		
		    <% } else { %>
		
		        <% for (CareTask task : plantReminders) {
		
		            LocalDate dueDate =
		                task.getDueDate().toLocalDate();
		
		            boolean overdue = dueDate.isBefore(today);
		            boolean dueToday = dueDate.isEqual(today);
		
		            String taskName = task.getTaskType();
		
		            String displayName =
		                taskName.substring(0, 1).toUpperCase()
		                + taskName.substring(1);
		        %>
		
		            <div class="detail reminder-row">
		
		                <div>
		                    <p class="detail-label">
		                        <%= escapeHtml(displayName) %>
		                    </p>
		
		                    <p>
		                        Due: <%= dueDate %>
		                    </p>
		
		                    <p>
		                        Every <%= task.getIntervalDays() %> days
		                    </p>
		                </div>
		
		                <% if (overdue) { %>
		
		                    <span class="detail-pill"
		                          style="background:#ffe5e5;color:#a33;">
		                        Overdue
		                    </span>
		
		                <% } else if (dueToday) { %>
		
		                    <span class="detail-pill water">
		                        Due Today
		                    </span>
		
		                <% } else { %>
		
		                    <span class="detail-pill sun">
		                        Upcoming
		                    </span>
		
		                <% } %>
		
		            </div>
		
		        <% } %>
		
		    <% } %>
		
		</section>



        <!-- =====================================
             CARE INSTRUCTIONS
             ===================================== -->

        <section class="section">

            <span class="pill">Care Instructions</span>

            <div class="detail">

                <p>
                    <%= escapeHtml(
                        plant.getSpecies().getCareInstructions()
                    ) %>
                </p>

            </div>

        </section>

        <!-- =====================================
             PERSONAL PLANT INFORMATION
             ===================================== -->

        <section class="section">

            <div class="section-head">

                <span class="pill">My Plant</span>

                <button
                    type="button"
                    class="edit-btn"
                    id="edit-details"
                    aria-label="Edit plant details"
                    aria-controls="details-form"
                    aria-expanded="false"
                    title="Edit location and notes">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M17 3a2.83 2.83 0 1 1 4 4L7.5 20.5 2 22l1.5-5.5L17 3z"/></svg>
                </button>

            </div>

            <!-- Saved location and notes -->
            <div id="details-display">

                <div class="detail">

                    <p class="detail-label">
                        Location
                    </p>

                    <p>
                        <%= escapeHtml(plant.getLocation()) %>
                    </p>

                </div>

                <div class="detail">

                    <p class="detail-label">
                        Personal Notes
                    </p>

                    <p class="plant-notes"><%= escapeHtml(
                        plant.getNotes()
                    ) %></p>

                </div>

            </div>

            <!-- EDIT LOCATION AND NOTES FORM -->
            <form
                id="details-form"
                action="<%= request.getContextPath() %>/plant-profile"
                method="post"
                class="sheet-form"
                hidden>

                <input type="hidden"
                       name="id"
                       value="<%= plant.getPlantId() %>">

                <input type="hidden"
                       name="action"
                       value="updateDetails">

                <div class="field">

                    <label for="plant-location">
                        Location
                    </label>

                    <input
                        type="text"
                        id="plant-location"
                        name="location"
                        maxlength="100"
                        value="<%= escapeHtml(plant.getLocation()) %>">

                </div>

                <div class="field">

                    <label for="plant-notes">
                        Personal Notes
                    </label>

                    <textarea
                        id="plant-notes"
                        name="notes"
                        maxlength="5000"
                        rows="4"><%= escapeHtml(
                            plant.getNotes()
                        ) %></textarea>

                </div>

                <div class="form-actions">

                    <button
                        type="button"
                        class="btn"
                        id="cancel-details">
                        Cancel
                    </button>

                    <button
                        type="submit"
                        class="btn">
                        Save Changes
                    </button>

                </div>

            </form>

        </section>
        
        
	<!-- =====================================
	     DELETE PLANT
	     ===================================== -->
	
	<section class="section">
	
	    <div class="section-head">
	        <span class="pill">Manage Plant</span>
	    </div>
	
	    <form
	        id="delete-plant-form"
	        action="<%= request.getContextPath() %>/delete-plant"
	        method="post">
	
	        <input type="hidden"
	               name="id"
	               value="<%= plant.getPlantId() %>">
	
	        <input type="hidden"
	               name="csrfToken"
	               value="<%= escapeHtml(
	                   (String) request.getAttribute("csrfToken")
	               ) %>">
	
	        <button type="submit"
	                class="btn"
	                id="delete-plant-button">
	            Delete Plant
	        </button>
	
	    </form>
	
	</section>
	        

    </div>

<%@ include file="/WEB-INF/jspf/settings-dialog.jspf" %>

</main>

<!-- =====================================
     JAVASCRIPT: EDITING INTERACTIONS
     ===================================== -->

<script>
document.addEventListener("DOMContentLoaded", function () {

    // =====================================
    // Rename plant
    // =====================================

    const editButton =
        document.getElementById("edit-name");

    const renameForm =
        document.getElementById("rename-form");

    const cancelButton =
        document.getElementById("cancel-rename");

    const nicknameInput =
        document.getElementById("nickname");

    const plantName =
        document.getElementById("plant-name");

    editButton.addEventListener("click", function () {

        renameForm.hidden = false;

        editButton.setAttribute(
            "aria-expanded", "true");

        nicknameInput.focus();
        nicknameInput.select();
    });

    cancelButton.addEventListener("click", function () {

        renameForm.reset();
        renameForm.hidden = true;

        editButton.setAttribute(
            "aria-expanded", "false");

        editButton.focus();
    });

    // =====================================
    // Edit location and personal notes
    // =====================================

    const detailsButton =
        document.getElementById("edit-details");

    const detailsForm =
        document.getElementById("details-form");

    const detailsDisplay =
        document.getElementById("details-display");

    const cancelDetails =
        document.getElementById("cancel-details");

    detailsButton.addEventListener("click", function () {

        detailsForm.hidden = false;
        detailsDisplay.hidden = true;

        detailsButton.setAttribute(
            "aria-expanded", "true");

        document.getElementById(
            "plant-location").focus();
    });

    cancelDetails.addEventListener("click", function () {

        detailsForm.reset();

        detailsForm.hidden = true;
        detailsDisplay.hidden = false;

        detailsButton.setAttribute(
            "aria-expanded", "false");

        detailsButton.focus();
    });

    // Forms submit normally to PlantProfileServlet.
    // The servlet updates MySQL and redirects
    // back to the refreshed profile.
    

	 // =====================================
	 // Confirm plant deletion
	 // =====================================
	
	 const deleteForm =
	     document.getElementById("delete-plant-form");
	
	 deleteForm.addEventListener("submit", function (event) {
	
	     const confirmed = window.confirm(
	         "Are you sure you want to delete this plant? " +
	         "This will also remove its care history and reminders."
	     );
	
	     if (!confirmed) {
	         event.preventDefault();
	     }
	 });


});
</script>

<!-- =====================================
     JAVASCRIPT: SUNSHINE / WATER EDITING + CARE CALENDAR
     ===================================== -->

<script>
document.addEventListener("DOMContentLoaded", function () {

    // =====================================
    // Edit sunshine and water
    // =====================================

    const careButton  = document.getElementById("edit-care");
    const careForm    = document.getElementById("care-form");
    const careDisplay = document.getElementById("care-display");
    const cancelCare  = document.getElementById("cancel-care");

    careButton.addEventListener("click", function () {
        careForm.hidden = false;
        careDisplay.hidden = true;
        careButton.setAttribute("aria-expanded", "true");
        document.getElementById("care-light").focus();
    });

    cancelCare.addEventListener("click", function () {
        careForm.reset();
        careForm.hidden = true;
        careDisplay.hidden = false;
        careButton.setAttribute("aria-expanded", "false");
        careButton.focus();
    });

    // =====================================
    // Care calendar (completed + upcoming tasks)
    // =====================================

    // Every care task for this plant: t = type, d = due date,
    // c = day it was completed ("" if still open).
    const CARE_DATA = [
<%
    if (plantCalendar != null) {
        for (int i = 0; i < plantCalendar.size(); i++) {
            String[] row = plantCalendar.get(i);
%>
        { t: "<%= escapeHtml(row[0]) %>", d: "<%= escapeHtml(row[1]) %>", c: "<%= escapeHtml(row[2]) %>" }<%= i < plantCalendar.size() - 1 ? "," : "" %>
<%
        }
    }
%>
    ];

    const MONTHS = ["January", "February", "March", "April", "May",
                    "June", "July", "August", "September", "October",
                    "November", "December"];

    const DROP = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3S5.5 10.2 5.5 14.8a6.5 6.5 0 0 0 13 0C18.5 10.2 12 3 12 3z" fill="#4AA8F0"/><path d="M9 15a3.2 3.2 0 0 0 2.6 3.1" stroke="#fff" stroke-width="1.6" fill="none" stroke-linecap="round" opacity=".7"/></svg>';
    const LEAF = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 19C5 10 10 5 20 4c0 10-5 15-14 15z" fill="#6DB85F"/><path d="M5 19L13 11" stroke="#fff" stroke-width="1.6" stroke-linecap="round"/></svg>';
    const MISSED = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 4l16 16M20 4L4 20" stroke="#F29B92" stroke-width="3" stroke-linecap="round"/></svg>';

    function iconFor(type) {
        return (type === "water" || type === "mist") ? DROP : LEAF;
    }

    function pad(n) { return (n < 10 ? "0" : "") + n; }

    function fmt(date) {
        return date.getFullYear() + "-" + pad(date.getMonth() + 1) +
               "-" + pad(date.getDate());
    }

    function unique(list) {
        return list.filter(function (v, i) { return list.indexOf(v) === i; });
    }

    // Index the tasks by day.
    const doneOn = {};   // day -> task types completed that day
    const dueOn  = {};   // day -> open task types due that day

    CARE_DATA.forEach(function (task) {
        if (task.c) {
            (doneOn[task.c] = doneOn[task.c] || []).push(task.t);
        } else {
            (dueOn[task.d] = dueOn[task.d] || []).push(task.t);
        }
    });

    const now = new Date();
    const todayStr = fmt(now);
    const view = { y: now.getFullYear(), m: now.getMonth() };

    function addMark(box, svg, extraClass) {
        const span = document.createElement("span");
        span.style.display = "contents";
        if (extraClass) span.className = extraClass;
        span.innerHTML = svg;   // constant icons only, no user text
        box.appendChild(span);
    }

    function renderCalendar() {

        const cal = document.getElementById("calendar");
        cal.replaceChildren();

        document.getElementById("cal-title").textContent =
            MONTHS[view.m] + " " + view.y;

        ["S", "M", "T", "W", "T", "F", "S"].forEach(function (letter) {
            const dow = document.createElement("div");
            dow.className = "dow";
            dow.textContent = letter;
            cal.appendChild(dow);
        });

        const first = new Date(view.y, view.m, 1);
        const last  = new Date(view.y, view.m + 1, 0);

        const start = new Date(first);
        start.setDate(1 - first.getDay());

        const end = new Date(last);
        end.setDate(last.getDate() + (6 - last.getDay()));

        for (const d = new Date(start); d <= end; d.setDate(d.getDate() + 1)) {

            const ds  = fmt(d);
            const out = d.getMonth() !== view.m;

            const cell = document.createElement("div");
            cell.className = "cell" + (out ? " out" : "") +
                             (ds === todayStr ? " today" : "");

            const num = document.createElement("span");
            num.className = "num";
            num.textContent = String(d.getDate());
            cell.appendChild(num);

            if (!out) {

                const done = unique(doneOn[ds] || []);
                const due  = unique(dueOn[ds] || []);
                const overdue = due.length > 0 && ds < todayStr;

                const marks = document.createElement("div");
                marks.className = "marks";

                done.forEach(function (type) { addMark(marks, iconFor(type)); });

                if (overdue) {
                    addMark(marks, MISSED, "big");
                    marks.classList.add("big");
                } else {
                    due.forEach(function (type) {
                        addMark(marks, iconFor(type), "ghost");
                    });
                }

                let label = "nothing scheduled";
                if (done.length) label = "care completed";
                else if (overdue) label = "care missed";
                else if (due.length) label = "care due";

                cell.setAttribute("role", "img");
                cell.setAttribute("aria-label",
                    MONTHS[d.getMonth()] + " " + d.getDate() + ": " + label);

                cell.appendChild(marks);
            }

            cal.appendChild(cell);
        }
    }

    // Legend under the calendar
    (function () {
        const legend = document.getElementById("legend");

        function item(svg, text, ghost) {
            const span = document.createElement("span");
            const icon = document.createElement("span");
            icon.style.display = "inline-flex";
            if (ghost) icon.style.opacity = "0.35";
            icon.innerHTML = svg;
            span.appendChild(icon);
            span.appendChild(document.createTextNode(" " + text));
            return span;
        }

        legend.appendChild(item(DROP + LEAF, "done"));
        legend.appendChild(item(DROP, "upcoming", true));
        legend.appendChild(item(MISSED, "missed"));
    })();

    document.getElementById("cal-prev").addEventListener("click", function () {
        view.m--;
        if (view.m < 0) { view.m = 11; view.y--; }
        renderCalendar();
    });

    document.getElementById("cal-next").addEventListener("click", function () {
        view.m++;
        if (view.m > 11) { view.m = 0; view.y++; }
        renderCalendar();
    });

    renderCalendar();
});
</script>

</body>
</html>
