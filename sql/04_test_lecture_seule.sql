-- =====================================================================
-- Projet 3 — Script 04 : prouver que l'agent ne peut que lire
-- Lancez chaque test SÉPARÉMENT (sélectionnez-le à la souris, puis Run).
-- =====================================================================

-- PRÉALABLE (une seule fois) — sur Supabase, l'administrateur doit être
-- autorisé à emprunter l'identité de l'agent, sinon erreur 42501
-- "permission denied to set role". Ne donne aucun droit à l'agent.
grant agent_lecture to postgres with set true;

-- TEST 1 — la lecture fonctionne.  Attendu : 99441
set role agent_lecture;
select count(*) as commandes_vues_par_agent from orders;
reset role;

-- TEST 2 — l'écriture est refusée.
-- Attendu : ERREUR "cannot execute DELETE in a read-only transaction"
-- ou "permission denied for table orders". Aucune ligne supprimée.
set role agent_lecture;
delete from orders where order_id = 'test';
reset role;

-- TEST 3 — la création de table est refusée.
-- Attendu : ERREUR (read-only ou permission denied).
set role agent_lecture;
create table piratage (x int);
reset role;
