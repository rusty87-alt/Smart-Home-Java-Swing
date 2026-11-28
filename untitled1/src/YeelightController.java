import java.io.OutputStream;
import java.net.Socket;
import java.nio.charset.StandardCharsets;


public class YeelightController {
    private static final String BULB_IP = "192.168.9.246";
    private static final int BULB_PORT = 55443;

    private static void sendCommand(String jsonCommand) {
        // Запускаем в отдельном потоке (new Thread), чтобы интерфейс Swing не зависал на доли секунды при отправке по Wi-Fi
        new Thread(() -> {
            try (Socket socket = new Socket(BULB_IP, BULB_PORT);
                 OutputStream out = socket.getOutputStream()) {

                // Yeelight требует, чтобы каждая команда заканчивалась на \r\n
                String message = jsonCommand + "\r\n";
                out.write(message.getBytes(StandardCharsets.UTF_8));
                out.flush();

                System.out.println("[Yeelight Wi-Fi] Команда успешно отправлена: " + jsonCommand);

            } catch (Exception e) {
                System.out.println("[Yeelight Ошибка] Не удалось связаться с лампочкой по IP " + BULB_IP);
                e.printStackTrace();
            }
        }).start();
    }

    // 1. Включить или выключить лампочку (true = ВКЛ, false = ВЫКЛ)
    public static void setPower(boolean turnOn) {
        String state = turnOn ? "on" : "off";
        // "smooth", 500 означает плавное зажигание/затухание за 500 миллисекунд
        String cmd = "{\"id\":1,\"method\":\"set_power\",\"params\":[\"" + state + "\",\"smooth\",500]}";
        sendCommand(cmd);
    }

    // 2. Изменить яркость (от 1 до 100%)
    public static void setBrightness(int level) {
        // Yeelight не принимает яркость 0 (для этого есть выключение), минимум 1
        int safeLevel = Math.max(1, Math.min(100, level));
        String cmd = "{\"id\":2,\"method\":\"set_bright\",\"params\":[" + safeLevel + ",\"smooth\",300]}";

        new Thread(() -> {
            try {
                Thread.sleep(150); // Ждем 150 мс, чтобы команда включения успела сработать первой
                sendCommand(cmd);
            } catch (InterruptedException e) {
                e.printStackTrace();
            }
        }).start();
    }
}
