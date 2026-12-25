select extra_service_id, title, price
from extra_service
where price between 1000 and 2000
order by price desc, title asc;
