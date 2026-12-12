-- Количество строк: во всех таблицах должно быть >= 50
SELECT 'restaurant' AS table_name, COUNT(*) AS rows_count FROM restaurant
UNION ALL SELECT 'client', COUNT(*) FROM client
UNION ALL SELECT 'address', COUNT(*) FROM address
UNION ALL SELECT 'category', COUNT(*) FROM category
UNION ALL SELECT 'menu', COUNT(*) FROM menu
UNION ALL SELECT 'dish', COUNT(*) FROM dish
UNION ALL SELECT 'promocode', COUNT(*) FROM promocode
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_item', COUNT(*) FROM order_item
UNION ALL SELECT 'courier', COUNT(*) FROM courier
UNION ALL SELECT 'delivery', COUNT(*) FROM delivery
UNION ALL SELECT 'payment', COUNT(*) FROM payment
ORDER BY table_name;

-- Проверка адреса: заказ должен ссылаться на адрес своего клиента (0 строк)
SELECT o.order_id, o.client_id, a.client_id AS address_client_id
FROM orders o JOIN address a ON a.address_id=o.address_id
WHERE o.client_id <> a.client_id;

-- Примеры связей 1:N
SELECT client_id, COUNT(*) AS address_count FROM address
GROUP BY client_id HAVING COUNT(*) > 1 ORDER BY client_id;

SELECT order_id, COUNT(*) AS positions_count FROM order_item
GROUP BY order_id HAVING COUNT(*) > 1 ORDER BY order_id;

SELECT courier_id, COUNT(*) AS deliveries_count FROM delivery
GROUP BY courier_id HAVING COUNT(*) > 1 ORDER BY courier_id;
