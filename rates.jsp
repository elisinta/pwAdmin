<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="java.sql.*"%>
<%@page import="protocol.*"%>
<%@page import="java.io.*"%>
<%@page import="java.text.*"%>
<%@page import="java.util.*"%>
<%@page import="java.util.Iterator"%>
<%@page import="com.goldhuman.Common.Octets"%>
<%@page import="com.goldhuman.IO.Protocol.Rpc.Data.DataVector"%>
<%@page import="com.goldhuman.auth.*"%>
<%@page import="com.goldhuman.*"%>
<%@page import="org.apache.commons.lang.StringEscapeUtils"%>
<%@include file="WEB-INF/.pwadminconf.jsp"%>

<!DOCTYPE html>
<html>
<head>
    <title>Rates Test Page</title>
</head>
<body>
    <h1>Rates test page - Creez</h1>
    <%
        String confFilePath = "/home/gamed/ptemplate.conf";
        String message = "";
        String traceLog = "";
        String baseValueString = "Base Value is: 1";

        // Rates
        int exp_rate = 0;
        int sp_rate = 0;
        int drop_rate = 0;
        int coins_rate = 0;

        try {
            File file = new File(confFilePath);
            if (!file.exists()) {
                out.println("File does not exist!");
            } else {
                out.println("File exists!");
            }
    
            if (!file.canRead()) {
                out.println("Can not read file!");
            } else {
                out.println("Can read file!");
            }
    
            Scanner scanner = new Scanner(file);
    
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
        } catch (Exception ex) {
            out.println("<br>ERROR: " + ex.getMessage());
        }

    %>
    <p>ptemplate path: <%= confFilePath %></p>
    <p>EXP rate: <%= exp_rate %></p>
    <p>SP rate: <%= sp_rate %></p>
    <p>Drop rate: <%= drop_rate %></p>
    <p>Coin rate: <%= coins_rate %></p>

</body>
</html>
