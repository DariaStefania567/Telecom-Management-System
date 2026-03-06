# 📡 Telecom Management System

## About The Project
Developed a dual-client management system for a telecommunications company, powered by a centralized, normalized MySQL database with a Many-to-Many architecture. Built a dynamic web application using Java/JSP and a desktop GUI using Python/Tkinter. Implemented full CRUD operations across both platforms to manage customers, telecom services, and active subscriptions, featuring secure user authentication, service catalog browsing, and digital contract management.

##  Key Features
* **Multi-Platform Access:** Users can manage their accounts via a Web Portal, while staff can use a Desktop GUI.
* **Centralized Database (Single Source of Truth):** Both applications connect to the same MySQL database in real-time.
* **Full CRUD Operations:** Create, Read, Update, and Delete customer data and active subscriptions directly from the interfaces.
* **Relational Architecture:** Efficient Many-to-Many (M:N) mapping between users and active services, secured with `ON DELETE CASCADE` rules.

## Tech Stack
**Frontend & Backend:**
* **Web Application:** Java, JSP (JavaServer Pages), HTML/CSS, Eclipse IDE
* **Desktop GUI:** Python, Tkinter

**Database:**
* **RDBMS:** MySQL
* **Integration:** JDBC (Java Database Connectivity), `mysql-connector-python`

## Screenshots

**Web Client (Java/JSP):**
![Web App Dashboard](https://github.com/user-attachments/assets/f9e18f03-ed0f-4a68-aca1-29f6b6f298d2)

**Desktop Client (Python/Tkinter):**
![Desktop GUI](https://github.com/user-attachments/assets/b4e8aa53-4f72-4698-9908-bd6625bbaee5)

## Database Structure

![Database Schema](https://github.com/user-attachments/assets/4246873b-410e-4c2e-b349-036fd3df5827)


The core of the system relies on three main tables:
1. `Users` (Authentication and personal details)
2. `Services` (Telecom catalog: Internet, TV, Mobile)
3. `Contracts` (The junction table linking Users to Services)

##  How to Run the Project
1. Import the `database_setup.sql` file into your local MySQL server.
2. Update the database connection credentials (username/password) in both the Java and Python files.
3. **Web App:** Deploy the project on a local server (e.g., Apache Tomcat) via Eclipse.
4. **Desktop App:** Run the Python script (`main.py`) using your terminal or IDE.
