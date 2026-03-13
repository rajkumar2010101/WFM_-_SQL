  'NOTE: Please replace table and column names as per your actual database schema. 
         The following SQL queries are designed to provide insights into contact center
          performance based on common WFM metrics and dimensions.'
              'Low Level SQL Queries for Contact Center Data Analysis'

'Share overall adherence % for the selected period.'

SELECT ROUND(AVG(adherence_pct), 2) AS overall_adherence_pct
FROM adherence;

'Provide total productive minutes for Week 3.'

SELECT SUM(productive_minutes) AS total_productive_minutes
FROM adherence
WHERE week_no = 3;

'Please share total calls handled by each agent for a given date.'

SELECT agent_id, SUM(calls_handled) AS total_calls
FROM agent_performance
WHERE date_key = 20250113
GROUP BY agent_id;

'Need forecasted volume for each queue for week 3.'

SELECT queue_id, SUM(forecast_volume) AS total_forecast
FROM forecast
WHERE week_no = 3
GROUP BY queue_id;

'Provide daily service level percentage by queue.'

SELECT queue_id, service_level_pct
FROM serviceLevel
WHERE date_key = 20250113;

'Share list of agents who were absent on a specific day.'

SELECT agent_id
FROM attendance
WHERE date_key = 20250113
AND absent_flag = 1;

'Need average AHT by queue for a day.'

SELECT queue_id, AVG(aht) AS avg_aht
FROM serviceLevel
WHERE date_key = 20250113
GROUP BY queue_id;

'Provide total required FTE by week.'

SELECT week_no, SUM(required_fte) AS total_fte
FROM forecast
GROUP BY week_no;

          'Medium Level SQL Queries for Contact Center Data Analysis'

'Share average adherence by team for the period.
Need team-wise WFM performance view.'

SELECT ag.team_name,
       ROUND(AVG(ad.adherence_pct), 2) AS avg_adherence_pct
FROM adherence ad
JOIN agent ag ON ad.agent_id = ag.agent_id
GROUP BY ag.team_name;

'Identify agents with shrinkage above 10%.
Include agent names for action plan.'

SELECT ag.agent_name, ad.shrinkage_pct
FROM adherence ad
JOIN agent ag ON ad.agent_id = ag.agent_id
WHERE ad.shrinkage_pct > 10;

'Compare forecasted volume vs actual offered calls for each queue for a given date to evaluate forecast accuracy.'

SELECT 
    f.queue_id,
    f.forecast_volume,
    s.offered_calls,
    (s.offered_calls - f.forecast_volume) AS variance
FROM forecast f
JOIN serviceLevel s
ON f.date_key = s.date_key
AND f.queue_id = s.queue_id
WHERE f.date_key = 20250113;

'Provide agent productivity report showing total talk time, hold time, and AHT for each agent for week 3.'

SELECT 
    agent_id,
    SUM(talk_time) AS total_talk_time,
    SUM(hold_time) AS total_hold_time,
    AVG(aht) AS avg_aht
FROM agent_performance
WHERE week_no = 3
GROUP BY agent_id;

'Need daily shrinkage insight — total logged-in agents vs absent agents for a specific date.'

SELECT
    COUNT(DISTINCT agent_id) AS total_agents,
    SUM(CASE WHEN absent_flag = 1 THEN 1 ELSE 0 END) AS absent_agents
FROM attendance
WHERE date_key = 20250113;

           'High Level SQL Queries for Contact Center Data Analysis'

'Provide team-level WFM productivity summary including scheduled, logged-in and productive minutes.
Need consolidated performance view.'

SELECT ag.team_name,
       SUM(ad.scheduled_minutes) AS total_scheduled,
       SUM(ad.logged_in_minutes) AS total_logged_in,
       SUM(ad.productive_minutes) AS total_productive,
       ROUND(AVG(ad.adherence_pct), 2) AS avg_adherence_pct
FROM adherence ad
JOIN agent ag ON ad.agent_id = ag.agent_id
GROUP BY ag.team_name;

'Share supervisor-wise WFM performance including team size, adherence and productivity.
Need leadership performance comparison.'

SELECT ag.supervisor_name,
       COUNT(DISTINCT ad.agent_id) AS agent_count,
       ROUND(AVG(ad.adherence_pct), 2) AS avg_adherence_pct,
       SUM(ad.productive_minutes) AS total_productive_minutes
FROM adherence ad
JOIN agent ag ON ad.agent_id = ag.agent_id
GROUP BY ag.supervisor_name
ORDER BY avg_adherence_pct DESC;

'Provide complete WFM performance view by queue for a specific date including forecast, actual workload, service level, and queue details.'

SELECT
    q.queue_name,
    q.lob,
    q.channel,
    f.forecast_volume,
    f.required_fte,
    s.offered_calls,
    s.answered_calls,
    s.service_level_pct,
    s.asa,
    s.aht
FROM forecast f
JOIN serviceLevel s
ON f.date_key = s.date_key
AND f.queue_id = s.queue_id
JOIN queue q
ON f.queue_id = q.queue_id
WHERE f.date_key = 20250113;