package sproutbuddy.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
import sproutbuddy.model.CareTask;
import sproutbuddy.util.DBConnection;

public class CareTaskDAO {
    public List<CareTask> getOpenTasksForUser(int userId) throws Exception {
        List<CareTask> tasks = new ArrayList<>();
        String sql = "SELECT t.task_id, p.nickname, s.common_name, t.task_type, "
        		+ "t.due_date, COALESCE(ct.interval_days, 0) AS interval_days FROM care_tasks t "
                + "JOIN user_plants p ON p.plant_id = t.plant_id "
                + "JOIN plant_species s ON s.species_id = p.species_id "
                + "LEFT JOIN care_templates ct ON ct.species_id = p.species_id "
                + "AND ct.task_type = t.task_type "
                + "WHERE p.user_id = ? AND t.completed_at IS NULL "
                + "ORDER BY t.due_date, p.nickname, t.task_type";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, userId);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    tasks.add(new CareTask(resultSet.getInt("task_id"),
                            resultSet.getString("nickname"),
                            resultSet.getString("common_name"),
                            resultSet.getString("task_type"),
                            resultSet.getDate("due_date"),
                            resultSet.getInt("interval_days")));
                }
            }
        }
        return tasks;
    }

    public void completeTask(int taskId, int userId) throws Exception {
        String sql = "UPDATE care_tasks t JOIN user_plants p ON p.plant_id = t.plant_id "
                + "SET t.completed_at = CURRENT_TIMESTAMP "
                + "WHERE t.task_id = ? AND p.user_id = ? AND t.completed_at IS NULL";
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, taskId);
            statement.setInt(2, userId);
            if (statement.executeUpdate() != 1) {
                throw new IllegalArgumentException("Care task was not found or is already complete.");
            }
        }
    }

	/**
	 * Retrieves all incomplete care reminders for one plant.
	 *
	 * Verifies plant ownership using the authenticated user ID.
	 * Does not modify reminders or scheduling.
	 */
	public List<CareTask> getOpenTasksForPlant(
	        int plantId, int userId) throws Exception {
	
	    List<CareTask> tasks = new ArrayList<>();
	
	    String sql =
	        "SELECT t.task_id, p.nickname, "
	      + "s.common_name, t.task_type, "
	      + "t.due_date, COALESCE(ct.interval_days, 0) AS interval_days "
	      + "FROM care_tasks t "
	      + "JOIN user_plants p "
	      + "ON p.plant_id = t.plant_id "
	      + "JOIN plant_species s "
	      + "ON s.species_id = p.species_id "
	      + "LEFT JOIN care_templates ct "
	      + "ON ct.species_id = p.species_id "
	      + "AND ct.task_type = t.task_type "
	      + "WHERE t.plant_id = ? "
	      + "AND p.user_id = ? "
	      + "AND t.completed_at IS NULL "
	      + "ORDER BY t.due_date, t.task_type";
	
	    try (Connection con = DBConnection.getConnection();
	         PreparedStatement stmt = con.prepareStatement(sql)) {
	
	        stmt.setInt(1, plantId);
	        stmt.setInt(2, userId);
	
	        try (ResultSet rs = stmt.executeQuery()) {
	
	            while (rs.next()) {
	
	                CareTask task = new CareTask(
	                    rs.getInt("task_id"),
	                    rs.getString("nickname"),
	                    rs.getString("common_name"),
	                    rs.getString("task_type"),
	                    rs.getDate("due_date"),
	                    rs.getInt("interval_days")
	                );
	
	                tasks.add(task);
	            }
	        }
	    }
	
	    return tasks;
	}

	/**
	 * Every care task for one plant (open and completed), for the
	 * plant profile calendar. Each row is
	 * {taskType, dueDate, completedDate} as yyyy-MM-dd text;
	 * completedDate is "" while the task is still open.
	 *
	 * Verifies plant ownership using the authenticated user ID.
	 */
	public List<String[]> getCalendarEntriesForPlant(
	        int plantId, int userId) throws Exception {

	    List<String[]> entries = new ArrayList<>();

	    String sql =
	        "SELECT t.task_type, t.due_date, DATE(t.completed_at) AS done_on "
	      + "FROM care_tasks t "
	      + "JOIN user_plants p ON p.plant_id = t.plant_id "
	      + "WHERE t.plant_id = ? AND p.user_id = ? "
	      + "ORDER BY t.due_date, t.task_type";

	    try (Connection con = DBConnection.getConnection();
	         PreparedStatement stmt = con.prepareStatement(sql)) {

	        stmt.setInt(1, plantId);
	        stmt.setInt(2, userId);

	        try (ResultSet rs = stmt.executeQuery()) {
	            while (rs.next()) {
	                java.sql.Date done = rs.getDate("done_on");
	                entries.add(new String[] {
	                    rs.getString("task_type"),
	                    rs.getDate("due_date").toString(),
	                    done == null ? "" : done.toString()
	                });
	            }
	        }
	    }

	    return entries;
	}
	public void addCustomReminder(
	        int userId,
	        int plantId,
	        String taskType,
	        java.time.LocalDate dueDate) throws Exception {

	    String sql =
	        "INSERT INTO care_tasks (plant_id, task_type, due_date) "
	      + "SELECT plant_id, ?, ? FROM user_plants "
	      + "WHERE plant_id = ? AND user_id = ?";

	    try (Connection con = DBConnection.getConnection();
	         PreparedStatement stmt = con.prepareStatement(sql)) {

	        stmt.setString(1, taskType);
	        stmt.setDate(2, java.sql.Date.valueOf(dueDate));
	        stmt.setInt(3, plantId);
	        stmt.setInt(4, userId);

	        if (stmt.executeUpdate() != 1) {
	            throw new IllegalArgumentException("Plant not found.");
	        }
	    }
	}
}
