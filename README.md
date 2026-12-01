# MUT Bus — Campus Shuttle Reservation System

A full-stack web app for booking shuttle buses around the Nong Chok area for students and staff at Mahanakorn University of Technology (MUT). Passengers book seats and get a QR-code ticket. Drivers scan tickets at each stop, and admins manage routes, vehicles, schedules, and user permissions from one back office.

Built as a course project by an 8-person team in Year 3, Semester 1 (October 2026). Score: **27.6 / 30**.

![Searching for a trip](docs/screenshots/01-search.png)

## Screenshots

| QR-code ticket | Driver: stops and check-in |
|---|---|
| ![Ticket](docs/screenshots/02-ticket.png) | ![Driver page](docs/screenshots/03-driver.png) |

| Admin: schedules | Usage report |
|---|---|
| ![Schedule manager](docs/screenshots/04-schedule.png) | ![Report](docs/screenshots/05-report.png) |

<p align="center"><img src="docs/screenshots/06-mobile.png" alt="Booking page on mobile" width="260"></p>

## Features

### Passengers
- Search trips by pick-up stop, drop-off stop, and travel date
- See live seat availability for each trip
- Hold up to **4 active seats** at a time, across one or more trips
- Get a **QR-code ticket** for each booking
- View booking history and cancel upcoming bookings

### Drivers
- View assigned schedules and the passenger list for each trip
- **Scan passenger QR codes** to check them in with the phone camera
- Record departure and arrival at each stop
- Mark a trip as completed and see a summary of boarded, no-show, and cancelled seats

### Admins and head drivers
- Create and manage schedules, routes, stops, and vehicles
- Manage users, roles, and **per-screen permissions**
- View usage reports (boarded / cancelled / no-show) with charts

### How seat availability works
A seat is counted only on the route segment between the passenger's pick-up and drop-off stops. When someone gets off, that seat can be booked again for the rest of the route. For each trip, the system finds the highest number of booked seats on any segment between the requested stops and subtracts it from the vehicle's capacity.

Passengers who never board are marked **NO_SHOW** automatically once the bus has left their pick-up stop.

## Tech Stack

| Layer | Technology |
|---|---|
| Front-end | React 19, Vite, React Router, Bootstrap 5, Chart.js, SweetAlert2 |
| QR codes | `qrcode.react` (generating tickets), `html5-qrcode` (camera scanning) |
| Back-end | Node.js, Express 5 |
| Database | Oracle Database (`oracledb` driver) |
| Security | bcrypt password hashing, role-based access control |

## Architecture

```
client/  (React + Vite)  ──HTTP/JSON──▶  server/  (Express REST API)  ──▶  Oracle Database
```

- **48 REST API endpoints**, grouped into auth, users/roles/permissions, booking, driver, admin, and reports
- **14 database tables**: `users`, `roles`, `screens`, `role_permissions`, `departments`, `routes`, `route_details`, `stations`, `vehicles`, `vehicle_types`, `schedules`, `trip_logs`, `bookings`, `booking_details`

### Database design

![ER diagram](docs/er-diagram.png)

- A **schedule** is one bus trip on a route. When it is created, the server adds one **trip log** row for every stop on the route, with the expected arrival time.
- A **booking** belongs to a user and holds the QR code. Its **booking details** point to a pickup and a drop-off **trip log**, not just to a station. That is what lets the system count seats per route segment.
- Users, roles, and screens form the permission system: `role_permissions` lists which screens each role can open.

The full schema is in [`database/schema.sql`](database/schema.sql), and the editable diagram is in [`docs/er-diagram.drawio`](docs/er-diagram.drawio).

### Pages and access control

Each page is protected by a screen code. An admin decides which roles can open which screens on the Permission page.

| Route | Screen | Purpose |
|---|---|---|
| `/report` | S01 | Usage reports and charts |
| `/driver` | S02 | Driver schedule, QR check-in, trip logging |
| `/booking` | S03 | Search and book trips, view QR tickets |
| `/employee` | S04 | Manage staff accounts |
| `/passenger` | S05 | Manage passenger accounts |
| `/permission` | S06 | Roles and screen permissions |
| `/schedule` | S07 | Schedules, routes, stops, vehicles |

## Getting Started

### Prerequisites
- Node.js 20 or newer
- An Oracle Database instance

### 0. Database

Run [`database/schema.sql`](database/schema.sql) on an empty schema. In SQL Developer, open the file and press **F5** (Run Script). It creates all 14 tables in the right order.

### 1. Back-end

```bash
cd server
npm install
```

Create `server/.env`:

```env
DB_USER=your_db_user
DB_PASSWORD=your_db_password
DB_HOST=localhost
DB_PORT=1521
DB_SERVICE=your_service_name
PORT=5000
```

```bash
npm start        # runs on http://localhost:5000
```

### 2. Front-end

```bash
cd client
npm install
npm run dev      # runs on http://localhost:5173
```

The front-end calls the API at `http://localhost:5000`.

## Project Structure

```
mut-bus-reservation/
├── database/
│   └── schema.sql               # CREATE TABLE script for all 14 tables
├── docs/
│   ├── er-diagram.png
│   └── er-diagram.drawio
├── client/
│   └── src/
│       ├── Booking.jsx          # passenger search, booking, QR tickets
│       ├── Driver.jsx           # driver schedule, QR scanning, trip logs
│       ├── ScheduleManager.jsx  # admin: schedules, routes, stops, vehicles
│       ├── Permission.jsx       # roles and screen permissions
│       ├── Employee.jsx / Passenger.jsx
│       ├── Report.jsx           # charts and usage reports
│       ├── Login.jsx / Register.jsx
│       ├── ProtectedRoute.jsx   # screen-code route guard
│       └── context/AuthContext.jsx
└── server/
    ├── server.js                # Express app and all API routes
    └── db.js                    # Oracle connection
```
