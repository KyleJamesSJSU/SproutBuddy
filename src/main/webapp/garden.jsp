
<%@ page contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" %>

<%@ page import="java.util.List" %>
<%@ page import="java.util.Collections" %>
<%@ page import="sproutbuddy.model.User" %>
<%@ page import="sproutbuddy.model.UserPlant" %>
<%@ page import="sproutbuddy.model.CareTask" %>
<%@ page import="java.time.LocalDate" %>

<%!
    // Escape database text before displaying it in HTML.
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
    // Retrieve the plants provided by GardenServlet.
    @SuppressWarnings("unchecked")
    List<UserPlant> plants =
        (List<UserPlant>) request.getAttribute("plants");
    @SuppressWarnings("unchecked")
    List<User> friends =
        (List<User>) request.getAttribute("friends");
    if (friends == null) {
        friends = Collections.emptyList();
    }

    // The page should only be accessed through GardenServlet.
    if (plants == null) {
        response.sendError(
            javax.servlet.http.HttpServletResponse.SC_NOT_FOUND,
            "Garden not found."
        );
        return;
    }

    String contextPath = request.getContextPath();

    // Open care tasks (reminders) provided by GardenServlet.
    @SuppressWarnings("unchecked")
    List<CareTask> careTasks =
        (List<CareTask>) request.getAttribute("careTasks");

    if (careTasks == null) {
        careTasks = new java.util.ArrayList<CareTask>();
    }

    String reminderCsrf = (String) request.getAttribute("csrfToken");
    LocalDate today = LocalDate.now();
%>

<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1, viewport-fit=cover">

    <meta name="theme-color" content="#DDF7F0" data-seasonal>

    <title>Your Garden | SproutBuddy</title>

    <link rel="preconnect"
          href="https://fonts.googleapis.com">

    <link rel="preconnect"
          href="https://fonts.gstatic.com"
          crossorigin>

    <link
        href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700&display=swap"
        rel="stylesheet">

    <link rel="stylesheet"
          href="<%= contextPath %>/css/auth.css">

    <link rel="stylesheet"
          href="<%= contextPath %>/css/app.css?v=friends-button-20261124">
    <link rel="stylesheet"
          href="<%= contextPath %>/css/seasons.css">

    <!-- Seasonal theme: loads in <head> so the colours are right before anything draws -->
    <script src="<%= contextPath %>/js/theme.js"></script>

    <style>
        /* Garden-specific additions */

        .garden-empty {
            text-align: center;
            padding: 32px 16px;
        }

        .garden-empty p {
            margin-bottom: 16px;
        }

        .garden-actions {
            display: flex;
            justify-content: center;
            margin-top: 18px;
        }

        .garden-plant-photo {
            display: flex;
            align-items: center;
            justify-content: center;
            width: 100%;
            min-height: 160px;
            font-size: 64px;
        }

        .garden-plant-photo img {
            max-width: 100%;
            max-height: 220px;
            object-fit: contain;
        }

        .garden-plant-species {
            font-size: 13px;
            opacity: 0.75;
        }

        .garden-plant-status {
            font-size: 13px;
        }

        .garden-tab-message {
            text-align: center;
            padding: 24px 16px;
        }

        [hidden] {
            display: none !important;
        }
        /* Reminders header */
		.reminder-header {
		    display: flex;
		    align-items: center;
		    justify-content: space-between;
		    gap: 16px;
		    margin-bottom: 20px;
		}
		
		.reminder-header h2 {
		    margin: 0;
		    font-size: 22px;
		    font-weight: 700;
		}
		
		/* Circular Add Reminder button */
		.add-reminder-btn {
		    width: 48px;
		    height: 48px;
		    min-width: 48px;
		
		    display: flex;
		    align-items: center;
		    justify-content: center;
		
		    border: none;
		    border-radius: 50%;
		
		    background-color: var(--accent);
		    color: var(--text);
		
		    font-size: 32px;
		    font-weight: 400;
		    line-height: 1;
		
		    cursor: pointer;
		
		    transition: background-color 0.2s ease,
		                transform 0.2s ease;
		}
		
		.add-reminder-btn:hover {
		    filter: brightness(0.95);
		    transform: scale(1.05);
		}
		
		.add-reminder-btn:active {
		    transform: scale(0.95);
		}
		
		.add-reminder-btn:focus-visible {
		    outline: 3px solid var(--text);
		    outline-offset: 3px;
		}
    </style>
</head>

<body>

<main class="app-screen">

    <!-- =====================================
         TOP NAVIGATION
         ===================================== -->

    <header class="topbar">

        <button class="icon-btn"
                id="btn-settings"
                type="button"
                aria-label="Settings">
        </button>

        <button class="avatar-btn"
		        id="btn-account"
		        type="button"
		        aria-label="Account"
		        aria-controls="account-dialog"
		        aria-expanded="false">
		    <%= escapeHtml(
		        ((sproutbuddy.model.User)
		            request.getAttribute("currentUser"))
		            .getUsername().substring(0, 1).toUpperCase()
		    ) %>
		</button>

    </header>

    <!-- Default tab is Reminders -->
    <h1 class="page-title" id="page-title">
        Reminders
    </h1>

    <section class="card">

        <!-- =====================================
             GARDEN TAB
             ===================================== -->

        <div class="panel"
             id="panel-garden"
             role="tabpanel"
             aria-labelledby="tab-garden"
             hidden>

            <% if (plants.isEmpty()) { %>

                <!-- Empty garden -->
                <div class="garden-empty">

                    <p>
                        You don't have any plants yet!
                    </p>

                    <p>
                        Start growing your garden by
                        adding your first plant.
                    </p>

                    <div class="garden-actions">

                        <a class="btn"
                           href="<%= contextPath %>/add-plant">
                            Browse Plant Catalog
                        </a>

                    </div>

                </div>

            <% } else { %>

                <!-- Plant carousel -->
                <div class="carousel-wrap">

                    <button class="arrow"
                            id="prev"
                            type="button"
                            aria-label="Previous plant">
                        &#8592;
                    </button>

                    <div class="carousel" id="carousel">

                        <% for (UserPlant plant : plants) { %>

                            <a class="slide"
                               href="<%= contextPath %>/plant-profile?id=<%= plant.getPlantId() %>">

                                <!-- Plant photo placeholder -->
                                <div class="garden-plant-photo">
                                    &#127793;
                                </div>

                                <!-- Plant nickname -->
                                <span class="plant-name">
                                    <%= escapeHtml(
                                        plant.getNickname()
                                    ) %>
                                </span>

                                <!-- Species -->
                                <span class="garden-plant-species">
                                    <%= escapeHtml(
                                        plant.getSpecies() == null
                                            ? ""
                                            : plant.getSpecies()
                                                   .getScientificName()
                                    ) %>
                                </span>

                                <!-- Care status placeholder -->
                                <span class="plant-status ok">
                                    View plant details
                                </span>

                            </a>

                        <% } %>

                    </div>

                    <button class="arrow"
                            id="next"
                            type="button"
                            aria-label="Next plant">
                        &#8594;
                    </button>

                </div>

                <!-- Carousel indicators -->
                <div class="dots" id="dots">

                    <% for (int i = 0; i < plants.size(); i++) { %>
                        <span class="dot"></span>
                    <% } %>

                </div>

                <div class="garden-actions">

                    <a class="btn"
                       href="<%= contextPath %>/add-plant">
                        Add Another Plant
                    </a>

                </div>

            <% } %>

        </div>

        <!-- =====================================
             REMINDERS TAB
             ===================================== -->
        <div class="panel"
			   id="panel-reminders"
			   role="tabpanel"
			   aria-labelledby="tab-reminders">

        <div class="reminder-header">
		    <h2>My Reminders</h2>
		
		    <button type="button"
		            class="add-reminder-btn"
		            aria-label="Add Reminder"
		            title="Add Reminder"
		            onclick="document.getElementById('addReminderForm').hidden =
		                !document.getElementById('addReminderForm').hidden">
		        +
		    </button>
		</div>
		
		<div id="addReminderForm" hidden
		     style="margin: 20px 0; padding: 20px; background: #f0f8f1; border-radius: 12px;">
		
		    <h3>Create a Reminder</h3>
		
		    <form method="post"
		          action="<%= contextPath %>/reminders">
		
		        <input type="hidden" name="action" value="add">
		
		        <input type="hidden"
		               name="csrfToken"
		               value="<%= escapeHtml(reminderCsrf) %>">
		
		        <label for="reminderPlant">Select Plant</label>
		        <select id="reminderPlant" name="plantId" required
		                style="display:block; width:100%; margin:8px 0 16px; padding:10px;">
		            <% for (UserPlant plant : plants) { %>
		                <option value="<%= plant.getPlantId() %>">
		                    <%= escapeHtml(plant.getNickname()) %>
		                </option>
		            <% } %>
		        </select>
		
		        <label for="reminderType">Care Activity</label>
		        <select id="reminderType" name="taskType" required
		                style="display:block; width:100%; margin:8px 0 16px; padding:10px;">
		            <option value="water">Water</option>
		            <option value="fertilize">Fertilize</option>
		            <option value="prune">Prune</option>
		            <option value="repot">Repot</option>
		            <option value="mist">Mist</option>
		        </select>
		
		        <label for="reminderDate">Reminder Date</label>
		        <input type="date"
		               id="reminderDate"
		               name="dueDate"
		               min="<%= today %>"
		               required
		               style="display:block; width:100%; margin:8px 0 16px; padding:10px; box-sizing:border-box;">
		
		        <button type="submit" class="btn"
		                <%= plants.isEmpty() ? "disabled" : "" %>>
		            Save Reminder
		        </button>
		
		    </form>
		</div>

            <% if (careTasks.isEmpty()) { %>

                <div class="garden-tab-message">

                    <% if (plants.isEmpty()) { %>

                        <h2>No reminders yet</h2>

                        <p>
                            Add a plant to start getting
                            care reminders.
                        </p>

                        <div class="garden-actions">
                            <a class="btn"
                               href="<%= contextPath %>/add-plant">
                                Add a Plant
                            </a>
                        </div>

                    <% } else { %>

                        <h2>You&#39;re all caught up!</h2>

                        <p>
                            Your plants have no open reminders.
                        </p>

                    <% } %>

                </div>

            <% } else { %>

                <div class="panel-head">
                    <h2>Care reminders</h2>
                    <p>
                        <%= careTasks.size() %>
                        <%= careTasks.size() == 1 ? "task" : "tasks" %>
                        to do
                    </p>
                </div>

                <div style="height: 14px;"></div>

                <%
                    String[] groupLabels = { "Overdue", "Due today", "Upcoming" };
                    int lastGroup = -1;

                    for (CareTask task : careTasks) {

                        LocalDate due = task.getDueDate().toLocalDate();

                        // 0 = overdue, 1 = due today, 2 = later
                        int group = due.isBefore(today) ? 0
                                  : (due.isEqual(today) ? 1 : 2);

                        if (group != lastGroup) {
                            if (lastGroup != -1) {
                %>
                </ul>
                <%
                            }
                %>
                <p class="list-label"><%= groupLabels[group] %></p>
                <ul class="reminder-list">
                <%
                            lastGroup = group;
                        }

                        String dueText;
                        if (group == 0) {
                            dueText = "Overdue since " + due.format(
                                java.time.format.DateTimeFormatter.ofPattern(
                                    "MMM d", java.util.Locale.US));
                        } else if (group == 1) {
                            dueText = "Due today";
                        } else {
                            dueText = "Due " + due.format(
                                java.time.format.DateTimeFormatter.ofPattern(
                                    "MMM d", java.util.Locale.US));
                        }

                        boolean dropIcon =
                            "water".equals(task.getTaskType())
                            || "mist".equals(task.getTaskType());
                %>

                    <li class="reminder<%= group == 0 ? " overdue" : "" %>">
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
                                    <% if (task.getIntervalDays() > 0) { %>
    									Every <%= task.getIntervalDays() %>
    									<%= task.getIntervalDays() == 1 ? "day" : "days" %>
    									&middot;
									<% } else { %>
									    Custom reminder &middot;
									<% } %>
									<%= dueText %>
                                </span>
                            </span>

                            <form class="reminder-form"
                                  method="post"
                                  action="<%= contextPath %>/reminders">

                                <input type="hidden"
                                       name="taskId"
                                       value="<%= task.getTaskId() %>">

                                <input type="hidden"
                                       name="csrfToken"
                                       value="<%= escapeHtml(reminderCsrf) %>">

                                <button type="submit"
                                        class="mark-done"
                                        aria-label="Mark done: <%= escapeHtml(taskLabel(task.getTaskType())) %> for <%= escapeHtml(task.getNickname()) %>">
                                    Done
                                </button>

                            </form>

                        </div>
                    </li>

                <% } %>

                <% if (lastGroup != -1) { %>
                </ul>
                <% } %>

            <% } %>

        </div>

        <!-- =====================================
             FRIENDS TAB
             ===================================== -->

        <div class="panel"
             id="panel-friends"
             role="tabpanel"
             aria-labelledby="tab-friends"
             hidden>

            <div class="garden-tab-message">

                <div class="friends-heading">
                    <h2>Friends’ streaks</h2>
                </div>

                <p>Consecutive days completing plant care</p>
                <div class="friend-action-row">
                    <button class="friend-add-main"
                            id="friend-add-button"
                            type="button">
                        + Add friends
                    </button>
                </div>
                <div class="friend-search-panel"
                     id="friend-search-panel"
                     data-friends-url="<%= escapeHtml(contextPath + "/friends") %>"
                     data-csrf-token="<%= escapeHtml(
                         (String) request.getAttribute("csrfToken")
                     ) %>"
                     hidden="hidden">
                    <input class="friend-search"
                           id="friend-search"
                           type="search"
                           placeholder="Search people"
                           aria-label="Search people">
                    <div class="friend-matches" id="friend-matches"></div>
                    <p class="friend-search-status" id="friend-search-status"
                       role="status" aria-live="polite"></p>
                </div>
                <ul class="friend-list" id="friend-list">
                    <% for (User friend : friends) { %>
                        <li class="friend" data-user-id="<%= friend.getId() %>">
                            <div class="friend-avatar">
                                <%= escapeHtml(friend.getUsername().substring(0, 1).toUpperCase()) %>
                            </div>
                            <div class="friend-main">
                                <div class="friend-name"><%= escapeHtml(friend.getUsername()) %></div>
                                <div class="friend-last">Current plant-care streak</div>
                            </div>
                            <span class="streak-badge"><%= friend.getStreakDays() %>
                                <%= friend.getStreakDays() == 1 ? "day" : "days" %> streak</span>
                        </li>
                    <% } %>
                </ul>

            </div>

        </div>

        <!-- =====================================
             BOTTOM NAVIGATION TABS
             ===================================== -->

        <nav class="tabs"
             role="tablist"
             aria-label="Sections">

            <button type="button"
                    role="tab"
                    id="tab-garden"
                    data-tab="garden"
                    aria-selected="false">
                garden
            </button>

            <button type="button"
                    role="tab"
                    id="tab-reminders"
                    data-tab="reminders"
                    aria-selected="true">
                reminders
            </button>

            <button type="button"
                    role="tab"
                    id="tab-friends"
                    data-tab="friends"
                    aria-selected="false">
                friends
            </button>

        </nav>

    </section>


	<!-- =====================================
	     ACCOUNT POPUP
	     ===================================== -->
	
	<div id="account-dialog"
	     class="sheet-backdrop"
	     hidden>
	
	    <div class="sheet"
	         role="dialog"
	         aria-modal="true"
	         aria-labelledby="account-title">
	
	        <div class="sheet-handle"></div>
	
	        <h2 class="sheet-title" id="account-title">
	            Account
	        </h2>
	
	        <div class="sheet-form">
	
	            
				<!-- Edit Account Form -->
				<form action="<%= contextPath %>/account"
				      method="post"
				      class="sheet-form">
				
				    <input type="hidden"
				           name="csrfToken"
				           value="<%= escapeHtml(
				               (String) request.getAttribute("csrfToken")
				           ) %>">
				
				    <div class="field">
				
				        <label for="account-username">
				            Username
				        </label>
				
				        <input type="text"
				               id="account-username"
				               name="username"
				               maxlength="50"
				               required
				               value="<%= escapeHtml(
				                   (String) request.getAttribute("accountUsername")
				               ) %>">
				
				    </div>
				
				    <div class="field">
				
				        <label for="account-email">
				            Email
				        </label>
				
				        <input type="email"
				               id="account-email"
				               name="email"
				               maxlength="100"
				               required
				               value="<%= escapeHtml(
				                   (String) request.getAttribute("accountEmail")
				               ) %>">
				
				    </div>
				
				    <button type="submit"
				            class="btn btn-block">
				        Save Changes
				    </button>
				
				</form>

	
	            <form action="<%= contextPath %>/logout"
	                  method="post">
	
	                <input type="hidden"
	                       name="csrfToken"
	                       value="<%= escapeHtml(
	                           (String) request.getAttribute("csrfToken")
	                       ) %>">
	
	                <button type="submit"
	                        class="btn btn-block btn-outline">
	                    Log Out
	                </button>
	
	            </form>
	
	            <button type="button"
	                    class="btn btn-block"
	                    id="close-account">
	                Close
	            </button>
	
	        </div>
	    </div>
	</div>

<%@ include file="/WEB-INF/jspf/settings-dialog.jspf" %>

</main>

<!-- =====================================
     JAVASCRIPT: TABS AND CAROUSEL
     ===================================== -->

<script>
document.addEventListener("DOMContentLoaded", function () {

    // =====================================
    // Tab navigation
    // =====================================

    const titles = {
        garden: "Your Garden",
        reminders: "Reminders",
        friends: "Friends"
    };

    const tabs = document.querySelectorAll(".tabs button");
    const addFriendButton = document.getElementById("friend-add-button");
    const friendList = document.getElementById("friend-list");
    const friendSearchPanel = document.getElementById("friend-search-panel");
    const friendSearch = document.getElementById("friend-search");
    const friendMatches = document.getElementById("friend-matches");
    const friendSearchStatus = document.getElementById("friend-search-status");
    const friendsUrl = friendSearchPanel.dataset.friendsUrl;
    const csrfToken = friendSearchPanel.dataset.csrfToken;
    let searchRequest = 0;

    const panels = {
        garden: document.getElementById("panel-garden"),
        reminders: document.getElementById("panel-reminders"),
        friends: document.getElementById("panel-friends")
    };

    function showTab(name) {

        if (!panels[name]) {
            name = "reminders";
        }

        tabs.forEach(function (tab) {
            const selected = tab.dataset.tab === name;
            tab.setAttribute("aria-selected", String(selected));
        });

        Object.keys(panels).forEach(function (key) {
            panels[key].hidden = key !== name;
        });

        document.getElementById("page-title").textContent =
            titles[name];

        document.title = titles[name] + " | SproutBuddy";

        history.replaceState(null, "", "#" + name);

        if (name === "garden") {
            updateCarousel();
        }
    }

    tabs.forEach(function (tab) {
        tab.addEventListener("click", function () {
            showTab(tab.dataset.tab);
        });
    });

    if (addFriendButton) {
        addFriendButton.addEventListener("click", function () {
            friendSearchPanel.hidden = !friendSearchPanel.hidden;
            if (!friendSearchPanel.hidden) {
                friendSearch.value = "";
                renderFriendMatches();
                friendSearch.focus();
            }
        });
    }

    function showFriendError(message) {
        friendSearchStatus.textContent = message;
    }

    function addFriendToList(user) {
        if (friendList.querySelector('[data-user-id="' + user.id + '"]')) return;

        const item = document.createElement("li");
        item.className = "friend";
        item.dataset.userId = user.id;

        const avatar = document.createElement("div");
        avatar.className = "friend-avatar";
        avatar.textContent = user.username.charAt(0).toUpperCase();

        const main = document.createElement("div");
        main.className = "friend-main";
        const name = document.createElement("div");
        name.className = "friend-name";
        name.textContent = user.username;
        const description = document.createElement("div");
        description.className = "friend-last";
        description.textContent = "Current plant-care streak";
        main.append(name, description);

        const badge = document.createElement("span");
        badge.className = "streak-badge";
        const streakDays = Number.isInteger(user.streakDays)
            ? user.streakDays
            : 0;
        badge.textContent = streakDays + " day"
            + (streakDays === 1 ? "" : "s") + " streak";

        item.append(avatar, main, badge);
        friendList.append(item);
    }

    async function renderFriendMatches() {
        if (!friendMatches || !friendSearch) return;

        const requestId = ++searchRequest;
        friendSearchStatus.textContent = "Searching users…";
        friendMatches.replaceChildren();
        try {
            const response = await fetch(friendsUrl + "?query="
                    + encodeURIComponent(friendSearch.value.trim()), {
                headers: { Accept: "application/json" }
            });
            const users = await response.json();
            if (requestId !== searchRequest) return;
            if (!response.ok) {
                throw new Error(users.error || "Unable to search users.");
            }

            friendSearchStatus.textContent = users.length
                ? users.length + " users found"
                : "No users found.";

            users.forEach(function (user) {
                const row = document.createElement("div");
                row.className = "friend-match";
                row.dataset.userId = user.id;

                const username = document.createElement("strong");
                username.textContent = user.username;

                const addButton = document.createElement("button");
                addButton.type = "button";
                addButton.className = "friend-add";
                addButton.textContent = "Add";
                addButton.addEventListener("click", async function () {
                    addButton.disabled = true;
                    try {
                        const addResponse = await fetch(friendsUrl, {
                            method: "POST",
                            headers: {
                                "Content-Type": "application/x-www-form-urlencoded",
                                Accept: "application/json"
                            },
                            body: new URLSearchParams({
                                userId: String(user.id),
                                csrfToken: csrfToken
                            })
                        });
                        const added = await addResponse.json();
                        if (!addResponse.ok) {
                            throw new Error(added.error || "Unable to connect user.");
                        }

                        addFriendToList(added);
                        addButton.replaceWith(document.createTextNode("Added"));
                    } catch (error) {
                        showFriendError(error.message);
                        addButton.disabled = false;
                    }
                });

                row.append(username, addButton);
                friendMatches.append(row);
            });
        } catch (error) {
            if (requestId === searchRequest) {
                showFriendError(error.message);
            }
        }
    }

    if (friendSearch) {
        friendSearch.addEventListener("input", renderFriendMatches);
    }

    // =====================================
    // Garden carousel
    // =====================================

    const carousel = document.getElementById("carousel");
    const prev = document.getElementById("prev");
    const next = document.getElementById("next");
    const dots = document.querySelectorAll("#dots .dot");

    function updateCarousel() {

        if (!carousel) return;

        const width = carousel.clientWidth;

        if (width === 0) return;

        const index = Math.round(
            carousel.scrollLeft / width
        );

        if (prev) {
            prev.disabled = index <= 0;
        }

        if (next) {
            next.disabled = index >= dots.length - 1;
        }

        dots.forEach(function (dot, i) {
            dot.classList.toggle("on", i === index);
        });
    }

    if (carousel) {

        carousel.addEventListener(
            "scroll",
            updateCarousel,
            { passive: true }
        );

        if (prev) {
            prev.addEventListener("click", function () {
                carousel.scrollBy({
                    left: -carousel.clientWidth,
                    behavior: "smooth"
                });
            });
        }

        if (next) {
            next.addEventListener("click", function () {
                carousel.scrollBy({
                    left: carousel.clientWidth,
                    behavior: "smooth"
                });
            });
        }
    }

    // =====================================
    // Initialize dashboard
    // =====================================

    showTab(location.hash.slice(1));

    window.addEventListener("hashchange", function () {
        showTab(location.hash.slice(1));
    });
    
	
	 // =====================================
	 // Account popup
	 // =====================================
	
	 const accountButton =
	     document.getElementById("btn-account");
	
	 const accountDialog =
	     document.getElementById("account-dialog");
	
	 const closeAccount =
	     document.getElementById("close-account");
	
	 accountButton.addEventListener("click", function () {
	
	     accountDialog.hidden = false;
	     accountDialog.classList.add("open");
	
	     accountButton.setAttribute("aria-expanded", "true");
	 });
	
	 function hideAccount() {
	
	     accountDialog.classList.remove("open");
	     accountDialog.hidden = true;
	
	     accountButton.setAttribute("aria-expanded", "false");
	     accountButton.focus();
	 }
	
	 closeAccount.addEventListener("click", hideAccount);
	
	 accountDialog.addEventListener("click", function (event) {
	
	     if (event.target === accountDialog) {
	         hideAccount();
	     }
	 });
	
	 document.addEventListener("keydown", function (event) {
	
	     if (event.key === "Escape" && !accountDialog.hidden) {
	         hideAccount();
	     }
	 });

	// Show account update results.
	const params = new URLSearchParams(window.location.search);

	const accountStatus = params.get("account");
	const accountMessage = params.get("message");

	if (accountStatus && accountMessage) {

	    accountDialog.hidden = false;
	    accountDialog.classList.add("open");

	    accountButton.setAttribute("aria-expanded", "true");

	    const message = document.createElement("p");
	    message.setAttribute("role", "status");
	    message.textContent = accountMessage;

	    const form = accountDialog.querySelector("form");
	    form.parentNode.insertBefore(message, form);
	};


});
</script>

</body>
</html>
