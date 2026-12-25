select es.extra_service_id, es.title, count(*) as orders_count, count(*) * es.price as total_revenue
from extra_service as es
join lesson_service as ls using (extra_service_id)
join driving_lesson as dl using (driving_lesson_id)
where dl.status <> 'cancelled'
group by es.extra_service_id, es.title
having count(*) >= 2
order by total_revenue desc, orders_count desc, es.title asc;
