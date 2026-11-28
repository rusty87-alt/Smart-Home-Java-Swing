import javax.swing.*;
import java.awt.*;
import java.util.Arrays;

public class MainFrame extends JFrame {
    private JToggleButton livingLight;
    private JSlider livingTemp;
    private JToggleButton livingMedia;

    private JCheckBox kitchenSocket;
    private JComboBox<String> kitchenHood;

    private JToggleButton bedroomLightF;
    private JToggleButton bedroomLightS;
    private JToggleButton bedroomLightSMain;
    private JSlider bedroomBrightnessF;
    private JSlider bedroomBrightnessS;
    private JSlider bedroomBrightnessSMain;
    private JLabel bedroomCurtainsStatusF;
    private JLabel bedroomCurtainsStatusS;
    private JTabbedPane tabbedPane;
    private JToggleButton ecoToggle;
    private JToggleButton emergencyToggle;
    private JLabel geoStatusLabel;
    private JLabel safetyStatusLabel;


    public MainFrame(String fullName, String userRole) {
        setTitle("Умный дом: " + fullName + " [" + userRole + "] ");
        setSize(1000, 700);
        //setExtendedState(JFrame.MAXIMIZED_BOTH);
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        setLocationRelativeTo(null);

        tabbedPane = new JTabbedPane();
        tabbedPane.addTab("Гостиная", createLivingRoomPanel());
        tabbedPane.addTab("Кухня", createKitchenPanel());
        tabbedPane.addTab("Спальня 1", createFirstBedroomPane());
        tabbedPane.addTab("Спальня 2", createSecondBedroomPane());
        tabbedPane.addTab("Сценарии", createAutomatisationPanel());
        tabbedPane.addTab("Панель Администратора", new JScrollPane(createAdminPanel()));

        add(tabbedPane);

        applyRolePermissions(userRole);
    }

    private void applyRolePermissions(String role) {
        if ("Гость".equalsIgnoreCase(role)) {

            tabbedPane.setEnabledAt(2, false);
            tabbedPane.setTitleAt(2, "Спальня 1 🔒");

            tabbedPane.setEnabledAt(3, false);
            tabbedPane.setTitleAt(3, "Спальня 2 🔒");

            tabbedPane.setEnabledAt(4, false);
            tabbedPane.setTitleAt(4, "Сценарии 🔒");


            tabbedPane.setEnabledAt(5, false);
            tabbedPane.setTitleAt(5, "Панель Администратора 🔒");

        } else if ("Жилец".equalsIgnoreCase(role)) {
            tabbedPane.setEnabledAt(5, false);
            tabbedPane.setTitleAt(5, "Панель Администратора 🔒");

            if (ecoToggle != null) {
                ecoToggle.setEnabled(false);
                ecoToggle.setText("ЭКО-РЕЖИМ (Только Админ 🔒)");
            }

        }
    }


    private JPanel createLivingRoomPanel() {
        JPanel panel = new JPanel(new GridBagLayout());
        GridBagConstraints gbc = new GridBagConstraints();
        gbc.insets = new Insets(20, 35, 20, 35);
        gbc.fill = GridBagConstraints.HORIZONTAL;
        gbc.ipadx = 180;
        gbc.ipady = 14;


        JLabel lightLabel = new JLabel("Освещение в комнате:");
        gbc.gridx = 0;
        gbc.gridy = 0;
        panel.add(lightLabel, gbc);

        livingLight = new JToggleButton("ВЫКЛ");
        livingLight.setBackground(new Color(55, 60, 72));
        //livingLight.setForeground(Color.WHITE);
        gbc.gridx = 1;
        gbc.gridy = 0;
        panel.add(livingLight, gbc);


        JLabel mediaLabel = new JLabel("Телевизор:");
        gbc.gridx = 0;
        gbc.gridy = 1;
        panel.add(mediaLabel, gbc);

        livingMedia = new JToggleButton("ВЫКЛ");
        livingMedia.setBackground(new Color(55, 60, 72));
        //livingMedia.setForeground(Color.WHITE);
        gbc.gridx = 1;
        gbc.gridy = 1;
        panel.add(livingMedia, gbc);

        JLabel tempLabel = new JLabel("Кондиционер (22°C):");
        gbc.gridx = 0;
        gbc.gridy = 2;
        panel.add(tempLabel, gbc);

        livingTemp = new JSlider(16, 30, 22);
        livingTemp.setMajorTickSpacing(2);
        livingTemp.setPaintTicks(true);
        livingTemp.setPaintLabels(true);
        //livingTemp.setBackground(Color.WHITE);
        gbc.gridx = 1;
        gbc.gridy = 2;
        panel.add(livingTemp, gbc);

        JLabel geoLabel = new JLabel("Статус дома: ");
        gbc.gridx = 0;
        gbc.gridy = 3;
        panel.add(geoLabel, gbc);

        geoStatusLabel = new JLabel("ЕСТЬ ЛЮДИ", SwingConstants.CENTER);
        geoStatusLabel.setOpaque(true);
        geoStatusLabel.setBackground(new Color(151, 109, 168));
        //geoStatusLabel.setForeground(Color.WHITE);
        geoStatusLabel.setFont(new Font("Arial", Font.BOLD, 12));
        gbc.gridx = 1;
        gbc.gridy = 3;
        panel.add(geoStatusLabel, gbc);


        livingLight.addActionListener(e -> {
            if (livingLight.isSelected()) {
                livingLight.setText("ВКЛ");
                livingLight.setBackground(new Color(151, 109, 168));
                DatabaseHandler.updateDeviceStatus("Свет в гостиной", "ВКЛ");
            } else {
                livingLight.setText("ВЫКЛ");
                livingLight.setBackground(new Color(55, 60, 72));
                DatabaseHandler.updateDeviceStatus("Свет в гостиной", "ВЫКЛ");
            }
        });

        livingTemp.addChangeListener(e -> {
            int currentTemp = livingTemp.getValue();
            tempLabel.setText("Кондиционер (" + currentTemp + "°C):");
        });

        livingMedia.addActionListener(e -> {
            if (livingMedia.isSelected()) {
                livingMedia.setText("ВКЛ");
                livingMedia.setBackground(new Color(151, 109, 168));
                DatabaseHandler.updateDeviceStatus("Телевизор в гостиной", "ВКЛ");
            } else {
                livingMedia.setText("ВЫКЛ");
                livingMedia.setBackground(new Color(55, 60, 72));
                DatabaseHandler.updateDeviceStatus("Телевизор в гостиной", "ВЫКЛ");
            }
        });
        return panel;
    }


    private JPanel createKitchenPanel() {
        JPanel panel = new JPanel(new GridBagLayout());
        //panel.setBackground(Color.WHITE);
        GridBagConstraints gbc = new GridBagConstraints();
        gbc.insets = new Insets(20, 35, 20, 35);
        gbc.fill = GridBagConstraints.HORIZONTAL;
        gbc.ipadx = 180;
        gbc.ipady = 14;

        JLabel socketLabel = new JLabel("Умная розетка (Чайник):");
        gbc.gridx = 0;
        gbc.gridy = 0;
        panel.add(socketLabel, gbc);

        kitchenSocket = new JCheckBox("Отключено");
        //kitchenSocket.setBackground(Color.WHITE);
        gbc.gridx = 1;
        gbc.gridy = 0;
        panel.add(kitchenSocket, gbc);

        JLabel hoodLabel = new JLabel("Режим работы вытяжки");
        gbc.gridx = 0;
        gbc.gridy = 1;
        panel.add(hoodLabel, gbc);

        String[] modes = {"Выключена", "Минимум", "Интенсивный"};
        kitchenHood = new JComboBox<>(modes);
        gbc.gridx = 1;
        gbc.gridy = 1;
        panel.add(kitchenHood, gbc);

        JLabel safetyTitleLabel = new JLabel("Датчик утечки газа");
        gbc.gridx = 0;
        gbc.gridy = 2;
        panel.add(safetyTitleLabel, gbc);

        safetyStatusLabel = new JLabel("СИСТЕМА В НОРМЕ", SwingConstants.CENTER);
        safetyStatusLabel.setOpaque(true);
        safetyStatusLabel.setBackground(new Color(55, 60, 72));
        //safetyStatusLabel.setForeground(Color.WHITE);
        safetyStatusLabel.setFont(new Font("Arial", Font.BOLD, 12));
        gbc.gridx = 1;
        gbc.gridy = 2;
        panel.add(safetyStatusLabel, gbc);


        kitchenSocket.addActionListener(e -> {
            if (kitchenSocket.isSelected()) {
                kitchenSocket.setText("Питание подано");
                DatabaseHandler.updateDeviceStatus("Умная розетка", "ВКЛ");
            } else {
                kitchenSocket.setText("Отключено");
                DatabaseHandler.updateDeviceStatus("Умная розетка", "ВЫКЛ");
            }
        });

        kitchenHood.addActionListener(e -> {
            String selectedMode = (String) kitchenHood.getSelectedItem();
            System.out.println("[Кухня] Вытяжка переведена в режим: " + selectedMode);

        });
        return panel;

    }

    private JPanel createFirstBedroomPane() {
        JPanel panel = new JPanel(new GridBagLayout());
        //panel.setBackground(Color.WHITE);
        GridBagConstraints gbc = new GridBagConstraints();
        gbc.insets = new Insets(20, 35, 20, 35);
        gbc.fill = GridBagConstraints.HORIZONTAL;
        gbc.ipadx = 180;
        gbc.ipady = 14;

        JLabel lightLabel = new JLabel("Ночник (Yeelight)");
        gbc.gridx = 0;
        gbc.gridy = 0;
        panel.add(lightLabel, gbc);

        bedroomLightF = new JToggleButton("ВЫКЛ");
        bedroomLightF.setBackground(new Color(55, 60, 72));
        //bedroomLightF.setForeground(Color.WHITE);
        gbc.gridx = 1;
        gbc.gridy = 0;
        panel.add(bedroomLightF, gbc);

        JLabel brightnessLabel = new JLabel("Яркость (50%)");
        gbc.gridx = 0;
        gbc.gridy = 1;
        panel.add(brightnessLabel, gbc);

        bedroomBrightnessF = new JSlider(0, 100, 50);
        bedroomBrightnessF.setMajorTickSpacing(25);
        bedroomBrightnessF.setPaintTicks(true);
        bedroomBrightnessF.setPaintLabels(true);
        //bedroomBrightnessF.setBackground(Color.WHITE);
        bedroomBrightnessF.setEnabled(false);
        gbc.gridx = 1;
        gbc.gridy = 1;
        panel.add(bedroomBrightnessF, gbc);

        JLabel curtainsLabel = new JLabel("Умные шторы");
        gbc.gridx = 0;
        gbc.gridy = 2;
        panel.add(curtainsLabel, gbc);

        JPanel curtainsButtonsPanel = new JPanel(new GridLayout(1, 2, 5, 0));
        //curtainsButtonsPanel.setBackground(Color.WHITE);
        JButton openButton = new JButton("Открыть");
        JButton closeButton = new JButton("Закрыть");
        curtainsButtonsPanel.add(openButton);
        curtainsButtonsPanel.add(closeButton);
        gbc.gridx = 1;
        gbc.gridy = 2;
        panel.add(curtainsButtonsPanel, gbc);

        bedroomCurtainsStatusF = new JLabel("Статус штор: Открыты", SwingConstants.CENTER);
        bedroomCurtainsStatusF.setFont(new Font("Arial", Font.ITALIC, 12));
        gbc.gridx = 0;
        gbc.gridy = 3;
        gbc.gridwidth = 2;
        panel.add(bedroomCurtainsStatusF, gbc);

        bedroomLightF.addActionListener(e -> {
            if (bedroomLightF.isSelected()) {
                bedroomLightF.setText("ВКЛ");
                bedroomLightF.setBackground(new Color(151, 109, 168));
                bedroomBrightnessF.setEnabled(true);
                DatabaseHandler.updateDeviceStatus("Ночник Yeelight", "ВКЛ");
            } else {
                bedroomLightF.setText("ВЫКЛ");
                bedroomLightF.setBackground(new Color(55, 60, 72));
                bedroomBrightnessF.setEnabled(false);
                DatabaseHandler.updateDeviceStatus("Ночник Yeelight", "ВЫКЛ");
            }
        });

        bedroomBrightnessF.addChangeListener(e -> {
            int value = bedroomBrightnessF.getValue();
            brightnessLabel.setText("Яркость (" + value + "%):");
            if (!bedroomBrightnessF.getValueIsAdjusting()) {
                System.out.println("[Спальня 1] Установка яркости Yeelight на " + value + "%");
            }
        });

        openButton.addActionListener(e -> {
            bedroomCurtainsStatusF.setText("Статус штор: Открыты");
            System.out.println("[Спальня 1] Открытие штор.");
        });

        closeButton.addActionListener(e -> {
            bedroomCurtainsStatusF.setText("Статус штор: Закрыты");
            System.out.println("[Спальня 1] Закрытие штор.");
        });

        return panel;
    }

    private JPanel createSecondBedroomPane() {
        JPanel panel = new JPanel(new GridBagLayout());
        //panel.setBackground(Color.WHITE);
        GridBagConstraints gbc = new GridBagConstraints();
        gbc.insets = new Insets(20, 35, 20, 35);
        gbc.fill = GridBagConstraints.HORIZONTAL;
        gbc.ipadx = 180;
        gbc.ipady = 14;

        JLabel mainLight = new JLabel("Люстра");
        gbc.gridx = 0;
        gbc.gridy = 0;
        panel.add(mainLight, gbc);

        bedroomLightS = new JToggleButton("ВЫКЛ");
        bedroomLightS.setBackground(new Color(55, 60, 72));
        //bedroomLightS.setForeground(Color.WHITE);
        gbc.gridx = 1;
        gbc.gridy = 0;
        panel.add(bedroomLightS, gbc);

        JLabel lightLabel = new JLabel("Ночник (Yeelight)");
        gbc.gridx = 0;
        gbc.gridy = 2;
        panel.add(lightLabel, gbc);

        bedroomLightSMain = new JToggleButton("ВЫКЛ");
        bedroomLightSMain.setBackground(new Color(55, 60, 72));
        //bedroomLightSMain.setForeground(Color.WHITE);
        gbc.gridx = 1;
        gbc.gridy = 2;
        panel.add(bedroomLightSMain, gbc);

        JLabel brightnessLabel = new JLabel("Яркость (50%)");
        gbc.gridx = 0;
        gbc.gridy = 3;
        panel.add(brightnessLabel, gbc);

        bedroomBrightnessS = new JSlider(0, 100, 50);
        bedroomBrightnessS.setMajorTickSpacing(25);
        bedroomBrightnessS.setPaintTicks(true);
        bedroomBrightnessS.setPaintLabels(true);
        //bedroomBrightnessS.setBackground(Color.WHITE);
        bedroomBrightnessS.setEnabled(false);
        gbc.gridx = 1;
        gbc.gridy = 3;
        panel.add(bedroomBrightnessS, gbc);

        JLabel curtainsLabel = new JLabel("Умные шторы");
        gbc.gridx = 0;
        gbc.gridy = 4;
        panel.add(curtainsLabel, gbc);

        JPanel curtainsButtonsPanel = new JPanel(new GridLayout(1, 2, 5, 0));
        //curtainsButtonsPanel.setBackground(Color.WHITE);
        JButton openButtonS = new JButton("Открыть");
        JButton closeButtonS = new JButton("Закрыть");
        curtainsButtonsPanel.add(openButtonS);
        curtainsButtonsPanel.add(closeButtonS);
        gbc.gridx = 1;
        gbc.gridy = 4;
        panel.add(curtainsButtonsPanel, gbc);

        bedroomCurtainsStatusS = new JLabel("Статус штор: Открыты", SwingConstants.CENTER);
        bedroomCurtainsStatusS.setFont(new Font("Arial", Font.ITALIC, 12));
        gbc.gridx = 0;
        gbc.gridy = 5;
        gbc.gridwidth = 2;
        panel.add(bedroomCurtainsStatusS, gbc);

        JLabel mainBrightnessLabel = new JLabel("Яркость (70%)");
        gbc.gridx = 0;
        gbc.gridy = 1;
        panel.add(mainBrightnessLabel, gbc);

        bedroomBrightnessSMain = new JSlider(0, 100, 70);
        bedroomBrightnessSMain.setMajorTickSpacing(25);
        bedroomBrightnessSMain.setPaintTicks(true);
        bedroomBrightnessSMain.setPaintLabels(true);
        //bedroomBrightnessSMain.setBackground(Color.WHITE);
        bedroomBrightnessSMain.setEnabled(false);
        gbc.gridx = 1;
        gbc.gridy = 1;
        panel.add(bedroomBrightnessSMain, gbc);


        bedroomLightS.addActionListener(e -> {
            if (bedroomLightS.isSelected()) {
                bedroomLightS.setText("ВКЛ");
                bedroomLightS.setBackground(new Color(151, 109, 168));
                bedroomBrightnessSMain.setEnabled(true);
                DatabaseHandler.updateDeviceStatus("Люстра Спальня 2", "ВКЛ");
            } else {
                bedroomLightS.setText("ВЫКЛ");
                bedroomLightS.setBackground(new Color(55, 60, 72));
                bedroomBrightnessSMain.setEnabled(false);
                DatabaseHandler.updateDeviceStatus("Люстра Спальня 2", "ВЫКЛ");
            }
        });

        bedroomLightSMain.addActionListener(e -> {
            if (bedroomLightSMain.isSelected()) {
                bedroomLightSMain.setText("ВКЛ");
                bedroomLightSMain.setBackground(new Color(151, 109, 168));
                bedroomBrightnessS.setEnabled(true);
                DatabaseHandler.updateDeviceStatus("Ночник Спальня 2", "ВКЛ");
                YeelightController.setPower(true);
            } else {
                bedroomLightSMain.setText("ВЫКЛ");
                bedroomLightSMain.setBackground(new Color(55, 60, 72));
                bedroomBrightnessS.setEnabled(false);
                DatabaseHandler.updateDeviceStatus("Ночник Спальня 2", "ВЫКЛ");
                YeelightController.setPower(false);
            }
        });

        bedroomBrightnessSMain.addChangeListener(e -> {
            int value = bedroomBrightnessSMain.getValue();
            mainBrightnessLabel.setText("Яркость (" + value + "%):");
            if (!bedroomBrightnessSMain.getValueIsAdjusting()) {
                System.out.println("[Спальня 2] Установка яркости Люстры Yeelight на " + value + "%");
            }
        });

        bedroomBrightnessS.addChangeListener(e -> {
            int value = bedroomBrightnessS.getValue();
            brightnessLabel.setText("Яркость (" + value + "%):");
            if (!bedroomBrightnessS.getValueIsAdjusting()) {
                YeelightController.setBrightness(value);
            }
        });

        openButtonS.addActionListener(e -> {
            bedroomCurtainsStatusS.setText("Статус штор: Открыты");
            System.out.println("[Спальня 2] Открытие штор.");
        });

        closeButtonS.addActionListener(e -> {
            bedroomCurtainsStatusS.setText("Статус штор: Закрыты");
            System.out.println("[Спальня 2] Закрытие штор.");
        });
        return panel;

    }

    private JPanel createAutomatisationPanel() {
        JPanel panel = new JPanel(new GridBagLayout());
        //panel.setBackground(Color.WHITE);
        GridBagConstraints gbc = new GridBagConstraints();
        gbc.insets = new Insets(20, 35, 20, 35);
        gbc.fill = GridBagConstraints.HORIZONTAL;
        gbc.ipadx = 180;
        gbc.ipady = 14;

        JLabel scenarioLabel = new JLabel("Сценарии:");
        scenarioLabel.setFont(new Font("Bahnschrift", Font.BOLD, 20));
        gbc.gridx = 0; gbc.gridy = 0;
        panel.add(scenarioLabel, gbc);

        JButton sleepModeButton = new JButton("Режим сна");
        sleepModeButton.setBackground(new Color(151, 109, 168));
        //sleepModeButton.setForeground(Color.WHITE);
        gbc.gridx = 1;
        gbc.gridy = 0;
        panel.add(sleepModeButton, gbc);

        JButton cozyEveningButton = new JButton("Вечерний уют");
        cozyEveningButton.setBackground(new Color(151, 109, 168));
        //cozyEveningButton.setForeground(Color.WHITE);
        gbc.gridx = 1;
        gbc.gridy = 1;
        panel.add(cozyEveningButton, gbc);


        JLabel ecoLabel = new JLabel("Автоматизация:");
        ecoLabel.setFont(new Font("Bahnschrift", Font.BOLD, 20));
        gbc.gridx = 0;
        gbc.gridy = 2;
        panel.add(ecoLabel, gbc);

        emergencyToggle = new JToggleButton("Аварийное отключение");
        emergencyToggle.setBackground(Color.GRAY);
        //emergencyToggle.setForeground(Color.WHITE);
        gbc.gridx = 1;
        gbc.gridy = 2;
        panel.add(emergencyToggle, gbc);

        ecoToggle = new JToggleButton("ЭКО-РЕЖИМ ВЫКЛ");
        ecoToggle.setBackground(Color.GRAY);
        //ecoToggle.setForeground(Color.WHITE);
        gbc.gridx = 1;
        gbc.gridy = 3;
        panel.add(ecoToggle, gbc);

        JLabel infoLabel = new JLabel("В эко-режиме система снижает температуру, если дома никого.", SwingConstants.CENTER);
        infoLabel.setFont(new Font("Arial", Font.ITALIC, 11));
        gbc.gridx = 0;
        gbc.gridy = 4;
        gbc.gridwidth = 2;
        panel.add(infoLabel, gbc);

        sleepModeButton.addActionListener(e -> {
            System.out.println("[Сценарий] Запуск режима сна...");

            if (livingLight != null) {
                livingLight.setSelected(false);
                livingLight.setText("ВЫКЛ");
                livingLight.setBackground(new Color(55, 60, 72));
                DatabaseHandler.updateDeviceStatus("Свет в гостиной", "ВЫКЛ");
            }

            if (kitchenSocket != null) {
                kitchenSocket.setSelected(false);
                kitchenSocket.setText("Отключено");
                DatabaseHandler.updateDeviceStatus("Умная розетка", "ВЫКЛ");
            }

            if (bedroomCurtainsStatusF != null) {
                bedroomCurtainsStatusF.setText("Статус штор: Закрыты");
            }
            if (bedroomCurtainsStatusS != null) {
                bedroomCurtainsStatusS.setText("Статус штор: Закрыты");
            }
            if (bedroomLightF != null) {
                bedroomLightF.setSelected(true);
                bedroomLightF.setText("ВКЛ");
                bedroomLightF.setBackground(new Color(151, 109, 168));
                bedroomBrightnessF.setEnabled(true);
                bedroomBrightnessF.setValue(20);
                DatabaseHandler.updateDeviceStatus("Ночник Yeelight", "ВКЛ");
            }

            if (bedroomLightS != null) {
                bedroomLightS.setSelected(false);
                bedroomLightS.setText("ВЫКЛ");
                bedroomLightS.setBackground(new Color(55, 60, 72));
                bedroomBrightnessSMain.setEnabled(false);
                bedroomBrightnessSMain.setValue(0);
                DatabaseHandler.updateDeviceStatus("Люстра Спальня 2", "ВЫКЛ");
            }

            if (bedroomLightSMain != null) {
                bedroomLightSMain.setSelected(true);
                bedroomLightSMain.setText("ВКЛ");
                bedroomLightSMain.setBackground(new Color(151, 109, 168));
                bedroomBrightnessS.setEnabled(true);
                YeelightController.setPower(true);
                bedroomBrightnessS.setValue(10);
                DatabaseHandler.updateDeviceStatus("Ночник Спальня 2", "ВКЛ");

            }

            JOptionPane.showMessageDialog(this, "Сценарий 'Режим сна' успешно применен во всех комнатах!");

        });
        Timer adaptiveTimer = new Timer(2000, e -> {
            String crowdStatus = DatabaseHandler.getDeviceStatus("Гео-датчик");
                if ("ДОМ ПУСТ".equalsIgnoreCase(crowdStatus) && !ecoToggle.isSelected()) {
                    System.out.println("[Адаптивность] Дом пуст. Активируем Эко-режим...");

                    ecoToggle.setSelected(true);
                    ecoToggle.setBackground(new Color(151, 109, 168));
                    ecoToggle.setText("ЭКО-РЕЖИМ ВКЛ");
                    geoStatusLabel.setText("ДОМ ПУСТ");
                    geoStatusLabel.setBackground(Color.DARK_GRAY);

                    if (livingMedia != null && livingMedia.isSelected()) {
                        livingMedia.setSelected(false);
                        livingMedia.setText("ВЫКЛ");
                        livingMedia.setBackground(new Color(55, 60, 72));
                        DatabaseHandler.updateDeviceStatus("Телевизор в гостиной", "ВЫКЛ");
                    }
                    if (livingTemp != null && livingTemp.getValue() > 16) {
                        livingTemp.setValue(16);
                    }
                    if (livingLight !=null && livingLight.isSelected()){
                        livingLight.setSelected(false);
                        livingLight.setText("ВЫКЛ");
                        livingLight.setBackground(new Color(55, 60, 72));
                        DatabaseHandler.updateDeviceStatus("Свет в гостиной", "ВЫКЛ");
                    }

                } else if (!"ДОМ ПУСТ".equalsIgnoreCase(crowdStatus) && ecoToggle.isSelected()) {
                    ecoToggle.setSelected(false);
                    ecoToggle.setBackground(Color.GRAY);
                    ecoToggle.setText("ЭКО-РЕЖИМ ВЫКЛ");

                    JOptionPane.showMessageDialog(
                            MainFrame.this,
                            "Нельзя включить ЭКО-режим, пока дома кто-то есть!",
                            "Ошибка",
                            JOptionPane.ERROR_MESSAGE
                    );
                }
        });
        adaptiveTimer.start();


        cozyEveningButton.addActionListener(e -> {
            System.out.println("[Сценарий] Запуск уютного вечера...");

            if (livingTemp != null && livingTemp.getValue() < 23) {
                livingTemp.setValue(23);
                DatabaseHandler.updateDeviceStatus("Кондиционер в гостиной", "ВКЛ");
                System.out.println("[Адаптивность] На улице холодно. Хочется согреться и уютно попить чай смотря телевизор. Температура кондиционера в гостиной повышена до 23°C. Телевизор включен. Чайник поставлен. [Вечерний уют]");
            }
            if (livingMedia != null) {
                livingMedia.setSelected(true);
                livingMedia.setText("ВКЛ");
                livingMedia.setBackground(new Color(151, 109, 168));
                DatabaseHandler.updateDeviceStatus("Телевизор в гостиной", "ВКЛ");
            }
            if (kitchenSocket != null) {
                kitchenSocket.setSelected(true);
                kitchenSocket.setText("Питание подано");
                DatabaseHandler.updateDeviceStatus("Умная розетка", "ВКЛ");
            }
        });

        Timer emergencyTimer = new Timer(5000, e -> {
            String gasSensorStatus = DatabaseHandler.getDeviceStatus("Датчик утечки газа");

            System.out.println("[Адаптивность] Проверка утечки газа...");
            if ("АВАРИЯ".equalsIgnoreCase(gasSensorStatus) && !emergencyToggle.isSelected()) {
                System.out.println("[ТРЕВОГА] База данных сообщила об утечке газа!");

                if (safetyStatusLabel != null) {
                    safetyStatusLabel.setText(" ОПАСНОСТЬ: УТЕЧКА ГАЗА! ");
                    safetyStatusLabel.setBackground(new Color(230, 76, 60));
                }


                emergencyToggle.setSelected(true);
                emergencyToggle.setBackground(Color.ORANGE);
                emergencyToggle.setForeground(Color.BLACK);
                emergencyToggle.setText("ОБНАРУЖЕНА УТЕЧКА!");


                livingLight.setSelected(false);
                livingLight.setText("ВЫКЛ");
                livingLight.setBackground(new Color(55, 60, 72));
                DatabaseHandler.updateDeviceStatus("Свет в гостиной", "ВЫКЛ");

                livingTemp.setEnabled(false);
                livingMedia.setSelected(false);

                kitchenSocket.setSelected(false);
                kitchenSocket.setText("Отключено");
                DatabaseHandler.updateDeviceStatus("Умная розетка", "ВЫКЛ");

                bedroomLightF.setSelected(false);
                bedroomLightF.setText("ВЫКЛ");
                bedroomBrightnessF.setEnabled(false);
                DatabaseHandler.updateDeviceStatus("Ночник Yeelight", "ВЫКЛ");

                bedroomLightS.setSelected(false);
                bedroomLightS.setText("ВЫКЛ");
                bedroomBrightnessSMain.setEnabled(false);
                DatabaseHandler.updateDeviceStatus("Люстра Спальня 2", "ВЫКЛ");

                bedroomLightSMain.setSelected(false);
                bedroomLightSMain.setText("ВЫКЛ");
                bedroomBrightnessS.setEnabled(false);
                YeelightController.setPower(false);
                DatabaseHandler.updateDeviceStatus("Ночник Спальня 2", "ВЫКЛ");


                JOptionPane.showMessageDialog(
                        MainFrame.this, "ОБНАРУЖЕНА УТЕЧКА ГАЗА В БД! ВСЕ ПРИБОРЫ ОБЕСТОЧЕНЫ!", "КРИТИЧЕСКАЯ ТРЕВОГА",
                        JOptionPane.ERROR_MESSAGE
                );
            } else if ("НОРМА".equalsIgnoreCase(gasSensorStatus) && emergencyToggle.isSelected()) {
                System.out.println("[СИСТЕМА] Утечка устранена. Возврат в штатный режим.");


                if (safetyStatusLabel != null) {
                    safetyStatusLabel.setText(" СИСТЕМА В НОРМЕ ");
                    safetyStatusLabel.setBackground(new Color(55, 60, 72)); // Зеленый
                }


                emergencyToggle.setSelected(false);
                emergencyToggle.setBackground(Color.GRAY);
                emergencyToggle.setForeground(Color.WHITE);
                emergencyToggle.setText("АВАРИЙНЫЙ РЕЖИМ ВЫКЛ");


                livingTemp.setEnabled(true);

                JOptionPane.showMessageDialog(
                        MainFrame.this,
                        "Угроза устранена. Системы дома снова доступны для управления!",
                        "Система в норме",
                        JOptionPane.INFORMATION_MESSAGE
                );
            }
        });
        emergencyTimer.start();



        ecoToggle.addActionListener(e -> {
            if (ecoToggle.isSelected()) {
                ecoToggle.setText("ЭКО-РЕЖИМ ВКЛ");
                ecoToggle.setBackground(new Color(151, 109, 168));
            } else {
                ecoToggle.setText("ЭКО-РЕЖИМ ВЫКЛ");
                ecoToggle.setBackground(Color.GRAY);
            }
        });

        return panel;
    }

    private JPanel createAdminPanel() {
        JPanel panel = new JPanel(new GridBagLayout());
        //panel.setBackground(Color.WHITE);
        GridBagConstraints gbc = new GridBagConstraints();
        gbc.insets = new Insets(20, 35, 20, 35);
        gbc.fill = GridBagConstraints.HORIZONTAL;
        gbc.ipadx = 180;
        gbc.ipady = 14;

        JLabel addDevLabel = new JLabel("Добавить устройство", SwingConstants.CENTER);
        addDevLabel.setFont(new Font("Bahnschrift", Font.BOLD, 20));
        gbc.gridx = 0; gbc.gridy = 0;
        panel.add(addDevLabel, gbc);

        JButton addDevButton = new JButton("+");
        addDevButton.setBackground(new Color(151, 109, 168));
        //addDevButton.setForeground(Color.WHITE);
        gbc.gridx = 0; gbc.gridy = 1; gbc.gridwidth = 1;
        panel.add(addDevButton, gbc);

        JLabel addUserLabel = new JLabel("Добавить пользователя", SwingConstants.CENTER);
        addUserLabel.setFont(new Font("Bahnschrift", Font.BOLD, 20));
        gbc.gridx = 0; gbc.gridy = 2;
        panel.add(addUserLabel, gbc);

        JButton addUserButton = new JButton("+");
        addUserButton.setBackground(new Color(151, 109, 168));
        //addUserButton.setForeground(Color.WHITE);
        gbc.gridx = 0; gbc.gridy = 3; gbc.gridwidth = 1;
        panel.add(addUserButton, gbc);




       JLabel listDevLabel = new JLabel("Список устройств", SwingConstants.CENTER);
       listDevLabel.setFont(new Font("Bahnschrift", Font.BOLD, 20));
       gbc.gridx = 1; gbc.gridy = 0; gbc.gridwidth = 1;
        gbc.insets = new Insets(10, 20, 15, 20);
       panel.add(listDevLabel, gbc);


       String[] columnName = {"Устройство | Комната"};

       Object[][] devName = {
               {"Свет в гостиной | Гостиная"},
               {"Кондиционер в гостиной | Гостиная"},
               {"Телевизор в гостиной | Гостиная"},
               {"Умная розетка | Кухня"},
               {"Ночник Yeelight | Спальня 1"},
               {"Ночник Спальня 2 | Спальня 2"},
               {"Люстра Спальня 2 | Спальня 2"},
               {"Гео-датчик | Гостиная"},
               {"Датчик утечки газа | Кухня"},
       };

JTable table = new JTable(devName, columnName);
        table.setRowHeight(28);
        table.setEnabled(false);
        table.setFont(new Font("Bahnschrift", Font.BOLD, 18));


        JScrollPane tableScroll = new JScrollPane(table);
        tableScroll.setPreferredSize(new Dimension(210, 300));


        gbc.gridx = 1;
        gbc.gridy = 1;
        gbc.gridwidth = 1;
        gbc.gridheight = 6; // Растягиваем по высоте напротив кнопок и часов
        gbc.fill = GridBagConstraints.BOTH;
        panel.add(tableScroll, gbc);

// Возвращаем настройки сетки в исходное состояние
        gbc.gridheight = 1;
        gbc.gridwidth = 1;



        addDevButton.addActionListener(e -> {
            JPanel inputPanel = new JPanel(new GridLayout(0, 2, 10, 10));

            JTextField nameField = new JTextField();
            JTextField modelField = new JTextField();

            String[] types = {"1 - Освещение", "2 - Бытовая техника", "3 - Климат", "4 - Медиа", "5 - Местоположение"};
            JComboBox<String> typeBox = new JComboBox<>(types);

            String[] rooms = {"1 - Спальня 1", "2 - Гостиная", "3 - Кухня", "4 - Спальня 2"};
            JComboBox<String> roomBox = new JComboBox<>(rooms);

            // Добавляем подписи и поля на панель
            inputPanel.add(new JLabel("Название устройства:"));
            inputPanel.add(nameField);

            inputPanel.add(new JLabel("Модель:"));
            inputPanel.add(modelField);

            inputPanel.add(new JLabel("Тип устройства:"));
            inputPanel.add(typeBox);

            inputPanel.add(new JLabel("Комната:"));
            inputPanel.add(roomBox);

            int result = JOptionPane.showConfirmDialog(MainFrame.this, inputPanel, "Добавление нового устройства", JOptionPane.OK_CANCEL_OPTION, JOptionPane.PLAIN_MESSAGE);

            if (result == JOptionPane.OK_OPTION) {
                String name = nameField.getText().trim();
                String model = modelField.getText().trim();

                if (name.isEmpty()) {
                    JOptionPane.showMessageDialog(MainFrame.this, "Название не может быть пустым!", "Ошибка", JOptionPane.ERROR_MESSAGE);
                    return;
                }
                if (model.isEmpty()) {
                    model = "Не указана";
                }

                // Получаем числовой ID из индекса выбранного элемента (индекс начинается с 0, поэтому + 1)
                int typeId = typeBox.getSelectedIndex() + 1;
                int roomId = roomBox.getSelectedIndex() + 1;

                // Вызываем твой метод из DatabaseHandler со стартовым статусом "ВЫКЛ"
                DatabaseHandler.addNewDevice(name, model, "ВЫКЛ", typeId, roomId);


                JOptionPane.showMessageDialog(MainFrame.this, "Устройство \"" + name + "\" успешно добавлено в базу данных!", "Успех",
                        JOptionPane.INFORMATION_MESSAGE);
            }


        });

addUserButton.addActionListener(e -> {
    JPanel inputPanel = new JPanel(new GridLayout(0, 2, 10, 10));

    JTextField nameField = new JTextField();
    JTextField loginField = new JTextField();
    JTextField passField =  new JTextField();

    String[] roles = {"1 - Администратор", "2 - Жилец", "3 - Гость"};
    JComboBox<String> roleBox = new JComboBox<>(roles);

    inputPanel.add(new JLabel("Имя пользователя:"));
    inputPanel.add(nameField);

    inputPanel.add(new JLabel("Логин:"));
    inputPanel.add(loginField);

    inputPanel.add(new JLabel("Пароль:"));
    inputPanel.add(passField);

    inputPanel.add(new JLabel("Роль:"));
    inputPanel.add(roleBox);

    int result = JOptionPane.showConfirmDialog(MainFrame.this, inputPanel, "Добавление нового пользователя", JOptionPane.OK_CANCEL_OPTION, JOptionPane.PLAIN_MESSAGE);

    if (result == JOptionPane.OK_OPTION) {
        String name = nameField.getText().trim();
        String login = loginField.getText().trim();
        String password = passField.getText().trim();

        if (name.isEmpty()) {
            JOptionPane.showMessageDialog(MainFrame.this, "Имя не может быть пустым!", "Ошибка", JOptionPane.ERROR_MESSAGE);
            return;
        }
        if (login.isEmpty()) {
            JOptionPane.showMessageDialog(MainFrame.this, "Логин не должен быть пустым!", "Ошибка", JOptionPane.ERROR_MESSAGE);
            return;
        }
        if (password.isEmpty()){
            JOptionPane.showMessageDialog(MainFrame.this, "Пароль не должен быть пустым!", "Ошибка", JOptionPane.ERROR_MESSAGE);
        }

        // Получаем числовой ID из индекса выбранного элемента (индекс начинается с 0, поэтому + 1)
        int roleId = roleBox.getSelectedIndex() + 1;

        String roleName = (String) roleBox.getSelectedItem();

        DatabaseHandler.addNewUser(name, login, password, "Гость");

        JOptionPane.showMessageDialog(MainFrame.this, "Пользователь \"" + name + "\" успешно добавлено в базу данных! Его роль: '" + roleName + "'.", "Успех",
                JOptionPane.INFORMATION_MESSAGE);
    }

});

        JLabel clockLabel = new JLabel("", SwingConstants.CENTER);
        clockLabel.setOpaque(true); // Включаем заливку фона для метки
        clockLabel.setBackground(new Color(38, 42, 52));
        clockLabel.setBorder(BorderFactory.createEmptyBorder(15, 25, 15, 25)); // Убираем рамку, оставляем только мягкие отступы внутри!

        new Timer(1000, e -> {
            String date = new java.text.SimpleDateFormat("dd.MM.yyyy").format(new java.util.Date());
            String time = new java.text.SimpleDateFormat("HH:mm:ss").format(new java.util.Date());


            clockLabel.setText(
                    "<html><div style='text-align: center;'>" +
                            "<span style='font-size: 11px; color: #94a3b8;'>СИСТЕМНОЕ ВРЕМЯ</span><br>" +
                            "<span style='font-size: 22px; font-weight: bold; color: #c084fc;'>" + time + "</span><br>" +
                            "<span style='font-size: 13px; color: #cbd5e1;'>" + date + "</span>" +
                            "</div></html>"
            );
        }).start();

        gbc.gridx = 0;
        gbc.gridy = 4;
        gbc.gridwidth = 1;
        gbc.gridheight = 2;
        gbc.fill = GridBagConstraints.BOTH;
        panel.add(clockLabel, gbc);

        gbc.gridheight = 1;

        return panel;
    }

    }



