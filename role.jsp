<%@page contentType="text/html; charset=UTF-8" %>
<%@page import="protocol.*"%>
<%@page import="java.io.*"%>
<%@page import="java.text.*"%>
<%@page import="java.util.Iterator"%>
<%@page import="org.apache.commons.lang.StringEscapeUtils"%>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
<%@include file="WEB-INF/.pwadminconf.jsp"%>


<%
	String message = "<br>";
	boolean allowed = false;
    String debugOutput = ""; // For accumulating debugging info
	//Check Login session
	if(request.getSession().getAttribute("ssid") == null)
	{
		out.println("<p align=\"right\"><font color=\"#ee0000\"><b>Login for Character administration...</b></font></p>");
	}
	else
	{
		allowed = true;
	}

				int id=0 ;
				String rolelist = "";
				// read data	
				// Define the working directory
				File workingDir = new File(pw_server_path + "/gamedbd/");
				debugOutput += "<br>Debug: Working Directory = " + workingDir.getAbsolutePath(); // Log the working directory
		
				// Prepare the command to be executed
				String command = "./gamedbd ./gamesys.conf listrole";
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
		
				String line;
				while ((line = reader.readLine()) != null) {
					result.append(line).append("\n");
				}
				while ((line = errorReader.readLine()) != null) {
					errorResult.append(line).append("\n");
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
				rolelist = result.toString(); // Save the result
				debugOutput += "<br>Debug: Game database = " + rolelist; // Log the server output
%>

<!DOCTYPE html>
<html>
<head>
    <title>Role List</title>
    
    <style>
    body, html {
            margin: 0;
            padding: 0;
             width: 100%;
             height: 100%;
            background-color: #121212;
        }
        
        .section {
        padding: 2rem 1rem; /* Keep some padding if you like */
          width: 100%;
         height: 100%;
       
        }
        .container {
             width: 100%;
             height: 100%;
           
           
           
        }
        .role-list-table{
           background-color: #222222;
        }
         .debug-output {
            background-color: #333333;
            color: #ffffff;
            padding: 15px;
            border-radius: 5px;
            margin-top: 20px;
        }
        .debug-output pre {
            white-space: pre-wrap;
             color: #ffffff;
            
            margin: 0;
            
            font-size: 0.8rem;
            
        }
        .pagination{
            background-color: #333333;
            color: #ffffff;
            padding: 10px;
            margin-top: 10px;
            border-radius: 10px;
             width: 100%;
             display: flex;
             justify-content: center;
        }
       
        .pagination-previous,
        .pagination-next {
            background-color: #333333;
            color: white;
            padding: 8px 16px;
            text-decoration: none;
            border-radius: 4px;
            margin: 0 4px;
            display: inline-block;
        }
       .pagination-list{
        
            list-style: none;
            padding: 0;
            margin: 0;
            display: flex;
        }
         .pagination-list li{
           
        }
         .pagination-link {
            background-color: #333333;
            color: white;
             padding: 8px 12px;
            text-decoration: none;
            border-radius: 4px;
             margin: 0 2px;
            display: inline-block;
        }
         a:hover{
                color: #2980b9 !important;
            }
         
        
     
     .table{
         width: 100%;
        
     }
        table{
             background-color: #222222 !important;
        }
         .table th, .table td{
             color: white;
        }
        .button.is-small{
            font-size:0.8rem;
        }
    </style>
</head>
<body>
    <section class="section">
        <div class="container">
            <h1 class="title has-text-centered" style="color: white;">Players List</h1>
            <table class="table is-fullwidth is-striped role-list-table">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Name</th>
                        <th>Class</th>
                        <th>Level</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody>
                    <% 
                    // Split the rolelist into rows
                    String[] rows = rolelist.split("\n");
                    debugOutput += "<br>Debug: Total rows = " + rows.length;
            
                    // Filter rows where ID > 1000
                    List<String> filteredRows = new ArrayList<String>();
                    for (String dataRow : rows) { // variabel "dataRow"
                        String[] columns = dataRow.split(",");
                        try {
                            int roleid = Integer.parseInt(columns[0]);
                            if (roleid > 1000) {
                                filteredRows.add(dataRow); // Only add rows with roleid > 1000
                            }
                        } catch (NumberFormatException e) {
                            // Skip invalid rows
                        }
                    }
            
                    // Convert the filtered rows back to an array
                    rows = filteredRows.toArray(new String[0]);
                    debugOutput += "<br>Debug: Filtered rows count = " + rows.length;
            
                    // Define the number of rows per page
                    int rowsPerPage = 10;
            
                    // Get the current page for pagination (p)
                    int p = 1;
                    String pParam = request.getParameter("p");
            
                    // Debug: check the pagination page parameter
                    debugOutput += "<br>Debug: Pagination page parameter = " + pParam;
            
                    if (pParam != null) {
                        try {
                            p = Integer.parseInt(pParam);
                        } catch (NumberFormatException e) {
                            p = 1; // Default to page 1 if the page parameter is invalid
                        }
                    }
            
                    // Debug: check the pagination page number
                    debugOutput += "<br>Debug: Pagination page = " + p;
            
                    // Calculate the total number of pages based on filtered rows
                    int totalPages = (int) Math.ceil((double) rows.length / rowsPerPage);
                    debugOutput += "<br>Debug: Total pages = " + totalPages;
            
                    // Ensure that p does not exceed the total number of pages
                    if (p > totalPages) {
                        p = totalPages; // Set p to last page if it exceeds totalPages
                    }
            
                    // Calculate the start and end indices for the current page
                    int startIndex = (p - 1) * rowsPerPage;
                    int endIndex = Math.min(startIndex + rowsPerPage, rows.length);
            
                    // Debug: check the startIndex and endIndex
                    debugOutput += "<br>Debug: Start index = " + startIndex + " End index = " + endIndex;
            
                    // Loop through rows and display only the rows for the current page
                    for (int i = startIndex; i < endIndex; i++) {
                        String currentRow = rows[i]; // Menggunakan nama variabel unik "currentRow"
                        String[] columns = currentRow.split(",");
                        if (columns.length < 15) {
                %>
                <tr>
                    <td colspan="5">Invalid data format</td>
                </tr>
                <% 
                            continue;
                        }
            
                        // Get Class/Occupation based on index
                        String occupation = "";
                        switch (Integer.parseInt(columns[4])) {
                            case 0: occupation = "Blademaster"; break;
                            case 1: occupation = "Wizard"; break;
                            case 2: occupation = "Psychic"; break;
                            case 3: occupation = "Venomancer"; break;
                            case 4: occupation = "Barbarian"; break;
                            case 5: occupation = "Assassin"; break;
                            case 6: occupation = "Archer"; break;
                            case 7: occupation = "Cleric"; break;
                            case 8: occupation = "Seeker"; break;
                            case 9: occupation = "Mystic"; break;
                            case 10: occupation = "Duskblade"; break;
                            case 11: occupation = "Stormbringer"; break;
                            case 14: occupation = "Wildwalker"; break;
                            default: occupation = "Unknown"; break;
                        }
                %>
                <tr>
                    <td width="10%"><%= columns[0] %></td> <!-- Role ID -->
                    <td><%= columns[2].replace("\"", "") %></td> <!-- Name -->
                    <td><%= occupation %></td> <!-- Class/Occupation -->
                    <td><%= columns[13] %></td> <!-- Level -->
                    <td>
                        <a href="index.jsp?page=rolexml&ident=<%= columns[0] %>">
                            <button class="button is-info is-small">View XML</button>
                        </a>
                        <a href="index.jsp?page=rolegui&ident=<%= columns[0] %>">
                            <button class="button is-info is-small">View GUI (beta)</button>
                        </a>
                    </td>
                </tr>
                <% } %>                    
                </tbody>
            </table>
            <div class="pagination is-centered" role="navigation" aria-label="pagination" >
                <%
                    // Debug: check the total pages again in pagination
                    debugOutput += "<br>Debug: Total pages in pagination = " + totalPages;

                    if (p > 1) {
                %><a class="pagination-previous" href="index.jsp?page=role&p=<%= p - 1 %>">Previous</a>
                <%}%>
                <ul class="pagination-list">
                <%for (int paginationLink = 1; paginationLink <= totalPages; paginationLink++) {%>
                    <li><a class="pagination-link" href="index.jsp?page=role&p=<%= paginationLink %>"><%= paginationLink %></a></li>
                <%}%>
                </ul>
                <%if (p < totalPages) {%>
                    <a class="pagination-next" href="index.jsp?page=role&p=<%= p + 1 %>">Next</a>
                <%}%>
            </div>

           <!-- <div class="box mt-5 debug-output">
                <h3 class="subtitle">Debug Output</h3>
                <pre><%= "Filtered Rows Count: " + filteredRows.size() %></pre>
            </div>-->
        </div>
    </section>
</body>
</html>