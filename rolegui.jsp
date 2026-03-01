<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.io.*, java.net.*, org.apache.commons.io.IOUtils" %>
<%@ page import="java.io.File, javax.xml.parsers.DocumentBuilder, javax.xml.parsers.DocumentBuilderFactory, org.w3c.dom.*" %>
<%@ page import="javax.xml.parsers.*" %>
<%@ page import="org.w3c.dom.*" %>
<%@ page import="java.io.ByteArrayInputStream" %>
<%@ page import="java.nio.charset.StandardCharsets" %>
<%@include file="WEB-INF/.pwadminconf.jsp"%>
<!DOCTYPE html>
<html>
<head>
    <title>Display Role Data</title>
    <style>
        body {
            background-color: #2c2c2c;
            color: white;
            font-family: Arial, sans-serif;
        }
        table {
            width: 80%;
            margin: auto;
            border-collapse: collapse;
            background-color: #333;
            border: 1px solid #555;
            margin-bottom: 20px;
        }
        th, td {
            border: 1px solid #555;
            padding: 10px;
            text-align: left;
        }
        th {
            background-color: #444;
            font-weight: bold;
        }
        td input[type="text"], 
        td textarea {
            width: 100%;
            padding: 5px;
            background-color: #555;
            color: white;
            border: 1px solid #777;
            border-radius: 3px;
        }
        td textarea {
            resize: vertical;
        }
        .icon-grid {
            display: flex;
            flex-wrap: wrap;
            gap: 2px;
            justify-content: center;
            margin: 10px auto;
            width: 95%;
        } 
        .icon-grid img {
            width: 38px;
            height: 38px;
            cursor: pointer;
            border: 2px solid transparent;
        }
        .icon-grid img:hover {
            border: 2px solid #f88c8c;
        }             
        .icon-grid-equ { 
            position: relative;
            top: 42%;
            display: flex;
            flex-wrap: wrap;
            gap: 2px;
            justify-content: center;
            margin: 10px auto;
            width: 80%;
        }
        .icon-grid-equ img {
            width: 38px;
            height: 38px;
            cursor: pointer;
            border: 2px solid transparent;
        }
        .icon-grid-equ img:hover {
            border: 2px solid #f88c8c;
        }
        .item-details {
            width: 50%;
            margin: auto;
            background-color: #444;
            padding: 20px;
            border-radius: 5px;
            display: none;
        }
        .item-details div {
            margin-top: 10px;
        }
        .item-area{
            display: flex;
            flex-wrap: wrap;
            gap: 20px;
        }
        .inv-area{ /*scrolling inv*/
            overflow-y: auto;
            margin-top: 84%; 
            height: 36%;
        }
        .bg-inv {  
            position: relative;    
            width: 328px; 
            height: 629px;
            left: 8%; 
            background-image: url('include/inv.png');
            background-size: cover;             
            background-position: center;         
            background-repeat: no-repeat;                  
        }
        .pos0 { /*weapon*/
            position: absolute;
            top: -223%;
            left: 93.2%;
        }
        .pos1 { /*helmet*/
            position: absolute;
            top: -284%;
            left: 78.5%;
        }
       .pos2 { /*neklace*/
            position: absolute;
            top: -223%;
            left: -8%;
        }       
       .pos3 { /*robe*/
            position: absolute;
            top: -223%;
            left: 6.3%;
        }       
       .pos4 { /*chest*/
            position: absolute;
            top: -223%;
            left: 78.5%;
        }       
       .pos5 { /*perdant*/
            position: absolute;
            top: -162%;
            left: 6.3%;
        }              
       .pos6 { /*bottom*/
            position: absolute;
            top: -162%;
            left: 78.5%;
        }             
       .pos7 { /*boots*/
            position: absolute;
            top: -101%;
            left: 78.5%;
        }             
       .pos8 { /*arms*/
            position: absolute;
            top: -162%;
            left: -8%;
        }             
       .pos9 { /*ring*/
            position: absolute;
            top: -101%;
            left: -8%;
        }             
       .pos10 { /*ring*/
            position: absolute;
            top: -101%;
            left: 6.3%;
        }                                    
       .pos11 { /*arrow???*/
            position: absolute;
            top: -101%;
            left: 93.2%;
        }                                   
       .pos12 { /*flying sword*/
            position: absolute;
            top: -284%;
            left: 21%;
        }                                   
       .pos17 { /*weapon charm*/
            position: absolute;
            top: -162%;
            left: 93.2%;
        }                                  
       .pos18 { /*tome*/
            position: absolute;
            top: -223%;
            left: 21%;
        }                                  
       .pos19 { /*emoji*/
            position: absolute;
            top: -284%;
            left: 93.2%;
        }                                   
       .pos20 { /*Guardian Charm*/
            position: absolute;
            top: -284%;
            left: -8%;
        }                                    
       .pos21 { /*Spirit Charm*/
            position: absolute;
            top: -284%;
            left: 6.3%;
        }                                   
       .pos22 { /*bless box*/
            position: absolute;
            top: -162%;
            left: 21%;
        }                                   
       .pos23 { /*genie*/
            position: absolute;
            top: -101%;
            left: 21%;
        }                        
       .pos24 { /*shop item*/
            position: absolute;
            top: -284%;
            left: 64%;
        }                      
       .pos26 { /*emblem*/
            position: absolute;
            top: -223%;
            left: 64%;
        }                      
       .pos27 { /*blessing mark*/
            position: absolute;
            top: -162%;
            left: 64%;
        }                      
       .pos38 { /*star chart*/
            position: absolute;
            top: -101%;
            left: 64%;
        }
    </style>
    <script>
        function showItemDetails(itemName, detailsHtml) {
            const detailsBlock = document.getElementById('item-details');
            detailsBlock.innerHTML = `
                <h2>Item Details</h2>
                <p style="text-align: left;">Item Name : ${itemName}</p>
                <div>${detailsHtml}</div>
            `;
            detailsBlock.style.display = 'block';
        }
    </script>
</head>
<body>
    <%
        int id=0 ;
	    String xml = "";
        String debugOutput="";
        String message="";
        String currentDir = System.getProperty("user.dir");
        String realPath = application.getRealPath("/");
        debugOutput += "<br>Debug: Tomcat run in dir = " + currentDir + "<br>Debug: Real path = " + realPath;
    %>
    <form name="content" action="index.jsp?page=rolegui" method="post" style="margin: 0px;">          
    <div style="text-align: right;"><input name="ident" type="text" value="<% out.print(id); %>"></input> <select name="type" ><option value="id">by ID</option></select> <button class="button is-info is-small">View</button></div>         
    </form>
    <br>
    <h1 class="title has-text-centered">Character Data</h1>
    <br>
    <%
        try {
            id = Integer.parseInt(request.getParameter("ident")); // Parse the ID from the parameter
            debugOutput += "<br>Debug: Loading Character ID = " + id; // Log the loaded ID
    
            // Define the working directory
            File workingDir = new File(pw_server_path + "/gamedbd/");
            debugOutput += "<br>Debug: Working Directory = " + workingDir.getAbsolutePath(); // Log the working directory
    
            // Prepare the command to be executed
            String command = "./gamedbd ./gamesys.conf exportrole " + id;
            debugOutput += "<br>Debug: Command = " + command; // Log the command
    
            // Initialize ProcessBuilder
            ProcessBuilder processBuilder = new ProcessBuilder("/bin/bash", "-c", command);
            processBuilder.directory(workingDir); // Set the working directory for the process
    
            // Initialize result containers
            StringBuilder result = new StringBuilder();
            StringBuilder errorResult = new StringBuilder();
    
            // Start the process
            Process process = processBuilder.start();
    
            // Read output and error streams
            BufferedReader reader = new BufferedReader(new InputStreamReader(process.getInputStream()));
            BufferedReader errorReader = new BufferedReader(new InputStreamReader(process.getErrorStream()));
    
            String linexml;
            while ((linexml = reader.readLine()) != null) {
                result.append(linexml).append("\n");
            }
            while ((linexml = errorReader.readLine()) != null) {
                errorResult.append(linexml).append("\n");
                debugOutput += "<font color=\"#ee0000\"><br>Debug: Process Error Code = " + errorResult + "</font>"; // Log the exit code
            }
    
            // Close readers
            reader.close();
            errorReader.close();
    
            // Wait for process to finish
            int exitCode = process.waitFor();
            debugOutput += "<br>Debug: Process Exit Code = " + exitCode; // Log the exit code
    
            // Handle the process result
            if (exitCode != 0) {
                debugOutput += "<br>Debug: Process Error Output = " + errorResult.toString(); // Log the error output
                message = "<font color=\"#ee0000\"><b>Process exited with error</b></font>"; // Display error message
            } else {
                message = "<font color=\"#00ee00\"><b></b></font>"; // Request succeed  ,display no message
            }
            message = "<font style=\"size: 10em;\" color=\"#ee0000\"><b>" + errorResult.toString() + "</b></font>";
            xml = result.toString(); // Save the result 
            DocumentBuilderFactory factory = DocumentBuilderFactory.newInstance();
            DocumentBuilder builder = factory.newDocumentBuilder();
            ByteArrayInputStream input = new ByteArrayInputStream(xml.getBytes(StandardCharsets.UTF_8));
            Document doc = builder.parse(input);

            // Normalisasi dokumen
            doc.getDocumentElement().normalize();

            // Tampilkan bagian <base>
            NodeList baseList = doc.getElementsByTagName("base");
            if (baseList.getLength() > 0) {
                Node baseNode = baseList.item(0);
                if (baseNode.getNodeType() == Node.ELEMENT_NODE) {
                    Element baseElement = (Element) baseNode;
                    NodeList variableList = baseElement.getElementsByTagName("variable");
    %>   
                    <h2 style="text-align: center;">Base Variables</h2>
                    <table>
                        <thead>
                            <tr><th><h1 style="text-align: center;">Variable Name</h1></th><th><h1 style="text-align: center;">Value</h1></th></tr>
                        </thead>
                        <tbody>
                            <%
                                for (int i = 0; i < variableList.getLength(); i++) {
                                    Node variableNode = variableList.item(i);
                                    if (variableNode.getNodeType() == Node.ELEMENT_NODE) {
                                        Element variableElement = (Element) variableNode;
                                        String name = variableElement.getAttribute("name");
                                        String value = variableElement.getTextContent();
                                        boolean isLongText = value.length() > 50;
                            %>
                                    <tr>
                                        <td><%= name %></td>
                                        <td>
                                            <% if (isLongText) { %>
                                                <textarea id="<%= name + 1 %>" name="<%= name %>" rows="5"><%= value %></textarea>
                                            <% } else { %>
                                                <input id="<%= name + 1 %>"type="text" name="<%= name %>" value="<%= value %>">
                                            <% } %>
                                        </td>
                                    </tr>
                            <%
                                    }
                                }
                            %>
                        </tbody>
                    </table>
    <%
                }
            }

            // Tampilkan bagian <status>
            NodeList statusList = doc.getElementsByTagName("status");
            if (statusList.getLength() > 0) {
                Node statusNode = statusList.item(0);
                if (statusNode.getNodeType() == Node.ELEMENT_NODE) {
                    Element statusElement = (Element) statusNode;
                    NodeList variableList = statusElement.getElementsByTagName("variable");
    %>
                    <h2 style="text-align: center;">Status Variables</h2>
                    <table>
                        <thead>
                            <tr><th><h1 style="text-align: center;">Variable Name</h1></th><th><h1 style="text-align: center;">Value</h1></th></tr>
                        </thead>
                        <tbody>
                            <%
                                for (int i = 0; i < variableList.getLength(); i++) {
                                    Node variableNode = variableList.item(i);
                                    if (variableNode.getNodeType() == Node.ELEMENT_NODE) {
                                        Element variableElement = (Element) variableNode;
                                        String name = variableElement.getAttribute("name");
                                        String value = variableElement.getTextContent();
                                        boolean isLongText = value.length() > 50;
                            %>
                                    <tr>
                                        <td><%= name %></td>
                                        <td>
                                            <% if (isLongText) { %>
                                                <textarea id="<%= name + 2 %>" name="<%= name %>" rows="5"><%= value %></textarea>
                                            <% } else { %>
                                                <input id="<%= name + 2 %>" type="text" name="<%= name %>" value="<%= value %>">
                                            <% } %>
                                        </td>
                                    </tr>
                            <%
                                    }
                                }
                            %>
                        </tbody>
                    </table>
    <%
                }
            }

            // Tampilkan bagian <task>
            NodeList taskList = doc.getElementsByTagName("task");
            if (taskList.getLength() > 0) {
                Node taskNode = taskList.item(0);
                if (taskNode.getNodeType() == Node.ELEMENT_NODE) {
                    Element taskElement = (Element) taskNode;
                    NodeList variableList = taskElement.getElementsByTagName("variable");
    %>
                    <h2 style="text-align: center;">Task Variables</h2>
                    <table>
                        <thead>
                            <tr><th><h1 style="text-align: center;">Variable Name</h1></th><th><h1 style="text-align: center;">Value</h1></th></tr>
                        </thead>
                        <tbody>
                            <%
                                for (int i = 0; i < variableList.getLength(); i++) {
                                    Node variableNode = variableList.item(i);
                                    if (variableNode.getNodeType() == Node.ELEMENT_NODE) {
                                        Element variableElement = (Element) variableNode;
                                        String name = variableElement.getAttribute("name");
                                        String value = variableElement.getTextContent();
                                        boolean isLongText = value.length() > 50;
                            %>
                                    <tr>
                                        <td><%= name %></td>
                                        <td>
                                            <% if (isLongText) { %>
                                                <textarea id="<%= name + 3 %>" name="<%= name %>" rows="5"><%= value %></textarea>
                                            <% } else { %>
                                                <input id="<%= name + 3 %>" type="text" name="<%= name %>" value="<%= value %>">
                                            <% } %>
                                        </td>
                                    </tr>
                            <%
                                    }
                                }
                            %>
                        </tbody>
                    </table>
    <%
                }
            }
            // Tampilkan variabel dasar <pocket>
                NodeList pocketList = doc.getElementsByTagName("pocket");
                if (pocketList.getLength() > 0) {
                    Node pocketNode = pocketList.item(0);
                    if (pocketNode.getNodeType() == Node.ELEMENT_NODE) {
                        Element pocketElement = (Element) pocketNode;
    
                        // Menampilkan hanya variabel langsung di bawah <pocket>
                        NodeList variableList = pocketElement.getChildNodes();
    %>
                        <h2 style="text-align: center;">Pocket Variables</h2>
                        <table>
                            <thead>
                                <tr><th><h1 style="text-align: center;">Variable Name</h1></th><th><h1 style="text-align: center;">Value</h1></th></tr>
                            </thead>
                            <tbody>
                                <%
                                    for (int i = 0; i < variableList.getLength(); i++) {
                                        Node childNode = variableList.item(i);
                                        if (childNode.getNodeType() == Node.ELEMENT_NODE && childNode.getNodeName().equals("variable")) {
                                            Element variableElement = (Element) childNode;
                                            String name = variableElement.getAttribute("name");
                                            String value = variableElement.getTextContent();
                                            boolean isLongText = value.length() > 50;
                                %>
                                        <tr>
                                            <td><%= name %></td>
                                            <td>
                                                <% if (isLongText) { %>
                                                    <textarea id="<%= name + 4 %>" name="<%= name %>" rows="5"><%= value %></textarea>
                                                <% } else { %>
                                                    <input id="<%= name + 4 %>" type="text" name="<%= name %>" value="<%= value %>">
                                                <% } %>
                                            </td>
                                        </tr>
                                <%
                                        }
                                    }
                                %>
                            </tbody>
                        </table>
                <%
                        // Tampilkan variabel dasar <storehouse>
                            NodeList stroreList = doc.getElementsByTagName("storehouse");
                            if (stroreList.getLength() > 0) {
                                Node stroreNode = stroreList.item(0);
                                if (stroreNode.getNodeType() == Node.ELEMENT_NODE) {
                                    Element stroreElement = (Element) stroreNode;
                
                                    // Menampilkan hanya variabel langsung di bawah <pocket>
                                    NodeList stvariableList = stroreElement.getChildNodes();
                %>
                                    <h2 style="text-align: center;">Storehouse Variables</h2>
                                    <table>
                                        <thead>
                                            <tr><th><h1 style="text-align: center;">Variable Name</h1></th><th><h1 style="text-align: center;">Value</h1></th></tr>
                                        </thead>
                                        <tbody>
                                            <%
                                                for (int i = 0; i < stvariableList.getLength(); i++) {
                                                    Node childNode = stvariableList.item(i);
                                                    if (childNode.getNodeType() == Node.ELEMENT_NODE && childNode.getNodeName().equals("variable")) {
                                                        Element variableElement = (Element) childNode;
                                                        String name = variableElement.getAttribute("name");
                                                        String value = variableElement.getTextContent();
                                                        boolean isLongText = value.length() > 50;
                                            %>
                                                    <tr>
                                                        <td><%= name %></td>
                                                        <td>
                                                            <% if (isLongText) { %>
                                                                <textarea id="<%= name + 6 %>" name="<%= name %>" rows="5"><%= value %></textarea>
                                                            <% } else { %>
                                                                <input id="<%= name + 6 %>" type="text" name="<%= name %>" value="<%= value %>">
                                                            <% } %>
                                                        </td>
                                                    </tr>
                                            <%
                                                    }
                                                }
                                            }
                                        }
                                            %>
                                        </tbody>
                                    </table>                        
    <%              
                    //Display <Equiptment>
                    NodeList invList = doc.getElementsByTagName("inv");
    %>
    <div class="item-area">
    <div class="bg-inv">                 
                    <div class="icon-grid-equ">
                        <%
                        if (invList.getLength() > 0) {
                            // Iterate over each <inv> element
                            for (int i = 0; i < invList.getLength(); i++) {
                                Node invNode = invList.item(i);
                                if (invNode.getNodeType() == Node.ELEMENT_NODE) {
                                    Element invElement = (Element) invNode;
                                    
                                    // Prepare HTML to display the variables for each <inv>
                                    NodeList eqvariableList = invElement.getChildNodes();
                                    StringBuilder detailsHtml = new StringBuilder();
                                    String itemId = "";                
                                                
                                    for (int j = 0; j < eqvariableList.getLength(); j++) {
                                        Node childNode = eqvariableList.item(j);
                                        if (childNode.getNodeType() == Node.ELEMENT_NODE && childNode.getNodeName().equals("variable")) {
                                            Element variableElement = (Element) childNode;
                                            String name = variableElement.getAttribute("name");
                                            String value = variableElement.getTextContent();
                
                                            // If it's the 'id' variable, store the itemId for the image lookup
                                            if (name.equals("id")) {
                                                itemId = value;
                                            }
                                            detailsHtml.append("<table style='width: 100%; margin-bottom: 10px;'>"); // Tabel dimulai
                                            detailsHtml.append("<tr><td style='width: 30%; padding-right: 10px;'><label>").append(name).append("</label></td>");
                                            detailsHtml.append("<td><input id='").append(name).append(5).append("' name='").append(name).append(5).append("'type='text' value='").append(value).append("'style='width: 100%;'></td></tr>");
                                            detailsHtml.append("</table>");
                                        }
                                    }
                
                                    // Membaca nama item dari file eksternal
                                    String itemName = "Unknown Item"; // Default value
                                    String filePath = realPath + "include/item.txt"; // Sesuaikan lokasi file
                                    BufferedReader br = null;
                                    try {
                                        br = new BufferedReader(new FileReader(filePath));
                                        String line;
                                        while ((line = br.readLine()) != null) {
                                            line = line.trim();
                                            if (line.matches("\\S+\\s\".*\"")) {
                                                String[] parts = line.split("\\s", 2);
                                                String text = parts[1].replaceAll("^\"|\"$", "");
                
                                                if (parts[0].equals(itemId)) {
                                                    itemName = text;
                                                    break;
                                                }
                                            }
                                        }
                                    } catch (IOException e) {
                                        itemName = "Error reading file: " + e.getMessage();
                                    } finally {
                                        if (br != null) {
                                            try {
                                                br.close();
                                            } catch (IOException e) {
                                                itemName = "Error closing file: " + e.getMessage();
                                            }
                                        }
                                    }
                
                                    // Logic to handle item image based on 'id'
                                    String imageSrc = "";
                                    String imagePath = realPath + "include/new_icons/" + itemId + ".png";
                                    File imgFile = new File(imagePath);
                                    if (imgFile.exists()) {
                                        imageSrc = "include/new_icons/" + itemId + ".png";
                                    } else {
                                        imageSrc = "include/new_icons/1.png";  // Default image
                                    }

                                    // Contoh string onclick
                                    String onclickValue = detailsHtml.toString();
                                    
                                    // Regex untuk menangkap nilai 'pos5'
                                    String pos5Regex = "id='pos5'.*?value='(\\d+)'";
                                    java.util.regex.Pattern pattern = java.util.regex.Pattern.compile(pos5Regex);
                                    java.util.regex.Matcher matcher = pattern.matcher(onclickValue);
                                    
                                    String pos5Value = "Not Found"; // Default value jika tidak ditemukan
                                    if (matcher.find()) {
                                        pos5Value = matcher.group(1); // Ambil nilai dari grup regex
                                    }
                
                                    // Generate the item icon and onclick action
                                    %>
                                    <img class="pos<%= pos5Value %>" src="<%= imageSrc %>" 
                                         alt="Item <%= itemId %>" 
                                         onclick="showItemDetails(`<%= itemName %>`, `<%= detailsHtml.toString() %>`)"
                                         style="width: 36px; height: 36px;">
                                    <%
                                }
                            }
                        }
                    %>
                </div> <!-- End of icon grid -->
<%
    // Tampilkan daftar item dalam <pocket>
        NodeList itemsList = pocketElement.getElementsByTagName("items");
%>
                <div class="inv-area">
                <p style="text-align: center;">Pocket Items</p>
                <div class="icon-grid">
                    <%
                        for (int i = 0; i < itemsList.getLength(); i++) {
                            Node itemNode = itemsList.item(i);
                            if (itemNode.getNodeType() == Node.ELEMENT_NODE) {
                                Element itemElement = (Element) itemNode;
                                String itemId = "";
                                StringBuilder detailsHtml = new StringBuilder();

                                NodeList itemVariables = itemElement.getElementsByTagName("variable");
                                for (int j = 0; j < itemVariables.getLength(); j++) {
                                    Node variableNode = itemVariables.item(j);
                                    if (variableNode.getNodeType() == Node.ELEMENT_NODE) {
                                        Element variableElement = (Element) variableNode;
                                        String varName = variableElement.getAttribute("name");
                                        String varValue = variableElement.getTextContent();

                                        detailsHtml.append("<table style='width: 100%; margin-bottom: 10px;'>"); // Tabel dimulai
                                        detailsHtml.append("<tr><td style='width: 30%; padding-right: 10px;'><label>").append(varName).append("</label></td>");
                                        detailsHtml.append("<td><input id='").append(varName).append(4).append("' name='").append(varName).append(4).append("' type='text' value='").append(varValue).append("'style='width: 100%;'></td></tr>");
                                        detailsHtml.append("</table>");

                                        if (varName.equals("id")) {
                                            itemId = varValue;
                                        }
                                    }
                                }

                                if (!itemId.isEmpty()) {
                                    // Lokasi file teks
                                    String filePath = realPath + "include/item.txt"; // Sesuaikan lokasi file
                                    String itemIdParam =itemId;
                                    String resultText = "Uknown Name"; // Default jika itemId tidak ditemukan
                                
                                    BufferedReader br = null; // Deklarasi BufferedReader
                                    try {
                                        if (itemIdParam != null && !itemIdParam.trim().isEmpty()) { // Validasi itemId non-null dan tidak kosong
                                            br = new BufferedReader(new FileReader(filePath)); // Inisialisasi BufferedReader
                                            String line;
                                
                                            while ((line = br.readLine()) != null) {
                                                // Pisahkan itemId dan teks jika sesuai format
                                                line = line.trim();
                                                if (line.matches("\\S+\\s\".*\"")) { // Menggunakan regex untuk mencocokkan format
                                                    String[] parts = line.split("\\s", 2); // Pisahkan menjadi dua bagian
                                                    String text = parts[1].replaceAll("^\"|\"$", ""); // Hilangkan tanda kutip
                                                    
                                                    if (parts[0].equals(itemIdParam)) { // Bandingkan itemId (parts[0]) dengan itemIdParam
                                                        resultText = text;
                                                        break;
                                                    }
                                                }
                                            }
                                        }
                                    } catch (IOException e) {
                                        resultText = "Error reading file: " + e.getMessage();
                                    } finally {
                                        // Tutup BufferedReader jika tidak null
                                        if (br != null) {
                                            try {
                                                br.close();
                                            } catch (IOException e) {
                                                resultText = "Error closing file: " + e.getMessage();
                                            }
                                        }
                                    }                                                              

                                
                                String imageSrc ="";
                                String imagePath = realPath + "include/new_icons/" + itemId + ".png";
                                File imgFile = new File(imagePath); 
                                if(imgFile.exists()){
                                    imageSrc="include/new_icons/" + itemId + ".png";
                                } else {
                                    imageSrc="include/new_icons/1.png";
                                }
                                %>
                                <img src="<%= imageSrc %>" 
                                 alt="Item <%= itemId %>" 
                                 onclick="showItemDetails(`<%= resultText %>`,`<%= detailsHtml.toString() %>`)"
                                 style="width: 38px; height: 38px;"><!-- Sesuaikan ukuran gambar sesuai kebutuhan -->
                                <%
                                }
                            }
                        }
                    %>
                </div>
 <%
                // Get the <storehouse> node
                NodeList storehouseList = doc.getElementsByTagName("storehouse");
%>
            
            <p style="text-align: center;">Storehouse Items</p>
            <div class="icon-grid">
                <%
                if (storehouseList.getLength() > 0) {
                    // Iterate over the <storehouse> element(s)
                    for (int i = 0; i < storehouseList.getLength(); i++) {
                        Node storehouseNode = storehouseList.item(i);
                        if (storehouseNode.getNodeType() == Node.ELEMENT_NODE) {
                            Element storehouseElement = (Element) storehouseNode;
            
                            // Iterate over child elements inside <storehouse> (items, material, generalcard, etc.)
                            NodeList itemNodes = storehouseElement.getChildNodes();
                            for (int j = 0; j < itemNodes.getLength(); j++) {
                                Node itemNode = itemNodes.item(j);
            
                                // Ensure the node is an element and NOT <variable> directly under <storehouse>
                                if (itemNode.getNodeType() == Node.ELEMENT_NODE) {
                                    Element itemElement = (Element) itemNode;
            
                                    // Check if the tag name is relevant (like <items>, <material>, etc.)
                                    String tagName = itemElement.getTagName();
                                    if (!tagName.equals("variable")) {
                                        StringBuilder detailsHtml = new StringBuilder();
                                        String itemId = "";
                                        String itemName = "Unknown Item"; // Default item name
            
                                        // Process the <variable> elements for each item
                                        NodeList itemVariables = itemElement.getElementsByTagName("variable");
                                        for (int k = 0; k < itemVariables.getLength(); k++) {
                                            Node variableNode = itemVariables.item(k);
                                            if (variableNode.getNodeType() == Node.ELEMENT_NODE) {
                                                Element variableElement = (Element) variableNode;
                                                String name = variableElement.getAttribute("name");
                                                String value = variableElement.getTextContent();
            
                                                if (name.equals("id")) {
                                                    itemId = value;
                                                }
            
                                                // Append variable name and value in HTML table format
                                                detailsHtml.append("<table style='width: 100%; margin-bottom: 10px;'>");
                                                detailsHtml.append("<tr><td style='width: 30%; padding-right: 10px;'><label>").append(name).append("</label></td>");
                                                detailsHtml.append("<td><input id='").append(name).append(6).append("' name='").append(name).append(6).append("' type='text' value='").append(value).append("' style='width: 100%;'></td></tr>");
                                                detailsHtml.append("</table>");
                                            }
                                        }
            
                                        // Fetch the item name from the external file
                                        String filePath = realPath + "include/item.txt";
                                        BufferedReader br = null;
                                        try {
                                            br = new BufferedReader(new FileReader(filePath));
                                            String line;
                                            while ((line = br.readLine()) != null) {
                                                line = line.trim();
                                                if (line.matches("\\S+\\s\".*\"")) {
                                                    String[] parts = line.split("\\s", 2);
                                                    String text = parts[1].replaceAll("^\"|\"$", "");
                                                    if (parts[0].equals(itemId)) {
                                                        itemName = text;
                                                        break;
                                                    }
                                                }
                                            }
                                        } catch (IOException e) {
                                            itemName = "Error reading file: " + e.getMessage();
                                        } finally {
                                            if (br != null) {
                                                try {
                                                    br.close();
                                                } catch (IOException e) {
                                                    itemName = "Error closing file: " + e.getMessage();
                                                }
                                            }
                                        }
            
                                        // Generate the item image source based on 'id'
                                        String imageSrc = "";
                                        String imagePath = realPath + "include/new_icons/" + itemId + ".png";
                                        File imgFile = new File(imagePath);
                                        if (imgFile.exists()) {
                                            imageSrc = "include/new_icons/" + itemId + ".png";
                                        } else {
                                            imageSrc = "include/new_icons/1.png"; // Default image if not found
                                        }
            
                                        // Display item icon with onclick action to show details
                                        %>
                                        <div class="icon-item">
                                            <img src="<%= imageSrc %>" 
                                                 alt="Item <%= itemId %>" 
                                                 onclick="showItemDetails(`<%= itemName %>`,`<%= detailsHtml.toString() %>`)"
                                                 style="width: 38px; height: 38px;">
                                        </div>
                                        <%
                                    }
                                }
                            }
                        }
                    }
                }
                %>
            </div> <!-- End of icon grid -->
            </div> <!-- End of inv area -->           
</div><!-- End all inv grid -->
<%           
                }
            }
        } catch (Exception e) {
            out.println("<p style='color: red; text-align: center;'>Error: " + e.getMessage() + "</p>");
        }
%>
    <div id="item-details" class="item-details"></div>
    </div>      
<div class="box mt-5 debug-output"><%=debugOutput%></div>
</body>
</html>