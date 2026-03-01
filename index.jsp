<%@page import="java.io.*"%>
<%@page import="java.util.*"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="org.apache.commons.lang.StringEscapeUtils"%>
<%@page import="java.security.MessageDigest"%>
<%@page import="org.apache.catalina.util.Base64"%>
<%@include file="WEB-INF/.pwadminconf.jsp"%>
<%!
    String pw_encode(String salt, MessageDigest alg)
	{
		alg.reset();
        alg.update(salt.getBytes());
        byte[] digest = alg.digest();
        salt = Base64.encode(digest).toString();
        return salt;
   	}
%>
<%
  String logFilePath = application.getRealPath("iplog.txt");
    String lastRotatedPath = application.getRealPath("lastrotated.txt");
    String currentClientIP = request.getRemoteAddr();
    StringWriter sw = new StringWriter();
    PrintWriter pw = new PrintWriter(sw);
      Boolean logged = (Boolean)session.getAttribute("ipLogged");
  	SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
    String timestamp = sdf.format(new Date());
     File lastRotatedFile = new File(lastRotatedPath);
     File logFile = new File(logFilePath);
     
     try {
       if(lastRotatedFile.exists()) {
         BufferedReader br = new BufferedReader(new FileReader(lastRotatedFile));
           String lastRotated = br.readLine();
            br.close();
         if(lastRotated != null) {
                SimpleDateFormat logDateFormat = new SimpleDateFormat("yyyy-MM-dd");
            Date lastRotatedDate = logDateFormat.parse(lastRotated);
            Calendar c = Calendar.getInstance();
            c.setTime(lastRotatedDate);
             c.add(Calendar.DATE, 2);
              Date nextRotated = c.getTime();
             Date today = new Date();
              if(today.after(nextRotated)) {
                 if (logFile.exists()) {
                   logFile.delete();
                }
                FileWriter fw = new FileWriter(lastRotatedFile, false);
                 BufferedWriter bw = new BufferedWriter(fw);
                  bw.write(logDateFormat.format(today));
                   bw.close();
               }
           } else
           {
            FileWriter fw = new FileWriter(lastRotatedFile, false);
             BufferedWriter bw = new BufferedWriter(fw);
              bw.write(sdf.format(new Date()).substring(0,10));
               bw.close();
           }
         } else {
          FileWriter fw = new FileWriter(lastRotatedFile, false);
             BufferedWriter bw = new BufferedWriter(fw);
              bw.write(sdf.format(new Date()).substring(0,10));
               bw.close();
         }
     } catch(Exception e) {
        
     }
    
        try {
           if(logged == null || !logged) {
               FileWriter fw = new FileWriter(logFile, true);
            BufferedWriter bw = new BufferedWriter(fw);
             bw.write(timestamp + " - IP: " + currentClientIP + "\n");
            bw.close();
              session.setAttribute("ipLogged", true);
           }
        } catch (IOException e) {
          
        }

%>
<!DOCTYPE html>
<html>

<head>
    <link rel="shortcut icon" href="include/fav.ico">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bulma/css/bulma.min.css">
    <%
        // Get the game version
        String gameVersion = "155"; // default version
        Properties props = new Properties();
        FileInputStream fis_index = null;
        File configFile_index = new File(application.getRealPath("WEB-INF/.pwadminconf.properties"));
        if (configFile_index.exists()) {
            try {
                fis_index = new FileInputStream(configFile_index);
                props.load(fis_index);
                gameVersion = props.getProperty("game_version", "155");
            } catch (IOException e) {
                e.printStackTrace();
            } finally {
                if (fis_index != null) {
                    try {
                        fis_index.close();
                    } catch (IOException e) {
                        e.printStackTrace();
                    }
                }
            }
        } else {
            // Explicitly set the default gameVersion if properties file doesn't exist
            gameVersion = "173";
        }

        // Force dark theme
        String theme = "dark"; // default - FORCE DARK MODE
    %>
    <%-- Conditional CSS loading --%>
    <% if (gameVersion.equals("155")) { %>
        <link rel="stylesheet" href="include/custom_155.css">
    <% } else { %>
        <link rel="stylesheet" href="include/custom.css">
    <% } %>
</head>

<body>
    <%
        boolean enableIPWhitelist = enable_ip_whitelist;
        String clientIP = request.getRemoteAddr();
        boolean ipAllowed = true;
        boolean isGMUser = false;
		Map<String, Boolean> gmAccess = null;
        if (enableIPWhitelist) {
            Object ipAllowedAttribute = session.getAttribute("ipAllowed");
            if (ipAllowedAttribute instanceof Boolean) {
                ipAllowed = (Boolean) ipAllowedAttribute;
            }
        }
        Object gmUserAttribute = session.getAttribute("gmUser");
         if (gmUserAttribute instanceof Boolean) {
              isGMUser = (Boolean) gmUserAttribute;
			   Object gmAccessAttribute = session.getAttribute("gmAccess");
				if(gmAccessAttribute instanceof Map)
					 gmAccess = (Map<String,Boolean>) gmAccessAttribute;
          }



        if (!ipAllowed && !isGMUser) {
    %>
    <section class="hero is-danger is-fullheight">
        <div class="hero-body">
            <div class="container has-text-centered">
                <h1 class="title">Access Denied</h1>
                <h2 class="subtitle">Your IP (<%= clientIP %>) is not on the whitelist.</h2>
            </div>
        </div>
    </section>
    <%
            return;
        }

        if (request.getParameter("logout") != null && request.getParameter("logout").equals("true")) {
            session.removeAttribute("loggedIn");
            session.removeAttribute("ssid");
            session.removeAttribute("ipAllowed");
			session.removeAttribute("gmUser");
			session.removeAttribute("gmAccess");
            response.sendRedirect("index.jsp");
            return;
        }

        boolean isLoggedIn = session.getAttribute("ssid") != null;
        if (!isLoggedIn) {
            response.sendRedirect("login.jsp");
            return;
        }
    %>

    <nav class="navbar" role="navigation" aria-label="main navigation">
        <div class="navbar-brand">
            <a class="navbar-item" href="index.jsp?page=serverctrl">
                <strong>PWADMIN</strong>
            </a>
        </div>

        <div class="navbar-menu">
            <div class="navbar-start">
                <%
                    // Define navbar items as key-value pairs
                    Map<String, String> navbarItems = new LinkedHashMap<String, String>();
					if(isGMUser)
					{
					  if (gmAccess != null) {
						 if(gmAccess.get("settings") != null && gmAccess.get("settings"))
							   navbarItems.put("settings", "Settings");
						 if(gmAccess.get("account") != null && gmAccess.get("account"))
							    navbarItems.put("account", "Accounts");
						 if(gmAccess.get("role") != null && gmAccess.get("role"))
								navbarItems.put("role", "Characters");
						 if(gmAccess.get("server") != null && gmAccess.get("server"))
								navbarItems.put("server", "Server Configuration");
						 if(gmAccess.get("serverctrl") != null && gmAccess.get("serverctrl"))
								navbarItems.put("serverctrl", "Server Control");
					  }

					}else {
						navbarItems.put("settings", "Settings");
						navbarItems.put("account", "Accounts");
						navbarItems.put("role", "Characters");
						navbarItems.put("server", "Server Configuration");
						navbarItems.put("serverctrl", "Server Control");
					}

                    // Iterate through navbar items
                    for (Map.Entry<String, String> item : navbarItems.entrySet()) {
                        String key = item.getKey();
                        String value = item.getValue();
                        boolean isActive = key.equals(request.getParameter("page"));
                %>
                    <a href="index.jsp?page=<%= key %>" class="navbar-item <%= isActive ? "is-active" : "" %>">
                        <%= value %>
                    </a>
                <% } %>

                <%-- Add-ons Section --%>
                <div class="navbar-item has-dropdown is-hoverable">
                    <a class="navbar-link" 
                        <% if (!isLoggedIn) { %>style="pointer-events:none;opacity:0.7;"<% } %>>
                        ADDONS
                    </a>

                    <div class="navbar-dropdown">
                        <%
                            // Locate the "addons" directory
                            File addonsDir = new File(request.getRealPath("addons"));

                            // Filter the directory to include only subfolders
                            String[] addonFolders = addonsDir.list(new FilenameFilter() {
                                public boolean accept(File dir, String name) {
                                    return new File(dir, name).isDirectory();
                                }
                            });

                            // Sort the folders alphabetically
                            if (addonFolders != null && addonFolders.length > 0) {
                                java.util.Arrays.sort(addonFolders);

                                // Generate the list of add-ons
                                for (String addonFolder : addonFolders) {
                        %>
                            <a href="index.jsp?page=addons&plugin=<%= addonFolder %>" class="navbar-item">
                                <b>?</b> <%= addonFolder %>
                            </a>
                        <%
                                }
                            } else {
                        %>
                            <div class="navbar-item">No add-ons available</div>
                        <%
                            }
                        %>
                        <hr class="navbar-divider">
                        <a href="http://pwadmin.codeplex.com/Thread/List.aspx" target="_blank" class="navbar-item">
                            Search Plugins...
                        </a>
                    </div>
                </div>
            </div>

            <div class="navbar-end">
                <% if (isLoggedIn) { %>
                <div class="navbar-item">
                    <a href="index.jsp?logout=true" class="button is-danger">Logout</a>
                </div>
                <% } %>
            </div>
        </div>
    </nav>

    <section class="section">
        <div class="container">
            <%
                if (isLoggedIn) {
                    String pageParam = request.getParameter("page");
                    if (pageParam == null) {
                        pageParam = "serverctrl"; // Default page
                    }

                     if (isGMUser && gmAccess != null) {
						  boolean hasAccess = false;
						   if (pageParam != null) {
								  if (gmAccess.get(pageParam) != null)
									 hasAccess = gmAccess.get(pageParam);
							  }

						   if(!hasAccess)
							  {
								  pageParam = "serverctrl";
								   out.print("<p style=\"color:red\">Access denied. Redirecting to default page.</p>");

							  }

					 }
                    String includePath;
                    if ("settings".equals(pageParam)) {
                        includePath = (gameVersion.equals("155") ? "/155/settings.jsp" : "settings.jsp");
                    } else if ("account".equals(pageParam)) {
                        includePath = (gameVersion.equals("155") ? "/155/account.jsp" : "account.jsp");
                    } else if ("role".equals(pageParam)) {
                        includePath = (gameVersion.equals("155") ? "/155/role.jsp" : "role.jsp");
                    }  else if ("rolegui".equals(pageParam)) {
                         includePath =  (gameVersion.equals("155") ? "/155/rolegui.jsp" : "rolegui.jsp");
                    }
                    else if ("server".equals(pageParam)) {
                        includePath = (gameVersion.equals("155") ? "/155/server.jsp" : "server.jsp");
                    } else if ("serverctrl".equals(pageParam)) {
                        includePath = (gameVersion.equals("155") ? "/155/serverctrl.jsp" : "serverctrl.jsp");
                    } else if ("addons".equals(pageParam)) {
                        if (request.getParameter("plugin") != null) {
                            out.print("<iframe src=\"addons/" + request.getParameter("plugin") + "/\" width=\"100%\" height=\"600px\" frameborder=\"0\"></iframe>");
                        } else {
                            out.print("<p>No add-ons selected.</p>");
                        }
                        includePath = null; // No JSP file for addons
                    } else {
                        includePath = null; // Invalid page
                        out.print("<p>Page not found.</p>");
                    }

                    if (includePath != null) {
            %>
                        <jsp:include page="<%= includePath %>" />
            <%
                    }
                }
            %>
        </div>
    </section>
</body>

</html>