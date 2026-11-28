import javax.swing.*;
import java.awt.*;
import java.awt.*;
import java.awt.event.ActionEvent;
import java.awt.event.ActionListener;

public class AuthFrame extends JFrame{

    public AuthFrame() {
        setTitle("Умный дом - Авторизация");
        setSize(1000, 700);
        //setExtendedState(JFrame.MAXIMIZED_BOTH);
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        setLocationRelativeTo(null);

        JPanel panel = new JPanel(new GridBagLayout());
        //panel.setBackground(new Color(245, 247, 250));
        GridBagConstraints gbc = new GridBagConstraints();
        gbc.insets = new Insets(10, 10, 10, 10);
        gbc.fill = GridBagConstraints.HORIZONTAL;

        JLabel titleLabel = new JLabel("Smart Home", SwingConstants.CENTER);
        titleLabel.setFont(new Font("Bahnschrift", Font.BOLD, 24));
        titleLabel.setForeground(new Color(151, 109, 168));
        gbc.gridx = 0; gbc.gridy = 0; gbc.gridwidth = 2;
        panel.add(titleLabel, gbc);

        JLabel userLabel = new JLabel("Логин / Email:");
        gbc.gridx = 0; gbc.gridy = 1; gbc.gridwidth = 2;
        panel.add(userLabel, gbc);
        JTextField userField = new JTextField(20);
        gbc.gridx = 0; gbc.gridy = 2; gbc.gridwidth = 2;
        panel.add(userField, gbc);

        JLabel passLabel = new JLabel("Пароль:");
        gbc.gridx = 0; gbc.gridy = 3; gbc.gridwidth = 2;
        panel.add(passLabel, gbc);
        JPasswordField passField = new JPasswordField(20);
        gbc.gridx = 0; gbc.gridy = 4; gbc.gridwidth = 2;
        panel.add(passField, gbc);

        JButton loginButton = new JButton("Войти");
        loginButton.setBackground(new Color(151, 109, 168));
        //loginButton.setForeground(Color.WHITE);
        loginButton.setFocusPainted(false);
        gbc.gridx = 0; gbc.gridy = 5; gbc.gridwidth = 2;
        panel.add(loginButton, gbc);

        JLabel orLabel = new JLabel("или", SwingConstants.CENTER);
        gbc.gridx = 0; gbc.gridy = 6; gbc.gridwidth = 2;
        panel.add(orLabel, gbc);

        JButton registerButton = new JButton("Создать аккаунт");
        gbc.gridx = 0; gbc.gridy = 7; gbc.gridwidth = 2;
        panel.add(registerButton, gbc);

        add(panel);

        loginButton.addActionListener(new ActionListener() {
            @Override
            public void actionPerformed(ActionEvent e) {
                String username = userField.getText();
                String password = new String(passField.getPassword());
                if (username.isEmpty() || password.isEmpty()){
                    JOptionPane.showMessageDialog(AuthFrame.this, "Заполните все поля!", "Ошибка", JOptionPane.ERROR_MESSAGE);
                } else {
                    String[] userData = DatabaseHandler.authenticateUser(username, password);

                    if (userData != null) {
                        String fullName = userData[0];
                        String role = userData[1];

                        JOptionPane.showMessageDialog(AuthFrame.this, "Добро пожаловать в Умный дом, " + fullName + "!\nВаша роль: " + role);
                        dispose();


                        MainFrame mainFrame = new MainFrame(fullName, role);
                        mainFrame.setVisible(true);
                    } else {
                        JOptionPane.showMessageDialog(AuthFrame.this, "Неверный логин или пароль!", "Ошибка доступа", JOptionPane.ERROR_MESSAGE);
                    }
                }


                }

        });

        registerButton.addActionListener(new ActionListener() {
            @Override
            public void actionPerformed(ActionEvent e) {
                setVisible(false);
                Registration reg = new Registration(AuthFrame.this);
                reg.setVisible(true);
            }
        });

    }
}
