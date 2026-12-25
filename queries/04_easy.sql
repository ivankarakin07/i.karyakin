select count(*) as total_lessons,
       count(*) filter (where status = 'completed') as completed_lessons,
       count(*) filter (where status = 'cancelled') as cancelled_lessons,
       round(avg(score), 2) as avg_score
from driving_lesson
where lower(lesson_period) >= timestamptz '2026-01-01 00:00+03';
