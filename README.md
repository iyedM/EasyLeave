# EasyLeave - Leave Management System

EasyLeave is a comprehensive web application designed to streamline the process of managing employee leave requests. It supports multiple roles, each with specific permissions and interactive dashboards.

## 🚀 How to Run the Project

### 1. Prerequisites
Ensure you have the following installed on your system:
- [Docker](https://docs.docker.com/get-docker/)
- [Docker Compose](https://docs.docker.com/compose/install/)

### 2. Initial Setup
If you haven't already, create your environment configuration:
```bash
cp .env.example .env
```

### 3. Start the Application
To start the project in development mode, run:
```bash
# Using the Makefile (recommended)
make dev-build

# OR directly with Docker Compose
docker compose -f docker-compose.dev.yml up --build
```

The application will be available at:
- **Frontend**: `http://localhost:3000`
- **Backend API**: `http://localhost:5000`

### 4. Stopping the Application
To stop the servers and remove the containers, run:
```bash
# Using the Makefile
make down

# OR directly with Docker Compose
docker compose -f docker-compose.dev.yml down
```

### 5. Database Seeding (Optional)
If the database is empty or you want to reset the test data, run:
```bash
docker exec -i smartHome_postgres_dev psql -U postgres -d smarthome_db < seed.sql
```

---

## 👥 Test Accounts
All accounts use the password: **`admin123`**

| Role | Email | Purpose |
| :--- | :--- | :--- |
| **Admin** | `admin@easyleave.com` | Full system access, all requests visibility |
| **HR** | `hr@easyleave.com` | Reports, Calendar, Employee monitoring |
| **Manager** | `manager@easyleave.com` | Approve/Reject requests for teams |
| **Employee** | `iyed@easyleave.com` | Submit requests, check balances |
| **Employee 1** | `employee1@easyleave.com` | Sample employee data |
| **Employee 2** | `employee2@easyleave.com` | Sample employee data |

---

## ✨ Key Features

- **Multi-Role Access**: Dedicated interfaces for Admin, RH, Managers, and Employees.
- **Leave Requests**: Employees can submit, view, and delete (if pending) leave requests.
- **Approvals Workflow**: Managers can approve or reject requests with comments.
- **Live Dashboards**: Interactive charts and statistics for leave balances and trends.
- **Real-time Calendar**: Visual tracking of all leaves (role-dependent visibility).
- **Security**: JWT-based authentication (ReCAPTCHA is visual-only for easier testing).
- **Modern UI**: Fully responsive design with Dark/Light mode.

---

## 🛠 Project Structure
- `/client`: React frontend application.
- `/server`: Node.js Express backend API.
- `/nginx`: Load balancer and static file service configuration.
- `docker-compose.dev.yml`: Development environment configuration.
