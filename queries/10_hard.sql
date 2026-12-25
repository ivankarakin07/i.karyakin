with completed_hours as (
    select dl.student_id,
        round(sum(extract(epoch from (upper(dl.lesson_period) - lower(dl.lesson_period))) / 3600.0), 1) as hours_done
    from driving_lesson as dl
    where dl.status = 'completed'
    group by dl.student_id
),
extra_spend as (
    select dl.student_id, sum(es.price) as services_total
    from driving_lesson as dl
    join lesson_service as ls using (driving_lesson_id)
    join extra_service as es using (extra_service_id)
    where dl.status <> 'cancelled'
    group by dl.student_id
)
select s.student_id, s.full_name, ch.hours_done,
    greatest(lc.min_hours - ch.hours_done, 0) as hours_remaining,
    coalesce(es.services_total, 0.00) as services_total
from student as s
join license_category as lc using (license_category_id)
join completed_hours as ch using (student_id)
left join extra_spend as es using (student_id)
where lc.code = 'B'
order by ch.hours_done desc, services_total desc, s.full_name asc;
