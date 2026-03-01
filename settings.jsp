<%@page import="java.io.*"%>
<%@page import="java.util.*"%>
<%@page import="java.sql.*"%>
<%@include file="WEB-INF/.pwadminconf.jsp"%>
<%@page import="org.mindrot.jbcrypt.BCrypt"%>
<%!
    // Function to generate a salt
    private String generateSalt() {
        return BCrypt.gensalt();
    }

    // Function to hash password with salt
    private static String hashPassword(String password, String salt) {
        return BCrypt.hashpw(password, salt);
    }

    private static Connection getConnection(String db_host, String db_port, String db_database, String db_user, String db_password) throws SQLException {
        try {
            Class.forName("com.mysql.jdbc.Driver"); // Explicitly load the driver
        } catch (ClassNotFoundException e) {
            throw new SQLException("Failed to load MySQL JDBC driver.", e);
        }
        String url = "jdbc:mysql://" + db_host + ":" + db_port + "/" + db_database;
        return DriverManager.getConnection(url, db_user, db_password);
    }
%>
<style>
    .tab {
        display: inline-block;
        margin-right: 10px;
        padding: 8px 12px;
        cursor: pointer;
        border-bottom: 2px solid transparent;
    }

    .tab.active {
        border-bottom: 2px solid #3273dc;
    }

    .tab-content {
        display: none;
        padding: 20px;
        border: 1px solid #ccc;
    }

    .tab-content.active {
        display: block;
    }

    .login-form label {
        display: block;
        margin-bottom: 5px;
        font-weight: bold;
    }

    .login-form input[type="text"],
    .login-form input[type="password"] {
        width: 100%;
        padding: 8px;
        margin-bottom: 10px;
        border: 1px solid #777;
        /* Darker input border */
        border-radius: 3px;
        background-color: #555;
        /* Darker input background */
        color: #eee;
        /* Light text for inputs */
    }

    .login-form input[type="checkbox"] {
        margin-bottom: 10px;
    }

    .error-message {
        color: #ff0000;
        text-align: center;
        margin-bottom: 10px;
    }

    .success-message {
        color: green;
        text-align: center;
        margin-bottom: 10px;
    }
</style>

<div class="tabs is-boxed">
    <ul>
        <li class="tab <%= "general".equals(request.getParameter("settings_tab")) || request.getParameter("settings_tab") == null ? "is-active" : "" %>" data-tab="general">
            <a onclick="showTab('general')">General</a>
        </li>
        <li class="tab <%= "whitelist".equals(request.getParameter("settings_tab")) ? "is-active" : "" %>" data-tab="whitelist">
            <a onclick="showTab('whitelist')">Whitelist</a>
        </li>
        <li class="tab <%= "create_gm".equals(request.getParameter("settings_tab")) ? "is-active" : "" %>" data-tab="create_gm">
            <a onclick="showTab('create_gm')">Create GM User</a>
        </li>
    </ul>
</div>

<div class="tab-content <%= "general".equals(request.getParameter("settings_tab")) || request.getParameter("settings_tab") == null ? "active" : "" %>" id="general">
    <%-- General Settings Content --%>
    <%
        String gameVersion = "155";
		boolean enableIPWhitelist = false;
        boolean enableAddonsTab = false;
        boolean enableCharList = false;
        Properties props = new Properties();
        FileInputStream fis_settings = null;
        File configFile_settings = new File(application.getRealPath("WEB-INF/.pwadminconf.properties"));

        if (configFile_settings.exists()) {
            try {
                fis_settings = new FileInputStream(configFile_settings);
                props.load(fis_settings);
                gameVersion = props.getProperty("game_version", "155");
				enableIPWhitelist = Boolean.parseBoolean(props.getProperty("enable_ip_whitelist","false"));
                enableAddonsTab = Boolean.parseBoolean(props.getProperty("enable_addons_tab", "false"));
                enableCharList = Boolean.parseBoolean(props.getProperty("enable_char_list", "false"));
            } catch (IOException e) {
                e.printStackTrace();
            } finally {
                if (fis_settings != null) {
                    try {
                        fis_settings.close();
                    } catch (IOException e) {
                        e.printStackTrace();
                    }
                }
            }
        }
    %>
      <form action="index.jsp?page=settings&settings_tab=general" method="post">
            <div class="field">
                 <label class="label">Enable IP Whitelist:</label>
                <div class="control">
                  <input type="checkbox" name="enable_ip_whitelist" <%= enableIPWhitelist ? "checked" : "" %> />
                </div>
           </div>
           <div class="field">
              <label class="label">Enable Addons Tab:</label>
               <div class="control">
                 <input type="checkbox" name="enable_addons_tab" <%= enableAddonsTab ? "checked" : "" %> />
               </div>
           </div>
           <div class="field">
               <label class="label">Enable Character List:</label>
               <div class="control">
                    <input type="checkbox" name="enable_char_list" <%= enableCharList ? "checked" : "" %> />
               </div>
          </div>
          <div class="field">
                <label class="label">Game Version</label>
                <div class="control">
                  <div class="select">
                   <select  name="game_version" required>
                     <option value="155" <%= "155".equals(gameVersion) ? "selected" : "" %>>155</option>
                     <option value="173" <%= "173".equals(gameVersion) ? "selected" : "" %>>173</option>
                    </select>
                  </div>
                </div>
            </div>
             <div class="field">
                <div class="control">
                  <button type="submit" class="button is-primary">Save Settings</button>
              </div>
           </div>
        </form>
    <%
         if (request.getMethod().equalsIgnoreCase("POST") && request.getParameter("game_version") != null) {
            FileOutputStream fos = null;
            try {
                String newGameVersion = request.getParameter("game_version");
				boolean newEnableIPWhitelist = request.getParameter("enable_ip_whitelist") != null;
                boolean newEnableAddonsTab = request.getParameter("enable_addons_tab") != null;
                 boolean newEnableCharList = request.getParameter("enable_char_list") != null;
                if (configFile_settings.exists()) {
                    props.setProperty("game_version", newGameVersion);
					props.setProperty("enable_ip_whitelist", String.valueOf(newEnableIPWhitelist));
                    props.setProperty("enable_addons_tab", String.valueOf(newEnableAddonsTab));
                     props.setProperty("enable_char_list", String.valueOf(newEnableCharList));
                    fos = new FileOutputStream(configFile_settings);
                    props.store(fos, "Updated game version settings.");
                    out.println("<p class=\"success-message\">Settings Updated.</p>");
                } else {
                    out.println("<p class=\"error-message\">Properties file does not exist!</p>");
                }
            } catch (IOException e) {
                out.println("<p class=\"error-message\">Error: " + e.getMessage() + "</p>");
                e.printStackTrace();
            } finally {
                if (fos != null) {
                    try {
                        fos.close();
                    } catch (Exception ex) {
                        ex.printStackTrace();
                    }
                }
            }

        }
    %>
</div>
<div class="tab-content <%= "whitelist".equals(request.getParameter("settings_tab")) ? "active" : "" %>" id="whitelist">
    <%
        File whiteListFile = new File(application.getRealPath("WEB-INF/whitelist.txt"));
        ArrayList<String> whitelist = new ArrayList<String>();
        BufferedReader reader = null;
        String errorMessage = "";
        try {
            if (whiteListFile.exists()) {
                reader = new BufferedReader(new FileReader(whiteListFile));
                String line;
                while ((line = reader.readLine()) != null) {
                    whitelist.add(line.trim());
                }
            }
        } catch (IOException e) {
            errorMessage = "<p class=\"error-message\">Error: " + e.getMessage() + "</p>";
            e.printStackTrace();
        } finally {
            if (reader != null) {
                try {
                    reader.close();
                } catch (IOException e) {
                    e.printStackTrace();
                }
            }
        }
    %>
    <form action="index.jsp?page=settings&settings_tab=whitelist" method="post" class="login-form">
        <% if (errorMessage.compareTo("") != 0) {
            out.println(errorMessage);
        }
        %>
        <div class="field">
            <label class="label">Add Whitelisted IP</label>
            <div class="control">
                <input class="input" type="text" name="add_ip">
            </div>
        </div>
        <%
            for (String ip : whitelist) {
        %>
        <div class="field">
            <label class="label"><%=ip%> </label>
            <input type="checkbox" name="delete_ips" value="<%=ip%>" /> Delete
        </div>
        <%
            }
        %>
        <div class="field">
            <div class="control">
                <button type="submit" class="button is-primary">Update Whitelist</button>
            </div>
        </div>
    </form>
    <%
        if (request.getMethod().equalsIgnoreCase("POST")) {
            FileWriter fw = null;
            BufferedWriter bw = null;
            try {
                String addIp = request.getParameter("add_ip");
                String[] ipsToDelete = request.getParameterValues("delete_ips");
                if (addIp != null && addIp.compareTo("") != 0)
                    whitelist.add(addIp.trim());

                if (ipsToDelete != null && ipsToDelete.length > 0) {
                    for (String ipToDelete : ipsToDelete)
                        whitelist.remove(ipToDelete);
                }
                fw = new FileWriter(whiteListFile, false);
                bw = new BufferedWriter(fw);
                for (String ip : whitelist)
                    bw.write(ip + "\n");

                out.println("<p class=\"success-message\">Whitelist updated.</p>");

            } catch (IOException e) {
                out.println("<p class=\"error-message\">Error: " + e.getMessage() + "</p>");
                e.printStackTrace();
            } finally {
                if (bw != null) {
                    try {
                        bw.close();
                    } catch (IOException ex) {
                        ex.printStackTrace();
                    }
                }
                if (fw != null) {
                    try {
                        fw.close();
                    } catch (IOException e) {
                        e.printStackTrace();
                    }
                }
            }

        }
    %>

</div>

<div class="tab-content <%= "create_gm".equals(request.getParameter("settings_tab")) ? "active" : "" %>" id="create_gm">
    <%
        String gmErrorMessage = "";
        String gmSuccessMessage = "";
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Map<String, Object>> gmUsers = new ArrayList<Map<String, Object>>();
        try {
            conn = getConnection(db_host, db_port, db_database, db_user, db_password);
            // Check if the table exists. If not create it.
            DatabaseMetaData dbm = conn.getMetaData();
            ResultSet tables = dbm.getTables(null, null, "gmpanel_users", null);
            if (!tables.next()) {
                String createTableSql = "CREATE TABLE gmpanel_users (id INT AUTO_INCREMENT PRIMARY KEY, username VARCHAR(255) UNIQUE NOT NULL, password_hash VARCHAR(255) NOT NULL, salt VARCHAR(255) NOT NULL, settings_access BOOLEAN DEFAULT FALSE, whitelist_access BOOLEAN DEFAULT FALSE, account_access BOOLEAN DEFAULT FALSE, role_access BOOLEAN DEFAULT FALSE, server_access BOOLEAN DEFAULT FALSE, serverctrl_access BOOLEAN DEFAULT FALSE)";
                pstmt = conn.prepareStatement(createTableSql);
                pstmt.executeUpdate();
                gmSuccessMessage = "<p class=\"success-message\">Table 'gmpanel_users' created successfully.</p>";
            }
            // Fetch all GM Users
            String selectSql = "SELECT id, username FROM gmpanel_users";
            pstmt = conn.prepareStatement(selectSql);
             rs = pstmt.executeQuery();
              while(rs.next())
              {
                   Map<String, Object> gmUser = new HashMap<String, Object>();
                    gmUser.put("id", rs.getInt("id"));
                    gmUser.put("username", rs.getString("username"));
                   gmUsers.add(gmUser);
              }
              

            if (request.getMethod().equalsIgnoreCase("POST") && request.getParameter("create_gm_user") != null) {
                String enteredUsername = request.getParameter("gm_username");
                String enteredPassword = request.getParameter("gm_password");
                boolean settingsAccess = request.getParameter("settings_access") != null;
                boolean whitelistAccess = request.getParameter("whitelist_access") != null;
                boolean accountAccess = request.getParameter("account_access") != null;
                boolean roleAccess = request.getParameter("role_access") != null;
                boolean serverAccess = request.getParameter("server_access") != null;
                boolean serverCtrlAccess = request.getParameter("serverctrl_access") != null;


                //generate salt for password
                String salt = generateSalt();
                //hash password
                String hashedPassword = hashPassword(enteredPassword, salt);

                try {
                    String sql = "INSERT INTO gmpanel_users (username, password_hash, salt, settings_access, whitelist_access, account_access, role_access, server_access, serverctrl_access) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
                    pstmt = conn.prepareStatement(sql);
                    pstmt.setString(1, enteredUsername);
                    pstmt.setString(2, hashedPassword);
                    pstmt.setString(3, salt);
                    pstmt.setBoolean(4, settingsAccess);
                    pstmt.setBoolean(5, whitelistAccess);
                    pstmt.setBoolean(6, accountAccess);
                    pstmt.setBoolean(7, roleAccess);
                    pstmt.setBoolean(8, serverAccess);
                    pstmt.setBoolean(9, serverCtrlAccess);
                    pstmt.executeUpdate();

                    gmSuccessMessage = "<p class=\"success-message\">GM user created successfully.</p>";

                } catch (SQLException e) {
                    gmErrorMessage = "<p class=\"error-message\">Error storing credentials: " + e.getMessage() + "</p>";
                    e.printStackTrace();
                }

            }
            if (request.getMethod().equalsIgnoreCase("POST") && request.getParameterValues("delete_gm_user") != null) {
               String[] gmUsersToDelete = request.getParameterValues("delete_gm_user");
                if(gmUsersToDelete != null && gmUsersToDelete.length > 0) {
                     for(String userToDelete : gmUsersToDelete){
                             String deleteSql = "DELETE FROM gmpanel_users WHERE id = ?";
                            pstmt = conn.prepareStatement(deleteSql);
                             pstmt.setInt(1,Integer.parseInt(userToDelete));
                            pstmt.executeUpdate();
                                gmSuccessMessage = "<p class=\"success-message\">GM user(s) deleted successfully.</p>";

                         }

                      String selectSqlNew = "SELECT id, username FROM gmpanel_users";
                       pstmt = conn.prepareStatement(selectSqlNew);
                       rs = pstmt.executeQuery();
                      gmUsers.clear();
                      while(rs.next())
                      {
                        Map<String, Object> gmUser = new HashMap<String, Object>();
                         gmUser.put("id", rs.getInt("id"));
                          gmUser.put("username", rs.getString("username"));
                           gmUsers.add(gmUser);
                        }
                }


            }

        } catch (SQLException e) {
            gmErrorMessage = "<p class=\"error-message\">Database error: " + e.getMessage() + "</p>";
            e.printStackTrace();
        } finally {
            // Close resources in finally block to ensure they're always closed
            try {
                if (rs != null) rs.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
            try {
                if (pstmt != null) pstmt.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
            try {
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }

        }
    %>
    <%
        if (!gmErrorMessage.isEmpty())
            out.println(gmErrorMessage);

        if (!gmSuccessMessage.isEmpty())
            out.println(gmSuccessMessage);
    %>
    <form action="index.jsp?page=settings&settings_tab=create_gm" method="post" class="login-form">
         <% if (!gmUsers.isEmpty()) {
         %>
             <div class="field">
               <label class="label">Current GM Users</label>
           </div>
           <% for (Map<String, Object> gmUser: gmUsers) {
        %>
         <div class="field">
                 <label class="label"><%=gmUser.get("username")%> </label>
                  <input type="checkbox" name="delete_gm_user" value="<%=gmUser.get("id")%>" /> Delete
              </div>
        <%
            }
        %>
         <div class="field">
            <div class="control">
               <button type="submit" class="button is-danger">Delete Selected GM User(s)</button>
          </div>
       </div>
        <%
            }
        %>
        <input type="hidden" name="create_gm_user" value="true">
        <div class="field">
            <label class="label">Username:</label>
            <div class="control">
                <input class="input" type="text" name="gm_username" required>
            </div>
        </div>
        <div class="field">
            <label class="label">Password:</label>
            <div class="control">
                <input class="input" type="password" name="gm_password" required>
            </div>
        </div>
        <div class="field">
            <label class="label">
                <input type="checkbox" name="settings_access" />
                Allow Settings Access
            </label>
        </div>
        <div class="field">
            <label class="label">
                <input type="checkbox" name="whitelist_access" />
                Allow Whitelist Access
            </label>
        </div>
        <div class="field">
            <label class="label">
                <input type="checkbox" name="account_access" />
                Allow Account Access
            </label>
        </div>
        <div class="field">
            <label class="label">
                <input type="checkbox" name="role_access" />
                Allow Characters Access
            </label>
        </div>
        <div class="field">
            <label class="label">
                <input type="checkbox" name="server_access" />
                Allow Server Configuration Access
            </label>
        </div>
        <div class="field">
            <label class="label">
                <input type="checkbox" name="serverctrl_access" />
                Allow Server Control Access
            </label>
        </div>
        <div class="field">
            <div class="control">
                <button type="submit" class="button is-primary">Create GM User</button>
            </div>
        </div>
    </form>
</div>
<script>
   function showTab(tabId) {
          var tabs = document.querySelectorAll('.tab');
          var tabContents = document.querySelectorAll('.tab-content');

          tabs.forEach(function(tab) {
              tab.classList.remove('is-active');
          });

          tabContents.forEach(function(content) {
              content.classList.remove('active');
          });

          document.querySelector('.tab[data-tab="' + tabId + '"]').classList.add('is-active');
          document.getElementById(tabId).classList.add('active');

          // Update the URL with the selected tab
          var url = new URL(window.location.href);
          url.searchParams.set('settings_tab', tabId);
          window.history.pushState(null, '', url.toString());

      }

    // Function to handle initial tab loading
       function loadInitialTab() {
         var urlParams = new URLSearchParams(window.location.search);
         var tabParam = urlParams.get('settings_tab');
         if (tabParam) {
            showTab(tabParam);
        }
      }

  // Load initial tab on page load
      loadInitialTab();
</script>