import javax.swing.*;
import java.awt.*;
import java.awt.event.ActionEvent;
import java.awt.event.ActionListener;

public class Registration extends JFrame {
    private AuthFrame authFrame;
    public Registration(AuthFrame authFrame) {
        this.authFrame = authFrame;
        setTitle("Умный дом - Регистрация");
        setSize(1000, 700);
        //setExtendedState(JFrame.MAXIMIZED_BOTH);
        setDefaultCloseOperation(JFrame.DISPOSE_ON_CLOSE);
        setLocationRelativeTo(null);

        JPanel panel = new JPanel(new GridBagLayout());
        //panel.setBackground(new Color(245, 247, 250));
        GridBagConstraints gbc = new GridBagConstraints();
        gbc.insets = new Insets(10, 10, 10, 10);
        gbc.fill = GridBagConstraints.HORIZONTAL;

        JLabel titleLabel = new JLabel("Smart Home. Создание аккаунта", SwingConstants.CENTER);
        titleLabel.setFont(new Font("Bahnschrift", Font.BOLD, 20));
        titleLabel.setForeground(new Color(151, 109, 168));
        gbc.gridx = 0; gbc.gridy = 0; gbc.gridwidth = 2;
        panel.add(titleLabel, gbc);

        JLabel userLabel = new JLabel("Введите имя:");
        gbc.gridx = 0; gbc.gridy = 1; gbc.gridwidth = 2;
        panel.add(userLabel, gbc);
        JTextField userField = new JTextField(20);
        gbc.gridx = 0; gbc.gridy = 2; gbc.gridwidth = 2;
        panel.add(userField, gbc);

        JLabel loginLabel = new JLabel("Придумайте логин / Укажите Email:");
        gbc.gridx = 0; gbc.gridy = 3; gbc.gridwidth = 2;
        panel.add(loginLabel, gbc);
        JTextField loginField = new JTextField(20);
        gbc.gridx = 0; gbc.gridy = 4; gbc.gridwidth = 2;
        panel.add(loginField, gbc);

        JLabel passLabel = new JLabel("Придумайте пароль:");
        gbc.gridx = 0; gbc.gridy = 5; gbc.gridwidth = 2;
        panel.add(passLabel, gbc);
        JPasswordField passField = new JPasswordField(20);
        gbc.gridx = 0; gbc.gridy = 6; gbc.gridwidth = 2;
        panel.add(passField, gbc);

        JButton regButton = new JButton("Создать аккаунт");
        regButton.setBackground(new Color(151, 109, 168));
        gbc.gridx = 0; gbc.gridy = 7; gbc.gridwidth = 1;
        panel.add(regButton, gbc);

        JButton backButton = new JButton("Назад");
        gbc.gridx = 1; gbc.gridy = 7; gbc.gridwidth = 1;
        panel.add(backButton, gbc);

        add(panel);

        regButton.addActionListener(new ActionListener() {
            @Override
            public void actionPerformed(ActionEvent e) {
                String username = userField.getText();
                String logIn = loginField.getText();
                String password = new String(passField.getPassword());

                if (username.isEmpty() || logIn.isEmpty() || password.isEmpty()){
                    JOptionPane.showMessageDialog(Registration.this, "Заполните все поля!", "Ошибка", JOptionPane.ERROR_MESSAGE);
                } else {
                    boolean isRegistered = DatabaseHandler.registerUser(username, logIn, password);
                    if (isRegistered) {
                        JOptionPane.showMessageDialog(Registration.this, "Аккаунт успешно сохранен!");
                        dispose();
                        Registration.this.authFrame.setVisible(true);
                    } else {
                        JOptionPane.showMessageDialog(Registration.this, "Ошибка регистрации! Возможно, этот логин уже занят.", "Ошибка БД", JOptionPane.ERROR_MESSAGE);
                    }
                }
            }
        });

        backButton.addActionListener(e -> {
            dispose();
            Registration.this.authFrame.setVisible(true);
        });


    }}

