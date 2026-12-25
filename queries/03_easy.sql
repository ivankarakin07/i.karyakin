select distinct lower(lesson_period)::date as lesson_date
from driving_lesson
where status <> 'cancelled'
order by lesson_date asc;
