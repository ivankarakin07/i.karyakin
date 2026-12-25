select s.student_id, s.full_name, s.birth_date, lc.code as category_code, lc.min_hours
from student as s
join license_category as lc using (license_category_id)
where s.birth_date >= date '2005-01-01'
order by s.birth_date desc, s.full_name asc;
