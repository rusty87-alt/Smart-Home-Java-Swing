import com.formdev.flatlaf.FlatLaf;
import com.formdev.flatlaf.FlatPropertiesLaf;
import com.formdev.flatlaf.themes.FlatMacDarkLaf;
import javax.swing.*;
import java.awt.*;
import java.io.InputStream;

public class Main {
    public static void main(String[] args) {

        try {
            InputStream themeStream = Main.class.getResourceAsStream("/MySmartHomeTheme.properties");
            if (themeStream != null) {
                FlatLaf.setup(new FlatPropertiesLaf("SmartHome Custom", themeStream));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }


        SwingUtilities.invokeLater(() -> {
            AuthFrame frame = new AuthFrame();
            frame.setVisible(true);
        });
    }
}
