WITH RECURSIVE manager_paths (
    start_employee_id,
    current_employee_id,
    path,
    cycle_found
) AS (
    SELECT
        employee_id AS start_employee_id,
        manager_id AS current_employee_id,
        ARRAY[employee_id, manager_id] AS path,
        employee_id = manager_id AS cycle_found
    FROM employee

    UNION ALL

    SELECT
        mp.start_employee_id,
        e.manager_id AS current_employee_id,
        concat(mp.path, ARRAY[e.manager_id]) AS path,
        contains(mp.path, e.manager_id) AS cycle_found
    FROM manager_paths mp
    JOIN employee e
        ON mp.current_employee_id = e.employee_id
    WHERE mp.cycle_found = false
)
SELECT DISTINCT
    element_at(path, cardinality(path)) AS employee_id,
    slice(
        path,
        array_position(path, element_at(path, cardinality(path))),
        cardinality(path) - array_position(path, element_at(path, cardinality(path))) + 1
    ) AS loop
FROM manager_paths
WHERE cycle_found = true
ORDER BY employee_id;
