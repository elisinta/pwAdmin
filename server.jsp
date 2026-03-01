<%@page import="java.lang.*"%>
<%@page import="java.util.*"%>
<%@page import="protocol.*"%>
<%@page import="com.goldhuman.auth.*"%>
<%@page import="com.goldhuman.service.*"%>
<%@page import="com.goldhuman.util.*"%>
<%@page import="org.apache.commons.logging.Log"%>
<%@page import="org.apache.commons.logging.LogFactory"%>
<%@include file="WEB-INF/.pwadminconf.jsp"%>

<%
    String confFilePath = pw_server_path + "/gamed/ptemplate.conf";
    String message = "";
    String traceLog = ""; // Initialize trace log
    String baseValueString = "Base Value is: 1";

    // Rates
    int exp_rate = 0;
    int sp_rate = 0;
    int drop_rate = 0;
    int coins_rate = 0;

    // Load rates from the configuration file
    try {
        traceLog += "Starting load process.<br>";
        File file = new File(confFilePath);
        traceLog += "File object created: " + file.getAbsolutePath() + "<br>";

        Scanner scanner = new Scanner(file);
        traceLog += "Scanner created.<br>";

        while (scanner.hasNextLine()) {
            String line = scanner.nextLine();
            if (line.trim().startsWith("exp_bonus = ")) {
                exp_rate = Integer.parseInt(line.trim().substring(line.trim().indexOf("=") + 1).trim());
            }
            if (line.trim().startsWith("drop_bonus = ")) {
                drop_rate = Integer.parseInt(line.trim().substring(line.trim().indexOf("=") + 1).trim());
            }
            if (line.trim().startsWith("money_bonus = ")) {
                coins_rate = Integer.parseInt(line.trim().substring(line.trim().indexOf("=") + 1).trim());
            }
            if (line.trim().startsWith("sp_bonus = ")) {
                sp_rate = Integer.parseInt(line.trim().substring(line.trim().indexOf("=") + 1).trim());
            }
        }
        scanner.close();
        traceLog += "File scanned.<br>";
    } catch (Exception e) {
        StringWriter sw = new StringWriter();
        PrintWriter pw = new PrintWriter(sw);
        e.printStackTrace(pw);
        traceLog += "<font color=\"#ee0000\"><b>Error reading file: " + e.getMessage() + "</b></font><br>";
        traceLog += "<font color=\"#ee0000\"><b>Trace Log: " + sw.toString() + "</b></font><br>";
    }

    // Handle form submission
    if (request.getParameter("process") != null) {
        if ("save_rates".equals(request.getParameter("process"))) {
            String newExp = request.getParameter("exp_rate");
            String newDrop = request.getParameter("drop_rate");
            String newMoney = request.getParameter("coins_rate");
            String newSp = request.getParameter("sp_rate");

            try {
                traceLog += "Starting save process.<br>";
                File file = new File(confFilePath);
                traceLog += "File object created: " + file.getAbsolutePath() + "<br>";

                Scanner scanner = new Scanner(file);
                StringBuilder fileContent = new StringBuilder();
                traceLog += "StringBuilder created.<br>";

                while (scanner.hasNextLine()) {
                    String line = scanner.nextLine();
                    if (line.trim().startsWith("exp_bonus = ")) {
                        fileContent.append("exp_bonus = ").append(newExp).append("\n");
                    } else if (line.trim().startsWith("drop_bonus = ")) {
                        fileContent.append("drop_bonus = ").append(newDrop).append("\n");
                    } else if (line.trim().startsWith("money_bonus = ")) {
                        fileContent.append("money_bonus = ").append(newMoney).append("\n");
                    } else if (line.trim().startsWith("sp_bonus = ")) {
                        fileContent.append("sp_bonus = ").append(newSp).append("\n");
                    } else {
                        fileContent.append(line).append("\n");
                    }
                }
                scanner.close();
                traceLog += "File scanned.<br>";

                // Write updated content back to the file
                BufferedWriter writer = new BufferedWriter(new FileWriter(file));
                traceLog += "BufferedWriter created.<br>";
                writer.write(fileContent.toString());
                writer.close();
                traceLog += "File written.<br>";

                message = "<font color=\"#00cc00\"><b>Rates Saved! Please restart the server for the changes to take effect.</b></font><br>";
                traceLog += "Save process complete.<br>";
            } catch (Exception e) {
                StringWriter sw = new StringWriter();
                PrintWriter pw = new PrintWriter(sw);
                e.printStackTrace(pw);
                traceLog += "<font color=\"#ee0000\"><b>Error saving rates: " + e.getMessage() + "</b></font><br>";
                traceLog += "<font color=\"#ee0000\"><b>Trace Log: " + sw.toString() + "</b></font><br>";
                message = "<font color=\"#ee0000\"><b>Error saving rates: " + e.getMessage() + "</b></font><br>";
            }
        }
    }
%>
<!DOCTYPE html>
<html>

<head>
    <title>Server Rate Editor</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bulma/css/bulma.min.css">
    <link rel="stylesheet" href="include/custom.css">
</head>

<body>
    <section class="section">
        <div class="container">
            <h1 class="title has-text-centered">Server Rate Editor</h1>

            <!-- Notification for messages -->
            <% if (!message.isEmpty()) { %>
                <div class="notification <% out.print(message.contains("Error") ? "is-danger" : "is-success"); %>">
                    <%= message %>
                </div>
            <% } %>

            <!-- Form for server rates -->
            <form action="index.jsp?page=server&process=save_rates" method="post">
                <div class="box server-rate-editor-box"> <!-- Added custom class -->
                    <div class="field">
                        <label class="label">EXP Rate</label>
                        <div class="control">
                            <input class="input server-rate-input" type="text" name="exp_rate" value="<%= exp_rate %>" placeholder="Enter EXP Rate">
                        </div>
                        <p class="help server-rate-help">Base Value: 1</p>
                    </div>

                    <div class="field">
                        <label class="label">SP Rate</label>
                        <div class="control">
                            <input class="input server-rate-input" type="text" name="sp_rate" value="<%= sp_rate %>" placeholder="Enter SP Rate">
                        </div>
                        <p class="help server-rate-help">Base Value: 1</p>
                    </div>

                    <div class="field">
                        <label class="label">Drop Rate</label>
                        <div class="control">
                            <input class="input server-rate-input" type="text" name="drop_rate" value="<%= drop_rate %>" placeholder="Enter Drop Rate">
                        </div>
                        <p class="help server-rate-help">Base Value: 1</p>
                    </div>

                    <div class="field">
                        <label class="label">Coins Rate</label>
                        <div class="control">
                            <input class="input server-rate-input" type="text" name="coins_rate" value="<%= coins_rate %>" placeholder="Enter Coins Rate">
                        </div>
                        <p class="help server-rate-help">Base Value: 1</p>
                    </div>

                    <div class="field is-grouped is-grouped-centered">
                        <div class="control">
                            <button type="submit" class="button is-link server-rate-save-button">Save Rates</button>
                        </div>
                    </div>
                </div>
            </form>
            <br>
            <!-- Trace Log -->
            <% if (!traceLog.isEmpty()) { %>
            <div class="trace-log-area">
                <h3>Trace Log</h3>
                <%= traceLog %>
                </div>
            <% } %>
        </div>
    </section>
</body>

</html>