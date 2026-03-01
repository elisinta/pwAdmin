<%@page contentType="text/html; charset=GBK"%>
<%@page import="java.lang.*"%>
<%@page import="java.util.*"%>
<%@page import="java.text.*"%>
<%@page import="org.apache.commons.lang.StringEscapeUtils"%>
<%@page import="protocol.*"%>
<%@page import="com.goldhuman.auth.*"%>
<%@page import="com.goldhuman.util.*"%>
<%@page import="org.apache.commons.logging.Log"%>
<%@page import="org.apache.commons.logging.LogFactory"%>
<%@page import="java.sql.*"%>
<%@page import="java.io.*"%>
<%@include file="../../WEB-INF/.pwadminconf.jsp"%>
<%
     out.println("<h1>JSP Starting</h1>");

       out.println("<p>db_host: " + db_host + "</p>");
      out.println("<p>db_port: " + db_port + "</p>");
      out.println("<p>db_database: " + db_database + "</p>");
       out.println("<p>db_user: " + db_user + "</p>");
      out.println("<p>db_password: " + db_password + "</p>");
    // ORIGINALLY CODED BY MARHAZK (MARHAZK@YAHOO.COM)
    // SUPPORTED PW-UWEB v3.5 MODULE (www.perfectworld.sytes.net/pwuweb)
    // COPYRIGHT ALL RIGHT RESERVED BY MARHAZK
    // DEVELOPMENT TEAM : MMORPG-DEV (www.mmorpg-dev.com)
    // VERSION: V2.0
    // FIRST RELEASE: MSSQL ONLY
    // NOTES: MODIFYING THIS PAGE OR/AND REMOVE THE COMMENTS THAT CONTAIN "MarHazK" NAME AS ORIGINAL CODER ARE ILLEGAL UNDER GNU LICENSES
    //
    //
    //
    // SQL INFORMATION
    //
    // NOTES: PLEASE EDIT YOUR <IP ADDRESS>, <USERNAME>, AND <PASSWORD> TO MAKE IT FUNCTIONING
    //
    // for mysql by ADSLPREDATOR, 2008
    // with little changes in code

    Connection connection = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    StringWriter sw = new StringWriter();
    PrintWriter pw = new PrintWriter(sw);

     
    try {
        out.println("<h2>Trying to get Connection</h2>");
        // Get database properties from .pwadminconf.jsp
        String dbHost = db_host;
        String dbPort = db_port;
        String dbName = db_database;
        String dbUser = db_user;
        String dbPass = db_password;
         out.println("<p>Got db details: "+ dbHost +" "+ dbPort +" "+ dbName +" "+ dbUser +"</p>");
        // Construct the database connection URL
        String dbUrl = "jdbc:mysql://" + dbHost + ":" + dbPort + "/" + dbName + "?useUnicode=true&characterEncoding=utf8";

        // Load the database driver and connect
        Class.forName("com.mysql.jdbc.Driver");
         out.println("<p>Loaded driver class</p>");
        connection = DriverManager.getConnection(dbUrl, dbUser, dbPass);
         out.println("<p>Got connection</p>");
     
        //
        //CLEAR UWEBPLAYERS DATABASE
        //
        ps = connection.prepareStatement("DELETE FROM uwebplayers");
        out.println("<p>Executing delete</p>");
        ps.executeUpdate();
      out.println("<p>Finished execute delete</p>");
        //
        //GET USER DB FIRST
        //
       
        ps = connection.prepareStatement("select ID from users ORDER BY ID DESC");
         out.println("<p>Executing user db</p>");
        rs = ps.executeQuery();
      out.println("<p>Got user db</p>");
       RoleBean role = null;
        String tempplayername = null;
        String command = null;
        int index = 0;
        int maxid = 0;
        int roleid = 31;
        int uid = 0;
        int eachacc = 0;
        if(rs.next()) {
                 out.println("<p>Getting Next ID</p>");
                 maxid = Integer.parseInt(rs.getString("ID"));
                 out.println("<p>maxid: " + maxid + "</p>");
        }
       
        rs.close();
        ps.close();

          out.println("<p>Starting role loop</p>");
        while (roleid <= maxid) {
             out.println("<p>role id before process is: " + roleid + "</p>");
            roleid++;
            eachacc++;
             out.println("<p>eachacc: " + eachacc + "</p>");
            try {
                if (eachacc < 16) // ADSLPREDATOR
                {
                    out.println("<p>trying to get role " + roleid + "</p>");
                     ps = connection.prepareStatement("SELECT role_name, role_occupation, role_gender, role_level FROM roles WHERE role_id=?");
                    ps.setInt(1, roleid);
                    rs = ps.executeQuery();
                    
                 if(rs.next()) {
                    role = new RoleBean();
                    role.base.name.setString(rs.getString("role_name"));
                    role.base.cls = rs.getByte("role_occupation");
                    role.base.gender = rs.getByte("role_gender");
                    role.base.status = rs.getByte("role_level");
                    role.status.level = rs.getInt("role_level");

                     
                  out.println("<p>role is not null</p>");
                      out.println("<p>role is: " + role + "</p>");
                    session.setAttribute("gamedb_rolebean", role);
                    tempplayername = null;
                    tempplayername = StringEscapeUtils.escapeHtml(role.base.name.getString());
                     out.println("<p>Tempplayername is " + tempplayername + "</p>");
                    index = 0;
                    index = tempplayername.indexOf("'");
                    StringBuffer playername = new StringBuffer(tempplayername);
                    if (index > 0) {
                        playername.replace(index, index + 1, "?");
                    }
                        out.println("<p>inserting player: " + playername + "</p>");
                    command = "INSERT INTO uwebplayers (roleid, rolename, rolelevel, rolestatus, rolegender, roleprof) VALUES (" + roleid + ", '" + playername + "', " + role.status.level + ", '" + role.base.status + "', '" + role.base.gender + "', '" + role.base.cls + "')";
                      out.println("<p>Executing insert</p>");
                    
                    
                    ps = connection.prepareStatement(command);
                    ps.executeUpdate();
                      out.println("<p>Finished Executing insert</p>");
                    out.println("<br>--100% stored RoleDB: Name:" + tempplayername + " Roleid:" + roleid + " Level:" + role.status.level);
                    //out.println(command);
                   } else {
                    out.println("<p>Role " + roleid + " was null</p>");
                   }
                     rs.close();
                      ps.close();
                } else if (eachacc == 16) // ADSLPREDATOR
                    eachacc = 0;
                else
                    continue;
            } catch (Exception e) {
                out.println("<p>Error during database operations inner loop: " + e.getMessage() + "</p>");
                 e.printStackTrace(pw);
               out.println("<pre>" + StringEscapeUtils.escapeHtml(sw.toString()) + "</pre>");
                 sw.getBuffer().setLength(0);
                 try { if (rs != null) rs.close();  } catch(Exception ex) {}
                  try {if(ps != null) ps.close();} catch (Exception ex) {}
                continue;
            }
        }
        out.println("<p>Finished role loop</p>");
    } catch (Exception e) {
       out.println("<h1>Error during database operations outer loop: " + e.getMessage() + "</h1>");
       e.printStackTrace(pw);
      out.println("<pre>" + StringEscapeUtils.escapeHtml(sw.toString()) + "</pre>");
    } finally {
        try {
           out.println("<p>Closing connections</p>");
          if (rs != null) rs.close();
          if(ps != null) ps.close();
            if (connection != null) connection.close();
              out.println("<p>Closed connection</p>");
        } catch (Exception e) {
            out.println("<h1>Error closing resources: " + e.getMessage() + "</h1>");
            e.printStackTrace(pw);
               out.println("<pre>" + StringEscapeUtils.escapeHtml(sw.toString()) + "</pre>");
        }
    }
        out.println("<h1>JSP Finished</h1>");
%>