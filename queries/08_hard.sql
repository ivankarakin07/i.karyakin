with autumn_lessons as (
    select instructor_id, student_id, score
    from driving_lesson
    where status = 'completed'
        and lower(lesson_period) >= timestamptz '2026-10-01 00:00+03'
        and lower(lesson_period) < timestamptz '2026-12-01 00:00+03'
        and score is not null
),
instructor_stats as (
    select instructor_id,
        round(avg(score), 2) as avg_score,
        count(distinct student_id) as students_count,
        count(*) as lessons_count
    from autumn_lessons
    group by instructor_id
    having count(distinct student_id) >= 2
)
select i.full_name, st.avg_score, st.students_count, st.lessons_count,
    rank() over (order by st.avg_score desc) as place
from instructor_stats as st
join instructor as i using (instructor_id)
order by place asc, i.full_name asc;
