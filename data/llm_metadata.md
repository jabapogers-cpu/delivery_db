# Метаданные генерации

- Инструмент: ChatGPT
- Модель: GPT-6
- Дата подготовки: 2026-12-08
- СУБД: PostgreSQL
- Тип данных: синтетические, вымышленные тестовые данные
- Основа: DDL CREATE TABLE, предоставленный автором проекта
- Назначение: заполнение учебной БД доставки еды и проверка связей
- Полный промпт: `generation_prompt.md`
- SQL-данные: `insert_data.sql`
- Проверки: `validation.sql`

Количество строк: restaurant 50; client 50; address 100; category 50; menu 50; dish 100; promocode 50; orders 100; order_item 200; courier 50; delivery 100; payment 100.
