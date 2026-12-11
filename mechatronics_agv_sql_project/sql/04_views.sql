USE smart_warehouse_agv;

CREATE OR REPLACE VIEW vw_agv_mission_performance AS
SELECT a.agv_code,
       a.agv_status,
       COUNT(m.mission_id) AS total_missions,
       SUM(CASE WHEN m.mission_status = 'Completed' THEN 1 ELSE 0 END) AS completed_missions,
       ROUND(AVG(
           CASE WHEN m.mission_status = 'Completed'
                THEN TIMESTAMPDIFF(MINUTE, m.started_at, m.completed_at)
           END
       ), 2) AS average_completion_minutes
FROM agvs a
LEFT JOIN missions m ON a.agv_id = m.agv_id
GROUP BY a.agv_id, a.agv_code, a.agv_status;

CREATE OR REPLACE VIEW vw_material_movement_summary AS
SELECT mat.material_code,
       mat.material_name,
       mat.material_category,
       COUNT(m.mission_id) AS total_transport_missions,
       cp.checkpoint_name AS current_location
FROM materials mat
LEFT JOIN missions m ON mat.material_id = m.material_id
LEFT JOIN checkpoints cp ON mat.current_checkpoint_id = cp.checkpoint_id
GROUP BY mat.material_id, mat.material_code, mat.material_name,
         mat.material_category, cp.checkpoint_name;

-- Test the views
SELECT * FROM vw_agv_mission_performance ORDER BY completed_missions DESC;
SELECT * FROM vw_material_movement_summary ORDER BY total_transport_missions DESC;
