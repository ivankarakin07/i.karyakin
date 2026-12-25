select instructor_id, full_name, hourly_rate
from instructor
where is_active = true
order by hourly_rate desc, full_name asc
limit 5;
