-- =====================================================================
-- Projet 3 — Script 03 : vérification après import
-- Résultats attendus indiqués à droite.
-- =====================================================================
select 'customers' as table_name, count(*) as lignes from customers               -- 99 441
union all select 'sellers', count(*) from sellers                                 -- 3 095
union all select 'product_category_name_translation', count(*)
          from product_category_name_translation                                  -- 71
union all select 'products', count(*) from products                               -- 32 951
union all select 'orders', count(*) from orders                                   -- 99 441
union all select 'order_items', count(*) from order_items                         -- 112 650
union all select 'order_payments', count(*) from order_payments                   -- 103 886
union all select 'order_reviews', count(*) from order_reviews;                    -- 99 224

-- Contrôle métier : clients uniques                                              -- 96 096
select count(distinct customer_unique_id) as clients_uniques from customers;
