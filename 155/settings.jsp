<%@page import="java.io.*"%>
<%@page import="java.util.*"%>
<%@include file="WEB-INF/.pwadminconf.jsp"%>
<%
    boolean success = false;
    String message = "";
    String gameVersion = "155"; // Default game version
    List<String> ipList = new ArrayList<String>();
    File whitelistFile = new File(application.getRealPath("WEB-INF/whitelist.txt"));

    // Load existing settings and game version
    Properties existingSettings = new Properties();
    FileInputStream fis2 = null;
    File configFile2 = new File(application.getRealPath("WEB-INF/.pwadminconf.properties"));
    if (configFile2.exists()) {
        try {
            fis2 = new FileInputStream(configFile2);
            existingSettings.load(fis2);
            gameVersion = existingSettings.getProperty("game_version", "155");
        } catch (IOException e) {
            e.printStackTrace();
        } finally {
            if (fis2 != null) {
                try {
                    fis2.close();
                } catch (IOException e) {
                    e.printStackTrace();
                }
            }
        }
    }

    // Read the whitelist.txt file
    BufferedReader br = null;
    if (whitelistFile.exists()) {
        try {
            br = new BufferedReader(new FileReader(whitelistFile));
            String line;
            while ((line = br.readLine()) != null) {
                ipList.add(line.trim());
            }
        } catch (IOException e) {
            e.printStackTrace();
            message = "Failed to load the whitelist.";
        } finally {
            if (br != null) {
                try {
                    br.close();
                } catch (IOException e) {
                    e.printStackTrace();
                }
            }
        }
    }

    if (request.getMethod().equalsIgnoreCase("POST")) {
        // Save settings changes
        Properties newSettings = new Properties();
        newSettings.setProperty("enable_ip_whitelist", request.getParameter("enable_ip_whitelist") != null ? "true" : "false");
        newSettings.setProperty("enable_addons_tab", request.getParameter("enable_addons_tab") != null ? "true" : "false");
        newSettings.setProperty("enable_character_list", request.getParameter("enable_character_list") != null ? "true" : "false");

        String selectedVersion = request.getParameter("game_version");
        if (selectedVersion != null && (selectedVersion.equals("155") || selectedVersion.equals("173"))) {
            newSettings.setProperty("game_version", selectedVersion);
        }

        for (String key : existingSettings.stringPropertyNames()) {
            if (!newSettings.containsKey(key)) {
                newSettings.setProperty(key, existingSettings.getProperty(key));
            }
        }

        FileOutputStream fos = null;
        try {
            fos = new FileOutputStream(configFile2);
            newSettings.store(fos, "Settings saved from web interface.");
            success = true;
            message = "Settings have been successfully saved.";
        } catch (IOException e) {
            e.printStackTrace();
            message = "Failed to save settings. Please check the logs.";
        } finally {
            if (fos != null) {
                try {
                    fos.close();
                } catch (IOException e) {
                    e.printStackTrace();
                }
            }
        }

        // Save whitelist changes
        if (request.getParameter("whitelist_ips") != null) {
            String[] newIPs = request.getParameter("whitelist_ips").split("\\r?\\n");
            BufferedWriter bw = null;
            try {
                bw = new BufferedWriter(new FileWriter(whitelistFile));
                for (String ip : newIPs) {
                    if (!ip.trim().isEmpty()) {
                        bw.write(ip.trim());
                        bw.newLine();
                    }
                }
                ipList = Arrays.asList(newIPs);
                success = true;
                message += " Whitelist updated successfully.";
            } catch (IOException e) {
                e.printStackTrace();
                message = "Failed to update the whitelist.";
            } finally {
                if (bw != null) {
                    try {
                        bw.close();
                    } catch (IOException e) {
                        e.printStackTrace();
                    }
                }
            }
        }
    }

    // Convert ipList to a single string for display
    StringBuilder ipDisplay = new StringBuilder();
    for (String ip : ipList) {
        if (ipDisplay.length() > 0) {
            ipDisplay.append("\n");
        }
        ipDisplay.append(ip);
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Settings</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bulma/css/bulma.min.css">
    <link rel="stylesheet" href="include/custom.css">
</head>
<body style="display: flex; flex-direction: column; min-height: 100vh;">
<div id="mainContent" class="container" style="flex: 1; margin-bottom: 0;">
    <h2 class="title is-4 has-text-light">Settings</h2>
    <% if (success) { %>
        <div class="notification is-success">
            <%= message %>
        </div>
    <% } else if (!message.isEmpty()) { %>
        <div class="notification is-danger">
            <%= message %>
        </div>
    <% } %>

    <form method="post" class="box settings-box">
        <table class="table is-fullwidth settings-table">
            <tbody>
                <tr>
                    <td class="has-text-light">Enable IP Whitelist:</td>
                    <td>
                        <label class="checkbox">
                            <input type="checkbox" name="enable_ip_whitelist" <%= "true".equals(existingSettings.getProperty("enable_ip_whitelist")) ? "checked" : "" %>>
                        </label>
                    </td>
                </tr>
                <tr>
                    <td class="has-text-light">Enable Addons Tab:</td>
                    <td>
                        <label class="checkbox">
                            <input type="checkbox" name="enable_addons_tab" <%= "true".equals(existingSettings.getProperty("enable_addons_tab")) ? "checked" : "" %>>
                        </label>
                    </td>
                </tr>
                <tr>
                    <td class="has-text-light">Enable Character List:</td>
                    <td>
                        <label class="checkbox">
                            <input type="checkbox" name="enable_character_list" <%= "true".equals(existingSettings.getProperty("enable_character_list")) ? "checked" : "" %>>
                        </label>
                    </td>
                </tr>
                <tr>
                    <td class="has-text-light">Game Version:</td>
                    <td>
                        <div class="select">
                            <select name="game_version">
                                <option value="155" <%= gameVersion.equals("155") ? "selected" : "" %>>155</option>
                                <option value="173" <%= gameVersion.equals("173") ? "selected" : "" %>>173</option>
                            </select>
                        </div>
                    </td>
                </tr>
            </tbody>
        </table>

        <!-- Whitelist Management -->
        <div class="field">
            <label class="label has-text-light">Whitelist IPs</label>
            <div class="control">
                <textarea name="whitelist_ips" class="textarea" rows="10"><%= ipDisplay.toString() %></textarea>
            </div>
            <p class="help has-text-light">Enter one IP per line.</p>
        </div>

        <div class="field">
            <div class="control">
                <input type="submit" value="Save Settings" class="button is-primary settings-button">
            </div>
        </div>
    </form>
</div>

<!-- Footer -->
<div class="settings-credits" style="text-align: center; color: #aaa; font-size: 0.8em; padding: 0.5rem;">
    Fixed Originally by DaMadBoy, 151 iweb from Bola, Merged by Sora1984
    Upgraded by Crucifix, Creez, Krona and Corzca
</div>
</body>
</html>
