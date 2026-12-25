select i.instructor_id, i.full_name, count(dl.driving_lesson_id) as completed_lessons
from instructor as i
left join driving_lesson as dl
    on dl.instructor_id = i.instructor_id and dl.status = 'completed'
where i.is_active = true
group by i.instructor_id, i.full_name
order by completed_lessons desc, i.full_name asc;
