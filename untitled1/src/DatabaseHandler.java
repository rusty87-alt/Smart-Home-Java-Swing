import java.sql.*;
public class DatabaseHandler {
    private static final String URL = "jdbc:postgresql://localhost:5432/smart_home?characterEncoding=UTF-8";
    private static final String USER = "postgres";
    private static final String PASSWORD = "1306";

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }

    public static boolean registerUser(String fullName, String login, String password){
        String sql = "INSERT INTO USERS (ФИО, Логин, Пароль) VALUES (?, ?, ?)";

        try (Connection conn = getConnection();
        PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, fullName);
            pstmt.setString(2, login);
            pstmt.setString(3, password);

            int rowsAffected = pstmt.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            if ("23505".equals(e.getSQLState())) {
                System.out.println("Ошибка БД: этот логин занят");
            } else {
                e.printStackTrace();
            }
            return false;
        }
    }
    public static String[] authenticateUser(String login, String password) {
        String sql = "SELECT ФИО, Роль FROM Users WHERE Логин = ? AND Пароль = ?";

        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, login);
            pstmt.setString(2, password);

            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                String fullName = rs.getString("ФИО");
                String role = rs.getString("Роль");
                return new String[]{fullName, role};
            }
            return null;

        } catch (SQLException e) {
            e.printStackTrace();
            return null;
        }
    }

public static void updateDeviceStatus(String deviceName, String newStatus) {
        String sql = "update Devices set Статус = ? where Название = ?";

        try(Connection conn = getConnection();
        PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, newStatus);
            pstmt.setString(2, deviceName);


            int rows = pstmt.executeUpdate();
            if (rows > 0) {
                System.out.println("Статус '" + deviceName + "' изменен на '"  + newStatus + "'. Триггер сработал!");
            } else {
                System.out.println("[БД Ошибка] Устройство '" + deviceName + "' не найдено.");
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }
}

    public static String getDeviceStatus(String deviceName) {
        String sql = "SELECT Статус FROM Devices WHERE TRIM(Название) ILIKE TRIM(?)";

        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, deviceName);
            ResultSet rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getString("Статус");
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }
        return "НЕИЗВЕСТНО";
    }

    public static void addNewDevice(String deviceName, String deviceModel, String deviceStatus, int devType, int devRoom){
        String sql = "INSERT INTO Devices (Название, Модель, Статус, Тип_устройства_id, Комната_id) values (?, ?, ?, ?, ?)";

        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, deviceName);
            pstmt.setString(2, deviceModel);
            pstmt.setString(3, deviceStatus);
            pstmt.setInt(4, devType);
            pstmt.setInt(5, devRoom);

            int rows = pstmt.executeUpdate();

            if (rows > 0) {
                System.out.println("Устройство '" + deviceName + "' успешно добавлено.");
            } else {
                System.out.println("[БД Ошибка] Устройство '" + deviceName + "' не было добавлено.");
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

            }
    public static void addNewUser(String name, String login, String password, String role){
        String sql = "INSERT INTO Users (ФИО, Логин, Пароль, Роль) values (?, ?, ?, ?)";

        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, name);
            pstmt.setString(2, login);
            pstmt.setString(3, password);
            pstmt.setString(4, role);

            int rows = pstmt.executeUpdate();

            if (rows > 0) {
                System.out.println("Новый пользователь '" + name + "' успешно добавлен. ");
            } else {
                System.out.println("[БД Ошибка] Пользователь '" + name + "' не был добавлен.");
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

    }

        }


