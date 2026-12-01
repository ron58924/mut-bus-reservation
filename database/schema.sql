-- MUT Bus: Oracle database schema
-- Run this script once on an empty schema (e.g. in SQL Developer: open the file, then F5 "Run Script").
-- Tables are created in dependency order, so every foreign key points to a table that already exists.

-- ---------------------------------------------------------------
-- Access control: departments, roles, screens, users
-- ---------------------------------------------------------------
CREATE TABLE departments (
  dept_code  VARCHAR2(20)  PRIMARY KEY,
  dept_name  VARCHAR2(255) NOT NULL
);

CREATE TABLE roles (
  role_code  VARCHAR2(20) PRIMARY KEY,
  role_name  VARCHAR2(50) NOT NULL
);

CREATE TABLE screens (
  screen_code  VARCHAR2(20)  PRIMARY KEY,
  screen_name  VARCHAR2(255) NOT NULL
);

-- Which screens each role can open, and in what menu order
CREATE TABLE role_permissions (
  role_code    VARCHAR2(20),
  screen_code  VARCHAR2(20),
  seq_no       NUMBER(*,0) NOT NULL,
  PRIMARY KEY (role_code, screen_code),
  FOREIGN KEY (role_code)   REFERENCES roles (role_code)     ON DELETE CASCADE,
  FOREIGN KEY (screen_code) REFERENCES screens (screen_code) ON DELETE CASCADE
);

CREATE TABLE users (
  user_code   VARCHAR2(20)  PRIMARY KEY,
  first_name  VARCHAR2(100) NOT NULL,
  last_name   VARCHAR2(100) NOT NULL,
  email       VARCHAR2(150) NOT NULL UNIQUE,
  username    VARCHAR2(50)  NOT NULL UNIQUE,
  password    VARCHAR2(255) NOT NULL,          -- bcrypt hash, never plain text
  role_code   VARCHAR2(20),
  dept_code   VARCHAR2(20),
  FOREIGN KEY (role_code) REFERENCES roles (role_code)       ON DELETE SET NULL,
  FOREIGN KEY (dept_code) REFERENCES departments (dept_code) ON DELETE SET NULL
);

-- ---------------------------------------------------------------
-- Fleet and routes
-- ---------------------------------------------------------------
CREATE TABLE vehicle_types (
  type_code  VARCHAR2(20)  PRIMARY KEY,
  type_name  VARCHAR2(100) NOT NULL
);

CREATE TABLE vehicles (
  vehicle_code   VARCHAR2(20) PRIMARY KEY,
  type_code      VARCHAR2(20),
  license_plate  VARCHAR2(50) NOT NULL,
  capacity       NUMBER(*,0)  NOT NULL,
  FOREIGN KEY (type_code) REFERENCES vehicle_types (type_code) ON DELETE SET NULL
);

CREATE TABLE stations (
  stop_code  VARCHAR2(20)  PRIMARY KEY,
  stop_name  VARCHAR2(255) NOT NULL
);

CREATE TABLE routes (
  route_code            VARCHAR2(20)  PRIMARY KEY,
  route_name            VARCHAR2(255) NOT NULL,
  total_travel_minutes  NUMBER(*,0)   DEFAULT 0
);

-- The ordered list of stops on each route
CREATE TABLE route_details (
  route_code          VARCHAR2(20),
  stop_code           VARCHAR2(20),
  stop_order          NUMBER(*,0) NOT NULL,
  avg_travel_minutes  NUMBER(*,0) DEFAULT 0,   -- minutes from the previous stop
  CONSTRAINT route_details_pk PRIMARY KEY (route_code, stop_code, stop_order),
  FOREIGN KEY (route_code) REFERENCES routes (route_code)  ON DELETE CASCADE,
  FOREIGN KEY (stop_code)  REFERENCES stations (stop_code) ON DELETE CASCADE
);

-- ---------------------------------------------------------------
-- Trips
-- ---------------------------------------------------------------
-- One bus trip on a route, on a given date
CREATE TABLE schedules (
  schedule_code  VARCHAR2(20) PRIMARY KEY,
  route_code     VARCHAR2(20) NOT NULL,
  vehicle_code   VARCHAR2(20),
  driver_code    VARCHAR2(20),
  start_time     VARCHAR2(8)  NOT NULL,        -- 'HH:MI'
  travel_date    DATE,
  status         VARCHAR2(20) DEFAULT 'ACTIVE',
  FOREIGN KEY (route_code)   REFERENCES routes (route_code)     ON DELETE CASCADE,
  FOREIGN KEY (vehicle_code) REFERENCES vehicles (vehicle_code) ON DELETE CASCADE,
  FOREIGN KEY (driver_code)  REFERENCES users (user_code)       ON DELETE SET NULL
);

-- One row per stop of a trip: expected arrival, actual arrival, actual departure
CREATE TABLE trip_logs (
  log_code            VARCHAR2(20) PRIMARY KEY,
  schedule_code       VARCHAR2(20) NOT NULL,
  stop_code           VARCHAR2(20) NOT NULL,
  expected_timestamp  TIMESTAMP(6) NOT NULL,
  actual_timestamp    TIMESTAMP(6),
  depart_timestamp    TIMESTAMP(6),
  FOREIGN KEY (schedule_code) REFERENCES schedules (schedule_code) ON DELETE CASCADE,
  FOREIGN KEY (stop_code)     REFERENCES stations (stop_code)      ON DELETE CASCADE
);

-- ---------------------------------------------------------------
-- Bookings
-- ---------------------------------------------------------------
CREATE TABLE bookings (
  booking_code       VARCHAR2(20)  PRIMARY KEY,
  user_code          VARCHAR2(20)  NOT NULL,
  booking_timestamp  TIMESTAMP(6)  DEFAULT SYSTIMESTAMP,
  qr_code            VARCHAR2(100) NOT NULL,
  CONSTRAINT fk_booking_user FOREIGN KEY (user_code) REFERENCES users (user_code)
);

-- Pickup and drop-off point at a trip's stop, so seats are counted per route segment
CREATE TABLE booking_details (
  detail_code       VARCHAR2(30) PRIMARY KEY,
  booking_code      VARCHAR2(20) NOT NULL,
  pickup_log_code   VARCHAR2(20) NOT NULL,
  dropoff_log_code  VARCHAR2(20) NOT NULL,
  passenger_count   NUMBER       NOT NULL,
  travel_date       DATE         NOT NULL,
  status            VARCHAR2(20) DEFAULT 'ACTIVE' NOT NULL,  -- ACTIVE, COMPLETED, CANCELLED, NO_SHOW
  CONSTRAINT fk_detail_booking FOREIGN KEY (booking_code)     REFERENCES bookings (booking_code) ON DELETE CASCADE,
  CONSTRAINT fk_detail_pickup  FOREIGN KEY (pickup_log_code)  REFERENCES trip_logs (log_code),
  CONSTRAINT fk_detail_dropoff FOREIGN KEY (dropoff_log_code) REFERENCES trip_logs (log_code)
);
