create database bfl;

use bfl;

-- Staff (parent of driver, nonDriving, log)
CREATE TABLE staff (
    staffID INT PRIMARY KEY AUTO_INCREMENT,
    firstName VARCHAR(50),
    lastName VARCHAR(50),
    email VARCHAR(50) UNIQUE,
    phone VARCHAR(12) UNIQUE,
    Staff_address VARCHAR(50),
    dateOfAppointment DATE,
    DOB DATE
);

CREATE TABLE vehicle (
    vehicleID INT PRIMARY KEY AUTO_INCREMENT,
    numberPlate VARCHAR(8) UNIQUE,
    brand VARCHAR(50),
    model VARCHAR(50),
    VIN VARCHAR(50) UNIQUE,
    year YEAR,
    color VARCHAR(20),
    type ENUM('long distance', 'short distance', 'tri-cycle'),
    status ENUM('available', 'in use', 'under maintenance'),
    maxWeight INT,
    fuelCapacity INT
);

CREATE TABLE nonDriving (
    staffID INT PRIMARY KEY AUTO_INCREMENT,
    role ENUM('finance', 'hr', 'mechanic'),
    branch VARCHAR(50),
    salary INT,
    FOREIGN KEY (staffID) REFERENCES staff(staffID)
);

CREATE TABLE driver (
    staffID INT PRIMARY KEY AUTO_INCREMENT,
    licenseNumber VARCHAR(10) UNIQUE,
    code ENUM('A', 'B1', 'C1', 'C1E', 'C', 'CE'),
    distance ENUM('short', 'medium', 'long'),
    medical ENUM('A', 'B', 'C'),
    trafficViolations INT,
    totalwage INT,
    FOREIGN KEY (staffID) REFERENCES staff(staffID)
);

CREATE TABLE customer (
    customerID INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50),
    location VARCHAR(50),
    phone VARCHAR(12) UNIQUE,
    email VARCHAR(50) UNIQUE,
    natureOfCompany VARCHAR(50)
);

CREATE TABLE route (
    routeID INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50),
    stopOvers INT,
    inspectionPoint VARCHAR(50)
);

CREATE TABLE trip (
    tripID INT PRIMARY KEY AUTO_INCREMENT,
    startTime DATETIME,
    startLocation VARCHAR(50),
    odometerStart INT,
    vehicleID INT,
    driverID INT,
    routeID INT,
    customerID INT,
    status ENUM('pending', 'completed', 'en route'),
    finishTime DATETIME,
    finishLocation VARCHAR(50),
    odometerFinish INT,
    FOREIGN KEY (vehicleID) REFERENCES vehicle(vehicleID),
    FOREIGN KEY (driverID) REFERENCES driver(staffID),
    FOREIGN KEY (routeID) REFERENCES route(routeID),
    FOREIGN KEY (customerID) REFERENCES customer(customerID)
);

CREATE TABLE log (
    logID INT PRIMARY KEY AUTO_INCREMENT,
    date_time DATETIME,
    staffID INT,
    FOREIGN KEY (staffID) REFERENCES staff(staffID)
);

CREATE TABLE fuelLog (
    logID INT PRIMARY KEY AUTO_INCREMENT,
    tripID INT,
    driverID INT,
    litres INT,
    costPerLitre INT,
    totalCost INT,
    FOREIGN KEY (logID) REFERENCES log(logID),
    FOREIGN KEY (tripID) REFERENCES trip(tripID),
    FOREIGN KEY (driverID) REFERENCES driver(staffID)
);

CREATE TABLE maintenance (
    logID INT PRIMARY KEY AUTO_INCREMENT,
    staffID INT,
    vehicleID INT,
    driverID INT,
    mechanicID INT,
    odometer INT,
    type VARCHAR(50),
    cost INT,
    nextDueDate DATE,
    FOREIGN KEY (logID) REFERENCES log(logID),
    FOREIGN KEY (staffID) REFERENCES staff(staffID),
    FOREIGN KEY (vehicleID) REFERENCES vehicle(vehicleID),
    FOREIGN KEY (driverID) REFERENCES driver(staffID),
    FOREIGN KEY (mechanicID) REFERENCES nonDriving(staffID)
);

create table insurance (
    policyID int PRIMARY KEY AUTO_INCREMENT,
    vehicleId INT,
    insurer VARCHAR(50),
    policyNumber VARCHAR(50) UNIQUE,
    startDate DATE,
    endDate DATE,
    premiumAmount INT,
    FOREIGN KEY (vehicleId) REFERENCES vehicle(vehicleID)
);

create table payment(
    paymentID int PRIMARY key AUTO_INCREMENT,
    tripID int,
    amount INT,
    method ENUM('cash', 'card', 'mobile money'),
    date DATE,
    status ENUM('pending', 'completed', 'failed'),
    FOREIGN KEY (tripID) REFERENCES trip(tripID)
);

create table audit_log(
    auditID int PRIMARY KEY AUTO_INCREMENT,
    action ENUM('insert', 'update', 'delete'),
    tableName VARCHAR(50),
    recordID INT,
    userID INT,
    timestamp DATETIME,
    FOREIGN KEY (userID) REFERENCES staff(staffID)
);
