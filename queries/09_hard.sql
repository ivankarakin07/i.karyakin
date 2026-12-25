with student_counts as (
    select license_category_id, count(*) as students_count
    from student
    group by license_category_id
),
lesson_stats as (
    select st.license_category_id,
        count(*) as total_lessons,
        count(*) filter (where dl.status = 'completed') as completed_lessons,
        count(*) filter (where dl.status = 'cancelled') as cancelled_lessons
    from driving_lesson as dl
    join student as st using (student_id)
    group by st.license_category_id
)
select lc.code as category_code, lc.title,
    coalesce(sc.students_count, 0) as students_count,
    coalesce(ls.completed_lessons, 0) as completed_lessons,
    coalesce(ls.cancelled_lessons, 0) as cancelled_lessons,
    coalesce(round(100.0 * ls.cancelled_lessons / nullif(ls.total_lessons, 0), 1), 0.0) as cancel_rate_pct
from license_category as lc
left join student_counts as sc using (license_category_id)
left join lesson_stats as ls using (license_category_id)
order by students_count desc, lc.code asc;
