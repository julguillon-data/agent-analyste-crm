# Journal de bord

Les difficultés rencontrées et comment elles ont été résolues.

## Import des données (25/11/2026)

- **Typage** : tables créées en SQL avant l'import (clés primaires, clés étrangères, dates, montants), plutôt que de laisser Supabase tout typer en texte.
- **`order_reviews`** : 3 852 commentaires sur plusieurs lignes → retours à la ligne remplacés par des espaces dans une copie nettoyée. `review_id` n'est pas unique → clé primaire composée (`review_id`, `order_id`).
- **`product_category_name_translation`** : caractère BOM en tête de fichier retiré ; 2 catégories sans traduction, 610 produits sans catégorie.
- **`orders`** : dates de livraison vides pour les commandes non livrées → colonnes nullables.
- **Codes postaux** stockés en texte pour garder les zéros en tête.
- **Fichiers sources jamais modifiés** : les versions nettoyées sont créées à côté.
- Le SQL Editor de Supabase n'affiche que le résultat de la dernière requête d'un script → exécution par sélection.
- 8 comptages vérifiés, égaux aux attendus ; aucune clé orpheline entre les tables.

## Compte de l'agent en lecture seule (26/11/2026)

- Erreur `42501 permission denied to set role` au moment du test : sur Supabase, `postgres` n'est pas super-utilisateur. Corrigé par `grant agent_lecture to postgres with set true`, qui ne donne aucun droit à l'agent.
- Alertes Supabase « destructive operation » sur les tests : normales, les tests visent justement à prouver le refus.

## Glossaire et évaluation (26/11/2026)

- Glossaire rédigé puis arbitré. Choix de reporter RFM et cohortes en V2, pour avoir un récit d'itération chiffré V1 → V2.
- Jeu de 20 questions figé, réponses calculées **avant** de construire l'agent.

## Construction dans n8n (02/12/2026)

- Connexion n8n → Supabase refusée (« SSL certificate is not trusted ») → résolu en fournissant le certificat CA de Supabase à n8n, plutôt qu'en désactivant la vérification.
- Option « laisser le modèle définir ce paramètre » absente → remplacée par l'expression `$fromAI('sql_query', …)` dans l'outil Postgres.

## Évaluation V1 (03/12/2026)

- Coût par question trop faible pour être lisible dans la console Anthropic → tokens d'entrée et de sortie relevés pour chaque question, coût calculé par formule.
- Q11 : erreur SQL intermédiaire (guillemet mal fermé), corrigée seule par l'agent. Hypothèse d'un bug n8n sur les signes < > testée en 30 secondes et écartée.
- Q18 : écart 1 248 vs 1 239 → c'est la réponse de référence qui était ambiguë (commandes totales vs commandes avec avis), pas l'agent.
