USE smart_warehouse_agv;

INSERT INTO agvs (agv_code, model_name, max_load_kg, battery_percent, agv_status, last_service_date) VALUES
('AGV-001', 'RFID Line Follower', 100.00, 86.00, 'Available', '2025-05-10'),
('AGV-002', 'Smart Material Carrier', 150.00, 42.00, 'On Mission', '2025-04-22'),
('AGV-003', 'Compact Warehouse Bot', 75.00, 19.00, 'Charging', '2025-03-15'),
('AGV-004', 'Heavy Duty AGV', 250.00, 91.00, 'Maintenance', '2025-01-20');

INSERT INTO checkpoints (checkpoint_code, checkpoint_name, warehouse_zone) VALUES
('CP-01', 'Receiving Bay', 'Inbound'),
('CP-02', 'Raw Material Storage', 'Storage A'),
('CP-03', 'Assembly Station', 'Production'),
('CP-04', 'Quality Inspection', 'Quality'),
('CP-05', 'Finished Goods Area', 'Storage B'),
('CP-06', 'Dispatch Bay', 'Outbound');

INSERT INTO rfid_tags (rfid_uid, tag_status) VALUES
('RFID-A1001', 'Active'),
('RFID-A1002', 'Active'),
('RFID-A1003', 'Active'),
('RFID-A1004', 'Active'),
('RFID-A1005', 'Active');

INSERT INTO materials (material_code, material_name, material_category, quantity, weight_per_unit_kg, tag_id, current_checkpoint_id) VALUES
('MAT-001', 'Motor Assembly', 'Mechanical Component', 10, 4.50, 1, 3),
('MAT-002', 'Sensor Kit', 'Electronic Component', 25, 0.80, 2, 2),
('MAT-003', 'Gearbox Unit', 'Mechanical Component', 8, 12.00, 3, 5),
('MAT-004', 'Control Panel', 'Electrical Component', 5, 7.50, 4, 4),
('MAT-005', 'Battery Module', 'Electrical Component', 12, 9.00, 5, 2);

INSERT INTO missions (agv_id, material_id, source_checkpoint_id, destination_checkpoint_id, assigned_at, started_at, completed_at, mission_status) VALUES
(1, 1, 1, 3, '2025-06-01 08:00:00', '2025-06-01 08:05:00', '2025-06-01 08:25:00', 'Completed'),
(2, 2, 2, 3, '2025-06-01 08:30:00', '2025-06-01 08:35:00', '2025-06-01 08:55:00', 'Completed'),
(1, 3, 2, 5, '2025-06-02 09:00:00', '2025-06-02 09:04:00', '2025-06-02 09:34:00', 'Completed'),
(3, 4, 1, 4, '2025-06-02 10:00:00', '2025-06-02 10:06:00', NULL, 'Failed'),
(2, 5, 2, 6, '2025-06-03 11:00:00', '2025-06-03 11:05:00', '2025-06-03 11:40:00', 'Completed'),
(4, 1, 3, 6, '2025-06-04 12:00:00', NULL, NULL, 'Cancelled'),
(1, 2, 2, 4, '2025-06-05 13:00:00', '2025-06-05 13:03:00', '2025-06-05 13:28:00', 'Completed'),
(2, 3, 5, 6, '2025-06-06 14:00:00', '2025-06-06 14:05:00', NULL, 'In Progress');

INSERT INTO mission_events (mission_id, checkpoint_id, event_time, event_type) VALUES
(1, 1, '2025-06-01 08:05:00', 'RFID Scan'),
(1, 3, '2025-06-01 08:25:00', 'Destination Reached'),
(2, 2, '2025-06-01 08:35:00', 'RFID Scan'),
(2, 3, '2025-06-01 08:55:00', 'Destination Reached'),
(3, 2, '2025-06-02 09:04:00', 'RFID Scan'),
(3, 5, '2025-06-02 09:34:00', 'Destination Reached'),
(4, 1, '2025-06-02 10:06:00', 'RFID Scan'),
(5, 2, '2025-06-03 11:05:00', 'RFID Scan'),
(5, 6, '2025-06-03 11:40:00', 'Destination Reached'),
(7, 2, '2025-06-05 13:03:00', 'RFID Scan'),
(7, 4, '2025-06-05 13:28:00', 'Destination Reached'),
(8, 5, '2025-06-06 14:05:00', 'RFID Scan');

INSERT INTO sensor_events (agv_id, event_time, sensor_type, event_value, event_status, notes) VALUES
(1, '2025-06-01 08:10:00', 'Battery', 84.00, 'Normal', 'Battery level during mission'),
(1, '2025-06-02 09:15:00', 'Obstacle', 1.00, 'Warning', 'Obstacle event recorded on route'),
(2, '2025-06-01 08:40:00', 'Line Tracking', 0.00, 'Normal', 'Path tracking status recorded'),
(2, '2025-06-03 11:20:00', 'Battery', 38.00, 'Warning', 'Battery level below preferred operating threshold'),
(3, '2025-06-02 10:10:00', 'Obstacle', 1.00, 'Alert', 'Obstacle event recorded during mission'),
(3, '2025-06-02 10:12:00', 'Battery', 18.00, 'Warning', 'Low battery observation'),
(4, '2025-06-04 12:15:00', 'Line Tracking', 1.00, 'Alert', 'Line tracking issue noted for inspection');

INSERT INTO maintenance_logs (agv_id, service_date, maintenance_type, description, cost) VALUES
(1, '2025-05-10', 'Routine', 'Routine inspection and wheel alignment check', 1200.00),
(2, '2025-04-22', 'Battery', 'Battery health inspection', 2500.00),
(3, '2025-03-15', 'Sensor', 'RFID and line sensor inspection', 900.00),
(4, '2025-01-20', 'Motor', 'Drive motor inspection and servicing', 3200.00);
