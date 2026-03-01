<%@page import="java.io.*"%>
<%@page import="java.util.*"%>
<%@page import="java.security.*"%>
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
         String url = "jdbc:mysql://" +  db_host  + ":" + db_port  + "/" + db_database ;
        return DriverManager.getConnection(url,db_user, db_password);
    }


%>
<style>
    body {
        background-color: #333; /* Dark background */
        color: #eee; /* Light text */
    }
    .login-container {
        width: 350px;
        margin: 100px auto;
        padding: 20px;
        border: 1px solid #555; /* Darker border */
        border-radius: 5px;
        background-color: #444; /* Darker container */
    }
    .login-container h2 {
        text-align: center;
        margin-bottom: 20px;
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
        border: 1px solid #777; /* Darker input border */
        border-radius: 3px;
        background-color: #555; /* Darker input background */
        color: #eee; /* Light text for inputs */
    }
    .login-form input[type="image"] {
        display: block;
        margin: 10px auto;
        border: 0px;
    }
	.logout-button {
		display: block;
        margin: 10px auto;
	}
	.error-message {
        color: #ff0000;
        text-align: center;
        margin-bottom: 10px;
    }
     .return-button {
       display: block;
       margin: 10px auto;
       text-align: center;
       padding: 10px 15px;
       background-color: #666; /* a light gray, can adjust to your taste */
       color: white;
       border: none;
       border-radius: 5px;
       text-decoration: none;
       cursor: pointer;
    }
    .return-button:hover {
       background-color: #888; /* darken on hover*/
    }
     #reload-image{
        width: 6%;
    }

</style>

<div class="login-container">
    <h2>Admin Login</h2>
    <%
        String errorMessage = "";
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        boolean initialLogin = false;

        if(request.getParameter("logout") != null && request.getParameter("logout").compareTo("true") == 0)
        {
            request.getSession().removeAttribute("ssid");
            request.getSession().removeAttribute("items");
            request.getSession().removeAttribute("captcha"); // Remove CAPTCHA from session on logout
            request.getSession().removeAttribute("gmUser");
            request.getSession().removeAttribute("gmAccess");
        }

        try {
            conn = getConnection(db_host, db_port, db_database, db_user, db_password);

            // Check if the table exists. If not create it.
           DatabaseMetaData dbm = conn.getMetaData();
           ResultSet tables = dbm.getTables(null, null, "admin_users", null);
            if(!tables.next())
            {
                String createTableSql = "CREATE TABLE admin_users (id INT AUTO_INCREMENT PRIMARY KEY, username VARCHAR(255) UNIQUE NOT NULL, password_hash VARCHAR(255) NOT NULL, salt VARCHAR(255) NOT NULL)";
                pstmt = conn.prepareStatement(createTableSql);
                pstmt.executeUpdate();
            }

            // Check if the table is empty to determine if we should show the initial admin setup or not.
            String countSql = "SELECT COUNT(*) FROM admin_users";
            pstmt = conn.prepareStatement(countSql);
            rs = pstmt.executeQuery();
            rs.next();
            int rowCount = rs.getInt(1);

            initialLogin = rowCount == 0;


          if (initialLogin) {
                 if(request.getMethod().equalsIgnoreCase("POST") && request.getParameter("createadmin") != null)
                 {
                    String enteredUsername = request.getParameter("username");
                    String enteredPassword = request.getParameter("password");
                    String clientIP = request.getRemoteAddr();

                     //generate salt for password
                         String salt = generateSalt();
                         //hash password
                          String hashedPassword = hashPassword(enteredPassword, salt);

                           try {
                                String sql = "INSERT INTO admin_users (username, password_hash, salt) VALUES (?, ?, ?)";
                                pstmt = conn.prepareStatement(sql);
                                pstmt.setString(1, enteredUsername);
                                pstmt.setString(2, hashedPassword);
                                pstmt.setString(3, salt);
                                pstmt.executeUpdate();

                                 request.getSession().setAttribute("ssid", request.getRemoteAddr());
                                 request.getSession().setAttribute("ipAllowed", true); // Set the ipAllowed session attribute

                                 response.sendRedirect("index.jsp");
                                 return;


                           } catch (SQLException e) {
                                errorMessage = "<p class=\"error-message\">Error storing credentials: "+ e.getMessage() +"</p>";
                                 e.printStackTrace();
                           }

                 }else
                   {
                    out.println("<form action=\"login.jsp\" method=\"post\" class=\"login-form\">");
                    out.println(errorMessage);
                    out.println("<input type=\"hidden\" name=\"createadmin\" value=\"true\">");
                    out.println("<label for=\"username\">Username:</label>");
                    out.println("<input type=\"text\" id=\"username\" name=\"username\" required>");
                    out.println("<label for=\"password\">Password:</label>");
                    out.println("<input type=\"password\" id=\"password\" name=\"password\" required>");
                     out.println("<input type=\"image\" src=\"include/btn_login.jpg\" style=\"border: 0px;\"></input>");
                    out.println("</form>");
                }
             }else
               {
                  if(request.getMethod().equalsIgnoreCase("POST"))
                    {
                        if(request.getParameter("username") != null && request.getParameter("password") != null)
                        {
                             String enteredUsername = request.getParameter("username");
                            String enteredPassword = request.getParameter("password");
                             String clientIP = request.getRemoteAddr();
                            boolean ipAllowed = true;
                            String enteredCaptcha = request.getParameter("captcha");
                            String sessionCaptcha = (String) session.getAttribute("captcha");
                            if (sessionCaptcha != null && sessionCaptcha.equals(enteredCaptcha))
                           {
                                    //verify credentials
                                    try {
                                         String sql = "SELECT password_hash, salt FROM admin_users WHERE username = ?";
                                         pstmt = conn.prepareStatement(sql);
                                        pstmt.setString(1,  enteredUsername);
                                        rs = pstmt.executeQuery();

                                         if (rs.next()) {
                                            String storedHash = rs.getString("password_hash");
                                            String salt = rs.getString("salt");

                                                if (BCrypt.checkpw(enteredPassword, storedHash)) {


                                                    if(enable_ip_whitelist)
                                                    {
                                                         ipAllowed = false;
                                                            // Read whitelist from file (implement your own way)
                                                            try {
                                                                File whiteListFile = new File(request.getRealPath("WEB-INF/whitelist.txt"));
                                                                   if(whiteListFile.exists())
                                                                {
                                                                    BufferedReader reader = new BufferedReader(new FileReader(whiteListFile));
                                                                    String line;
                                                                    while((line = reader.readLine()) != null)
                                                                    {
                                                                        if(clientIP.trim().equalsIgnoreCase(line.trim()))
                                                                        {
                                                                            ipAllowed = true;
                                                                            break;
                                                                        }
                                                                    }
                                                                    reader.close();
                                                                }
                                                            }
                                                        catch (IOException e) {
                                                            errorMessage = "Error reading whitelist file.";
                                                            e.printStackTrace();
                                                        }

                                                    }
                                                     if(ipAllowed)
                                                     {
                                                        request.getSession().setAttribute("ssid", request.getRemoteAddr());
                                                        request.getSession().setAttribute("ipAllowed", true); // Set the ipAllowed session attribute
                                                        request.getSession().removeAttribute("gmUser");
                                                        request.getSession().removeAttribute("gmAccess");
                                                        response.sendRedirect("index.jsp");
                                                        return;

                                                     }
                                                    else
                                                     {
                                                            errorMessage = "<p class=\"error-message\">Access denied your IP ("+ clientIP +") is not whitelisted</p>";
                                                     }


                                               }else
                                               {
                                                    //check if gm user
                                                     String gmSql = "SELECT password_hash, salt, settings_access, whitelist_access, account_access, role_access, server_access, serverctrl_access FROM gmpanel_users WHERE username = ?";
                                                      pstmt = conn.prepareStatement(gmSql);
                                                     pstmt.setString(1,  enteredUsername);
                                                     rs = pstmt.executeQuery();

                                                       if (rs.next()) {
                                                            String storedGmHash = rs.getString("password_hash");
                                                           String gmSalt = rs.getString("salt");
                                                            boolean settingsAccess = rs.getBoolean("settings_access");
                                                            boolean whitelistAccess = rs.getBoolean("whitelist_access");
                                                            boolean accountAccess = rs.getBoolean("account_access");
                                                           boolean roleAccess = rs.getBoolean("role_access");
                                                            boolean serverAccess = rs.getBoolean("server_access");
                                                              boolean serverCtrlAccess = rs.getBoolean("serverctrl_access");

                                                          if (BCrypt.checkpw(enteredPassword, storedGmHash)) {

                                                                request.getSession().setAttribute("ssid", request.getRemoteAddr());
                                                                  request.getSession().setAttribute("gmUser", true);

                                                                  Map<String, Boolean> accessMap = new HashMap<String, Boolean>();
                                                                  accessMap.put("settings", settingsAccess);
                                                                  accessMap.put("whitelist", whitelistAccess);
                                                                  accessMap.put("account", accountAccess);
                                                                  accessMap.put("role", roleAccess);
                                                                  accessMap.put("server", serverAccess);
                                                                  accessMap.put("serverctrl", serverCtrlAccess);
                                                                    request.getSession().setAttribute("gmAccess", accessMap);
                                                                   response.sendRedirect("index.jsp");
                                                                    return;

                                                            } else
                                                            {
                                                                   errorMessage = "<p class=\"error-message\">Invalid username or password.</p>";
                                                                 }
                                                        }else
                                                        {
                                                              errorMessage = "<p class=\"error-message\">Invalid username or password.</p>";
                                                       }
                                               }
                                        } else {
                                            
                                            //check if gm user
                                                     String gmSql = "SELECT password_hash, salt, settings_access, whitelist_access, account_access, role_access, server_access, serverctrl_access FROM gmpanel_users WHERE username = ?";
                                                      pstmt = conn.prepareStatement(gmSql);
                                                     pstmt.setString(1,  enteredUsername);
                                                     rs = pstmt.executeQuery();

                                                       if (rs.next()) {
                                                            String storedGmHash = rs.getString("password_hash");
                                                           String gmSalt = rs.getString("salt");
                                                            boolean settingsAccess = rs.getBoolean("settings_access");
                                                            boolean whitelistAccess = rs.getBoolean("whitelist_access");
                                                            boolean accountAccess = rs.getBoolean("account_access");
                                                           boolean roleAccess = rs.getBoolean("role_access");
                                                            boolean serverAccess = rs.getBoolean("server_access");
                                                              boolean serverCtrlAccess = rs.getBoolean("serverctrl_access");

                                                          if (BCrypt.checkpw(enteredPassword, storedGmHash)) {

                                                                request.getSession().setAttribute("ssid", request.getRemoteAddr());
                                                                  request.getSession().setAttribute("gmUser", true);

                                                                  Map<String, Boolean> accessMap = new HashMap<String, Boolean>();
                                                                  accessMap.put("settings", settingsAccess);
                                                                  accessMap.put("whitelist", whitelistAccess);
                                                                  accessMap.put("account", accountAccess);
                                                                  accessMap.put("role", roleAccess);
                                                                  accessMap.put("server", serverAccess);
                                                                  accessMap.put("serverctrl", serverCtrlAccess);
                                                                    request.getSession().setAttribute("gmAccess", accessMap);
                                                                   response.sendRedirect("index.jsp");
                                                                    return;

                                                            } else
                                                            {
                                                                   errorMessage = "<p class=\"error-message\">Invalid username or password.</p>";
                                                                 }
                                                        }else
                                                        {
                                                              errorMessage = "<p class=\"error-message\">Invalid username or password.</p>";
                                                       }
                                        }


                                    } catch (SQLException e) {
                                        errorMessage = "<p class=\"error-message\">Error validating password: "+ e.getMessage() +"</p>";
                                         e.printStackTrace();
                                    }
                             }else
                                   {
                                         errorMessage = "<p class=\"error-message\">Invalid CAPTCHA.</p>";
                                   }
                        }
                    }



                   if(request.getSession().getAttribute("ssid") == null)
                   {
                       out.println("<form action=\"login.jsp\" method=\"post\" class=\"login-form\">");
                        out.println(errorMessage);
                         out.println("<label for=\"username\">Username:</label>");
                        out.println("<input type=\"text\" id=\"username\" name=\"username\" required>");
                         out.println("<label for=\"password\">Password:</label>");
                        out.println("<input type=\"password\" id=\"password\" name=\"password\" required>");
                        out.println("<label for=\"captcha\">Enter the CAPTCHA:</label>");
                        out.println("<input type=\"text\" id=\"captcha\" name=\"captcha\" required>");
                         out.println("<img src=\"include/captcha.jsp\" id=\"captcha-image\" alt=\"CAPTCHA Image\" /><a href=\"#\" onclick=\"reloadCaptcha();\">  <img src=\"include/reload.png\" id=\"reload-image\" title=\"Reload CAPTCHA\"/></a>");  // Show CAPTCHA image
                         out.println("<input type=\"image\" src=\"include/btn_login.jpg\"  style=\"border: 0px;\"></input>");
                         out.println("</form>");
                     }
                    else
                    {
                        out.println("<a href=\"index.jsp?logout=true\" class=\"logout-button\"><img src=\"include/btn_logout.jpg\" border=\"0\"></img></a>");
                    }
               }


        } catch (SQLException e) {
            errorMessage = "<p class=\"error-message\">Database error: " + e.getMessage() + "</p>";
            e.printStackTrace();
        }  finally {
            // Close resources in finally block to ensure they're always closed
            try { if (rs != null) rs.close(); } catch (SQLException e) { e.printStackTrace(); }
            try { if (pstmt != null) pstmt.close(); } catch (SQLException e) { e.printStackTrace(); }
            try { if (conn != null) conn.close(); } catch (SQLException e) { e.printStackTrace(); }

        }


    %>
</div>
<script>
    function reloadCaptcha() {
        var captcha = document.getElementById("captcha-image");
        captcha.src = captcha.src.split('?')[0] + '?' + new Date().getTime();
    }
</script>