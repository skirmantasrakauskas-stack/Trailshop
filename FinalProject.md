# TrailShop Final Project Package

## Deliverables

- Full schema: [trailshop_schema.sql](trailshop_schema.sql)
- Query file: [trailshop_queries.sql](trailshop_queries.sql)

## ER Diagram

![TrailShop ER diagram](https://i.ibb.co/fdkx5bHD/ddddddddddddddddd.png)

The final schema contains the original TrailShop entities (`categories`, `customers`, `products`, `product_categories`, `orders`, and `order_items`) plus `payments` and the new `reviews` table. `product_categories` resolves the many-to-many relationship between products and categories. `order_items` resolves the many-to-many relationship between orders and products.

## Full Schema

The executable schema is in [trailshop_schema.sql](trailshop_schema.sql). It includes primary and foreign keys, update/delete actions, check constraints, the `payments` and `reviews` tables, and the three required application roles.

## Query File

The final business and reporting queries are in [trailshop_queries.sql](trailshop_queries.sql). They cover catalog display, customer activity, unordered products, revenue, monthly revenue, average ratings, customer totals, and product reviews.

## Reflection

I started this course as a complete beginner. At first, SQL and database design felt confusing, and the amount of homework early on made it hard to enjoy learning. It often felt more like an endless chore than something I was excited to do.

Over time, the pieces started to make sense. I learned how to write more complex SQL using joins, subqueries, aggregates, and transactions, and I began to understand how to plan a database instead of just making tables. I can now see why primary and foreign keys, constraints, and junction tables matter: they help keep related information accurate and prevent invalid or disconnected data.

I also learned that making a database work is only part of the job. Access should be limited to what each role needs, backups matter when something goes wrong, and indexes can help queries as data grows but also have costs. Learning about transactions, SQL injection, and JSONB showed me how database choices affect safety and everyday use.

I liked the course and feel that I learned a lot, even though the heavy workload at the beginning made that difficult to appreciate at the time. Looking back, I went from not knowing how databases fit together to being able to build a relational schema and understand more advanced SQL. I still have more to learn, but I feel much more confident starting a database project than I did at the beginning.
