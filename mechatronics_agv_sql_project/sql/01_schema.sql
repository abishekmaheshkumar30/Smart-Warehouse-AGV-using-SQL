CREATE DATABASE IF NOT EXISTS smart_warehouse_agv;
USE smart_warehouse_agv;

DROP VIEW IF EXISTS vw_agv_mission_performance;
DROP VIEW IF EXISTS vw_material_movement_summary;

DROP TABLE IF EXISTS maintenance_logs;
DROP TABLE IF EXISTS sensor_events;
DROP TABLE IF EXISTS mission_events;
DROP TABLE IF EXISTS missions;
DROP TABLE IF EXISTS materials;
DROP TABLE IF EXISTS rfid_tags;
DROP TABLE IF EXISTS checkpoints;
DROP TABLE IF EXISTS agvs;

CREATE TABLE agvs (
    agv_id INT AUTO_INCREMENT PRIMARY KEY,
    agv_code VARCHAR(20) NOT NULL UNIQUE,
    model_name VARCHAR(60) NOT NULL,
    max_load_kg DECIMAL(8,2) NOT NULL,
    battery_percent DECIMAL(5,2) NOT NULL,
    agv_status ENUM('Available', 'On Mission', 'Charging', 'Maintenance') NOT NULL,
    last_service_date DATE,
    CONSTRAINT chk_agv_load CHECK (max_load_kg > 0),
    CONSTRAINT chk_battery CHECK (battery_percent BETWEEN 0 AND 100)
);

CREATE TABLE checkpoints (
    checkpoint_id INT AUTO_INCREMENT PRIMARY KEY,
    checkpoint_code VARCHAR(20) NOT NULL UNIQUE,
    checkpoint_name VARCHAR(80) NOT NULL,
    warehouse_zone VARCHAR(40) NOT NULL
);

CREATE TABLE rfid_tags (
    tag_id INT AUTO_INCREMENT PRIMARY KEY,
    rfid_uid VARCHAR(40) NOT NULL UNIQUE,
    tag_status ENUM('Active', 'Inactive', 'Damaged') NOT NULL DEFAULT 'Active'
);

CREATE TABLE materials (
    material_id INT AUTO_INCREMENT PRIMARY KEY,
    material_code VARCHAR(30) NOT NULL UNIQUE,
    material_name VARCHAR(100) NOT NULL,
    material_category VARCHAR(60) NOT NULL,
    quantity INT NOT NULL,
    weight_per_unit_kg DECIMAL(8,2) NOT NULL,
    tag_id INT UNIQUE,
    current_checkpoint_id INT,
    CONSTRAINT fk_material_tag FOREIGN KEY (tag_id) REFERENCES rfid_tags(tag_id),
    CONSTRAINT fk_material_checkpoint FOREIGN KEY (current_checkpoint_id) REFERENCES checkpoints(checkpoint_id),
    CONSTRAINT chk_material_quantity CHECK (quantity >= 0),
    CONSTRAINT chk_material_weight CHECK (weight_per_unit_kg >= 0)
);

CREATE TABLE missions (
    mission_id INT AUTO_INCREMENT PRIMARY KEY,
    agv_id INT NOT NULL,
    material_id INT NOT NULL,
    source_checkpoint_id INT NOT NULL,
    destination_checkpoint_id INT NOT NULL,
    assigned_at DATETIME NOT NULL,
    started_at DATETIME,
    completed_at DATETIME,
    mission_status ENUM('Assigned', 'In Progress', 'Completed', 'Cancelled', 'Failed') NOT NULL,
    CONSTRAINT fk_mission_agv FOREIGN KEY (agv_id) REFERENCES agvs(agv_id),
    CONSTRAINT fk_mission_material FOREIGN KEY (material_id) REFERENCES materials(material_id),
    CONSTRAINT fk_mission_source FOREIGN KEY (source_checkpoint_id) REFERENCES checkpoints(checkpoint_id),
    CONSTRAINT fk_mission_destination FOREIGN KEY (destination_checkpoint_id) REFERENCES checkpoints(checkpoint_id)
);

CREATE TABLE mission_events (
    event_id INT AUTO_INCREMENT PRIMARY KEY,
    mission_id INT NOT NULL,
    checkpoint_id INT NOT NULL,
    event_time DATETIME NOT NULL,
    event_type ENUM('RFID Scan', 'Mission Started', 'Checkpoint Reached', 'Destination Reached') NOT NULL,
    CONSTRAINT fk_event_mission FOREIGN KEY (mission_id) REFERENCES missions(mission_id),
    CONSTRAINT fk_event_checkpoint FOREIGN KEY (checkpoint_id) REFERENCES checkpoints(checkpoint_id)
);

CREATE TABLE sensor_events (
    sensor_event_id INT AUTO_INCREMENT PRIMARY KEY,
    agv_id INT NOT NULL,
    event_time DATETIME NOT NULL,
    sensor_type ENUM('Obstacle', 'Battery', 'Line Tracking') NOT NULL,
    event_value DECIMAL(10,2),
    event_status ENUM('Normal', 'Warning', 'Alert') NOT NULL,
    notes VARCHAR(255),
    CONSTRAINT fk_sensor_agv FOREIGN KEY (agv_id) REFERENCES agvs(agv_id)
);

CREATE TABLE maintenance_logs (
    maintenance_id INT AUTO_INCREMENT PRIMARY KEY,
    agv_id INT NOT NULL,
    service_date DATE NOT NULL,
    maintenance_type ENUM('Routine', 'Battery', 'Motor', 'Sensor', 'Wheel') NOT NULL,
    description VARCHAR(255) NOT NULL,
    cost DECIMAL(10,2) DEFAULT 0,
    CONSTRAINT fk_maintenance_agv FOREIGN KEY (agv_id) REFERENCES agvs(agv_id),
    CONSTRAINT chk_maintenance_cost CHECK (cost >= 0)
);
