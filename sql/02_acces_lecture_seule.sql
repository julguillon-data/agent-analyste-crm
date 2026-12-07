-- =====================================================================
-- Projet 3 — Agent analyste CRM
-- Script 02 : utilisateur en lecture seule pour l'agent
-- AVANT DE LANCER : remplacez CHOISIR_UN_MOT_DE_PASSE (ligne 13) par un
-- mot de passe long, et notez-le dans un endroit sûr. Ne le partagez pas.
-- =====================================================================

-- 1. Création de l'utilisateur de l'agent
--    - lecture seule par défaut sur toutes ses transactions
--    - requête coupée au-delà de 15 secondes (protège contre les requêtes folles)
--    - 3 connexions simultanées au maximum
create role agent_lecture
  login
  password 'CHOISIR_MOT_DE_PASSE'
  connection limit 3;

alter role agent_lecture set default_transaction_read_only = on;
alter role agent_lecture set statement_timeout = '15s';

-- 2. Droits : voir le schéma et LIRE les 8 tables, rien d'autre
grant usage on schema public to agent_lecture;
revoke create on schema public from agent_lecture;
grant select on
  customers, sellers, product_category_name_translation, products,
  orders, order_items, order_payments, order_reviews
to agent_lecture;

-- 3. RLS est activé sur toutes les tables (script 01) : sans règle explicite,
--    l'agent verrait des tables vides. On l'autorise à lire toutes les lignes.
create policy agent_lecture_select on customers                          for select to agent_lecture using (true);
create policy agent_lecture_select on sellers                            for select to agent_lecture using (true);
create policy agent_lecture_select on product_category_name_translation  for select to agent_lecture using (true);
create policy agent_lecture_select on products                           for select to agent_lecture using (true);
create policy agent_lecture_select on orders                             for select to agent_lecture using (true);
create policy agent_lecture_select on order_items                        for select to agent_lecture using (true);
create policy agent_lecture_select on order_payments                     for select to agent_lecture using (true);
create policy agent_lecture_select on order_reviews                      for select to agent_lecture using (true);
