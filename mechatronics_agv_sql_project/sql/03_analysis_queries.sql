USE smart_warehouse_agv;

-- 1. Current AGV fleet status
SELECT agv_status, COUNT(*) AS agv_count
FROM agvs
GROUP BY agv_status
ORDER BY agv_count DESC;

-- 2. Mission count and completion rate by AGV
SELECT a.agv_code,
       COUNT(m.mission_id) AS total_missions,
       SUM(CASE WHEN m.mission_status = 'Completed' THEN 1 ELSE 0 END) AS completed_missions,
       ROUND(
           100.0 * SUM(CASE WHEN m.mission_status = 'Completed' THEN 1 ELSE 0 END)
           / NULLIF(COUNT(m.mission_id), 0), 2
       ) AS completion_rate_percent
FROM agvs a
LEFT JOIN missions m ON a.agv_id = m.agv_id
GROUP BY a.agv_id, a.agv_code
ORDER BY completion_rate_percent DESC;

-- 3. Average completion time by AGV (minutes)
SELECT a.agv_code,
       ROUND(AVG(TIMESTAMPDIFF(MINUTE, m.started_at, m.completed_at)), 2) AS avg_mission_minutes
FROM agvs a
JOIN missions m ON a.agv_id = m.agv_id
WHERE m.mission_status = 'Completed'
GROUP BY a.agv_id, a.agv_code
ORDER BY avg_mission_minutes;

-- 4. Most frequently transported materials
SELECT mat.material_code, mat.material_name,
       COUNT(m.mission_id) AS transport_count
FROM materials mat
LEFT JOIN missions m ON mat.material_id = m.material_id
GROUP BY mat.material_id, mat.material_code, mat.material_name
ORDER BY transport_count DESC;

-- 5. Checkpoint activity based on recorded mission events
SELECT cp.checkpoint_code, cp.checkpoint_name,
       COUNT(me.event_id) AS recorded_visits
FROM checkpoints cp
LEFT JOIN mission_events me ON cp.checkpoint_id = me.checkpoint_id
GROUP BY cp.checkpoint_id, cp.checkpoint_code, cp.checkpoint_name
ORDER BY recorded_visits DESC;

-- 6. Obstacle events by AGV
SELECT a.agv_code,
       COUNT(se.sensor_event_id) AS obstacle_events
FROM agvs a
LEFT JOIN sensor_events se
    ON a.agv_id = se.agv_id AND se.sensor_type = 'Obstacle'
GROUP BY a.agv_id, a.agv_code
ORDER BY obstacle_events DESC;

-- 7. AGVs with battery readings below 30% (latest stored AGV value)
SELECT agv_code, battery_percent, agv_status
FROM agvs
WHERE battery_percent < 30
ORDER BY battery_percent;

-- 8. Mission details with source and destination checkpoint names
SELECT m.mission_id, a.agv_code, mat.material_name,
       src.checkpoint_name AS source_location,
       dest.checkpoint_name AS destination_location,
       m.mission_status
FROM missions m
JOIN agvs a ON m.agv_id = a.agv_id
JOIN materials mat ON m.material_id = mat.material_id
JOIN checkpoints src ON m.source_checkpoint_id = src.checkpoint_id
JOIN checkpoints dest ON m.destination_checkpoint_id = dest.checkpoint_id
ORDER BY m.assigned_at;

-- 9. AGVs with no completed missions (subquery)
SELECT agv_code, model_name
FROM agvs
WHERE agv_id NOT IN (
    SELECT agv_id
    FROM missions
    WHERE mission_status = 'Completed'
);

-- 10. Mission duration classification using CASE
SELECT mission_id, agv_id,
       TIMESTAMPDIFF(MINUTE, started_at, completed_at) AS duration_minutes,
       CASE
           WHEN completed_at IS NULL THEN 'Not completed'
           WHEN TIMESTAMPDIFF(MINUTE, started_at, completed_at) <= 25 THEN 'Quick'
           WHEN TIMESTAMPDIFF(MINUTE, started_at, completed_at) <= 35 THEN 'Moderate'
           ELSE 'Long'
       END AS duration_category
FROM missions;

-- 11. Rank AGVs by number of completed missions (CTE + window function)
WITH agv_totals AS (
    SELECT a.agv_id, a.agv_code,
           SUM(CASE WHEN m.mission_status = 'Completed' THEN 1 ELSE 0 END) AS completed_count
    FROM agvs a
    LEFT JOIN missions m ON a.agv_id = m.agv_id
    GROUP BY a.agv_id, a.agv_code
)
SELECT agv_code, completed_count,
       DENSE_RANK() OVER (ORDER BY completed_count DESC) AS fleet_rank
FROM agv_totals;

-- 12. Maintenance spending by AGV
SELECT a.agv_code,
       COUNT(ml.maintenance_id) AS service_records,
       COALESCE(SUM(ml.cost), 0) AS total_maintenance_cost
FROM agvs a
LEFT JOIN maintenance_logs ml ON a.agv_id = ml.agv_id
GROUP BY a.agv_id, a.agv_code
ORDER BY total_maintenance_cost DESC;

-- 13. Daily completed mission trend
SELECT DATE(completed_at) AS completion_date,
       COUNT(*) AS completed_missions
FROM missions
WHERE mission_status = 'Completed'
GROUP BY DATE(completed_at)
ORDER BY completion_date;

-- 14. CTE: identify AGVs with repeated sensor alerts
WITH alert_summary AS (
    SELECT agv_id, COUNT(*) AS alert_count
    FROM sensor_events
    WHERE event_status = 'Alert'
    GROUP BY agv_id
)
SELECT a.agv_code, COALESCE(s.alert_count, 0) AS alert_count
FROM agvs a
LEFT JOIN alert_summary s ON a.agv_id = s.agv_id
ORDER BY alert_count DESC;
