SELECT r.name AS restaurant,
       COUNT(o.order_id) AS orders_total,
       COUNT(*) FILTER (WHERE o.status = 'cancelled') AS cancelled,
       RANK() OVER (ORDER BY COUNT(*) FILTER (WHERE o.status = 'cancelled') DESC) AS cancel_rank
FROM restaurant r
JOIN orders o ON o.restaurant_id = r.restaurant_id
GROUP BY r.restaurant_id, r.name
ORDER BY cancel_rank, r.name;

SELECT c.client_id, c.name, o.order_id, o.created_at, o.total_amount,
       SUM(o.total_amount) OVER (PARTITION BY c.client_id ORDER BY o.created_at) AS running_spent,
       ROW_NUMBER() OVER (PARTITION BY c.client_id ORDER BY o.created_at) AS order_no
FROM client c
JOIN orders o ON o.client_id = c.client_id
WHERE o.status <> 'cancelled'
ORDER BY c.client_id, o.created_at;

SELECT c.client_id, c.name, c.email, COUNT(o.order_id) AS orders_cnt
FROM client c
JOIN orders o ON o.client_id = c.client_id
WHERE o.status IN ('done', 'paid')
GROUP BY c.client_id, c.name, c.email
HAVING AVG(o.total_amount) > (SELECT AVG(total_amount) FROM orders WHERE status IN ('done', 'paid'))
ORDER BY orders_cnt DESC, c.name;

SELECT d.dish_id, d.name, cat.name AS category, d.price,
       ROUND(AVG(d.price) OVER (PARTITION BY d.category_id), 2) AS avg_category_price,
       RANK() OVER (PARTITION BY d.category_id ORDER BY d.price DESC) AS price_rank
FROM dish d
JOIN category cat ON cat.category_id = d.category_id
WHERE d.is_available
ORDER BY cat.name, price_rank;

SELECT d.dish_id, d.name, cat.name AS category, SUM(oi.quantity) AS sold
FROM dish d
JOIN category cat ON cat.category_id = d.category_id
JOIN order_item oi ON oi.dish_id = d.dish_id
JOIN orders o ON o.order_id = oi.order_id
WHERE o.status IN ('done', 'paid')
GROUP BY d.dish_id, d.name, cat.name
ORDER BY sold DESC, d.name
LIMIT 10;

SELECT cr.courier_id, cr.name, cr.transport,
       COUNT(dl.delivery_id) AS deliveries_cnt,
       ROUND(SUM(dl.distance_km), 1) AS km_total,
       RANK() OVER (ORDER BY COUNT(dl.delivery_id) DESC) AS place
FROM courier cr
LEFT JOIN delivery dl ON dl.courier_id = cr.courier_id AND dl.status = 'delivered'
GROUP BY cr.courier_id, cr.name, cr.transport
ORDER BY place, cr.name;

SELECT o.order_id, cl.name AS client, r.name AS restaurant, o.total_amount,
       p.method, p.amount AS paid, p.status AS pay_status
FROM orders o
JOIN client cl ON cl.client_id = o.client_id
JOIN restaurant r ON r.restaurant_id = o.restaurant_id
JOIN payment p ON p.order_id = o.order_id
WHERE o.status IN ('done', 'paid')
  AND (p.status <> 'success' OR p.amount <> o.total_amount)
ORDER BY o.order_id;

SELECT EXTRACT(ISODOW FROM o.created_at) AS weekday_no,
       COUNT(*) AS orders_cnt,
       ROUND(AVG(o.total_amount), 2) AS avg_check
FROM orders o
WHERE o.status <> 'cancelled'
GROUP BY 1
ORDER BY weekday_no;

SELECT m.month, m.revenue,
       LAG(m.revenue) OVER (ORDER BY m.month) AS prev_revenue,
       m.revenue - LAG(m.revenue) OVER (ORDER BY m.month) AS diff
FROM (
    SELECT DATE_TRUNC('month', created_at)::date AS month,
           SUM(total_amount) AS revenue
    FROM orders
    WHERE status IN ('done', 'paid')
    GROUP BY 1
) m
ORDER BY m.month;

SELECT pc.code, pc.discount_type, pc.value,
       COUNT(o.order_id) AS orders_cnt,
       COALESCE(SUM(o.discount_amount), 0) AS discount_given
FROM promocode pc
LEFT JOIN orders o ON o.promo_id = pc.promo_id
GROUP BY pc.promo_id, pc.code, pc.discount_type, pc.value
ORDER BY discount_given DESC, pc.code;

SELECT cl.client_id, cl.name, o.order_id, o.created_at, o.total_amount
FROM client cl
JOIN orders o ON o.client_id = cl.client_id
WHERE o.created_at = (SELECT MAX(o2.created_at) FROM orders o2 WHERE o2.client_id = cl.client_id)
ORDER BY o.created_at DESC;

SELECT a.city,
       COUNT(o.order_id) AS orders_cnt,
       ROUND(AVG(dl.distance_km), 2) AS avg_km
FROM address a
JOIN orders o ON o.address_id = a.address_id
JOIN delivery dl ON dl.order_id = o.order_id
WHERE dl.status = 'delivered'
GROUP BY a.city
ORDER BY orders_cnt DESC, a.city;

SELECT r.restaurant_id, r.name, r.rating, x.revenue,
       RANK() OVER (ORDER BY x.revenue DESC) AS revenue_rank
FROM restaurant r
JOIN (
    SELECT restaurant_id, SUM(total_amount) AS revenue
    FROM orders
    WHERE status IN ('done', 'paid')
    GROUP BY restaurant_id
) x ON x.restaurant_id = r.restaurant_id
ORDER BY revenue_rank;

SELECT cl.client_id, cl.name, cl.phone,
       COUNT(o.order_id) AS cancelled_cnt
FROM client cl
JOIN orders o ON o.client_id = cl.client_id
WHERE o.status = 'cancelled'
  AND cl.client_id IN (SELECT client_id FROM address GROUP BY client_id HAVING COUNT(*) > 1)
GROUP BY cl.client_id, cl.name, cl.phone
ORDER BY cancelled_cnt DESC, cl.name;

SELECT cl.client_id, cl.name,
       COUNT(o.order_id) AS orders_cnt,
       COALESCE(SUM(o.total_amount), 0) AS spent,
       CASE
           WHEN SUM(o.total_amount) > (SELECT AVG(total_amount) FROM orders) * 3 THEN 'vip'
           WHEN COUNT(o.order_id) > 0 THEN 'regular'
           ELSE 'new'
       END AS segment
FROM client cl
LEFT JOIN orders o ON o.client_id = cl.client_id AND o.status IN ('done', 'paid')
WHERE cl.status = 'active'
GROUP BY cl.client_id, cl.name
ORDER BY spent DESC, cl.name;