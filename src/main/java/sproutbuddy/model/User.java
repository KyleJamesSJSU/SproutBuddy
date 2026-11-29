package sproutbuddy.model;


public class User {

    private int id;
    private String username;
    private int streakDays;

    public User(int id, String username) {
        this(id, username, 0);
    }

    public User(int id, String username, int streakDays) {
        this.id = id;
        this.username = username;
        this.streakDays = streakDays;
    }

    public int getId() {
        return id;
    }

    public String getUsername() {
        return username;
    }

    public int getStreakDays() {
        return streakDays;
    }
}
