-- =====================================================================
-- Projet 3 — Agent analyste CRM
-- Script 01 : création des 8 tables Olist dans Supabase
-- À coller dans Supabase > SQL Editor > New query, puis "Run".
-- Les noms de colonnes reprennent exactement ceux des CSV
-- (y compris les fautes d'origine : "lenght").
-- =====================================================================

-- 1. Clients (un customer_id par commande ; le vrai client = customer_unique_id)
create table customers (
  customer_id               text primary key,
  customer_unique_id        text not null,
  customer_zip_code_prefix  text,          -- texte : garde les zéros en tête
  customer_city             text,
  customer_state            text
);

-- 2. Vendeurs
create table sellers (
  seller_id               text primary key,
  seller_zip_code_prefix  text,
  seller_city             text,
  seller_state            text
);

-- 3. Traduction des catégories (portugais -> anglais)
create table product_category_name_translation (
  product_category_name          text primary key,
  product_category_name_english  text
);

-- 4. Produits (610 produits sans catégorie, 2 catégories sans traduction)
create table products (
  product_id                  text primary key,
  product_category_name       text,
  product_name_lenght         integer,
  product_description_lenght  integer,
  product_photos_qty          integer,
  product_weight_g            integer,
  product_length_cm           integer,
  product_height_cm           integer,
  product_width_cm            integer
);

-- 5. Commandes (dates vides pour les commandes non livrées)
create table orders (
  order_id                       text primary key,
  customer_id                    text not null references customers(customer_id),
  order_status                   text not null,
  order_purchase_timestamp       timestamp not null,
  order_approved_at              timestamp,
  order_delivered_carrier_date   timestamp,
  order_delivered_customer_date  timestamp,
  order_estimated_delivery_date  timestamp
);

-- 6. Lignes de commande (un article = une ligne)
create table order_items (
  order_id             text not null references orders(order_id),
  order_item_id        integer not null,
  product_id           text not null references products(product_id),
  seller_id            text not null references sellers(seller_id),
  shipping_limit_date  timestamp,
  price                numeric(10,2),
  freight_value        numeric(10,2),
  primary key (order_id, order_item_id)
);

-- 7. Paiements (une commande peut avoir plusieurs paiements)
create table order_payments (
  order_id              text not null references orders(order_id),
  payment_sequential    integer not null,
  payment_type          text,
  payment_installments  integer,
  payment_value         numeric(10,2),
  primary key (order_id, payment_sequential)
);

-- 8. Avis clients (review_id non unique seul : clé = review_id + order_id)
create table order_reviews (
  review_id                text not null,
  order_id                 text not null references orders(order_id),
  review_score             smallint check (review_score between 1 and 5),
  review_comment_title     text,
  review_comment_message   text,
  review_creation_date     timestamp,
  review_answer_timestamp  timestamp,
  primary key (review_id, order_id)
);

-- Sécurité : on ferme l'accès public par l'API Supabase.
-- L'agent passera plus tard par un utilisateur en lecture seule (script 02).
alter table customers                          enable row level security;
alter table sellers                            enable row level security;
alter table product_category_name_translation  enable row level security;
alter table products                           enable row level security;
alter table orders                             enable row level security;
alter table order_items                        enable row level security;
alter table order_payments                     enable row level security;
alter table order_reviews                      enable row level security;
