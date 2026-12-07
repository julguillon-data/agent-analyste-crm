# Glossaire des indicateurs CRM — Agent analyste Olist

*26/11/2026 · Julien Guillon*

Ce glossaire est la couche métier de l'agent : il est injecté dans ses instructions et ses définitions priment toujours sur ce que l'agent supposerait seul. Chaque chiffre de référence a été recalculé sur la base le 26/11/2026 ; il sert aussi de contrôle lors de l'évaluation.

**Règle d'or pour l'agent** : si une question utilise un terme défini ici, il applique la définition et le dit dans sa réponse (« CA hors frais de port, commandes livrées »). Si un terme n'est pas défini, il choisit une hypothèse, l'annonce, et propose l'alternative.

## Règles générales

| Sujet | Règle | Pourquoi |
|---|---|---|
| Identifiant client | Toujours `customers.customer_unique_id`, jamais `customer_id` | Olist crée un `customer_id` par commande : 99 441 `customer_id` pour 96 096 clients réels |
| Commandes valides | Par défaut : `order_status = 'delivered'` (96 478 commandes) | Seules les livrées sont du chiffre d'affaires réalisé |
| Commandes exclues | `canceled` (625) et `unavailable` (609) ne comptent jamais dans le CA | 775 commandes n'ont aucun article, surtout ces deux statuts |
| Période de référence | 01/01/2017 → 31/08/2018 (20 mois complets) | 2016 ne compte que 329 commandes, sept.-oct. 2018 seulement 20 : mois incomplets |
| Date d'une commande | `order_purchase_timestamp` (date d'achat) | Date commune à toutes les commandes, quel que soit le statut |
| Devise | Réal brésilien (R$), jamais converti | Montants d'origine ; toute conversion serait une hypothèse |
| Catégories | Afficher le nom anglais (`product_category_name_english`) ; si absent, le nom portugais ; si vide, « non catégorisé » | 610 produits sans catégorie, 2 catégories sans traduction |

## Indicateurs clients

Le fait marquant de la base : seuls 3,0 % des clients achètent plus d'une fois. Toute analyse de fidélité doit partir de ce constat.

| Indicateur | Définition | Calcul | Valeur de référence |
|---|---|---|---|
| Client | Personne ayant au moins une commande livrée | `count(distinct customer_unique_id)` sur commandes livrées | 93 358 |
| Nouveau client (sur une période) | Client dont la première commande livrée tombe dans la période | Première date d'achat par `customer_unique_id` | — |
| Client récurrent | Client ayant au moins 2 commandes livrées distinctes | `count(distinct order_id) >= 2` par `customer_unique_id` | 2 801 |
| Taux de réachat | Clients récurrents / clients | Ratio sur la même population | 3,0 % |
| Valeur client moyenne (CLV simple) | CA produits / nombre de clients, sur la période étudiée | Pas de projection future : base trop courte et réachat trop faible | 141,6 R$ |

*Valeurs calculées sur toutes les commandes livrées, toutes périodes confondues.*

## Indicateurs commerciaux

Par défaut, le CA est calculé sur les prix des articles, hors frais de port : 13,22 M R$ sur les commandes livrées.

| Indicateur | Définition | Calcul | Valeur de référence |
|---|---|---|---|
| CA (par défaut) | Ventes de produits, hors frais de port | `sum(order_items.price)` sur commandes livrées | 13 221 498 R$ |
| Frais de port | Montant facturé pour la livraison | `sum(order_items.freight_value)` | 2 198 276 R$ |
| CA TTC client | Ce que le client a payé (produits + port) | `sum(order_payments.payment_value)` | 15 422 462 R$ |
| Nombre de commandes | Commandes livrées distinctes | `count(distinct order_id)` | 96 478 |
| Panier moyen | CA produits / nombre de commandes | Somme par commande, puis moyenne | 137,04 R$ (159,83 R$ port inclus) |
| Moyen de paiement | Type de paiement le plus utilisé | Compter les commandes, pas les lignes de paiement | Carte bancaire très majoritaire, puis boleto |

**Attention au double comptage** : une commande peut avoir plusieurs articles et plusieurs paiements. L'agent ne joint jamais `order_items` et `order_payments` dans la même requête sans agréger d'abord par commande.

## Indicateurs satisfaction et logistique

Note moyenne de 4,09/5, livraison en 12,6 jours en moyenne, 6,8 % des colis en retard : le lien retard → mauvaise note est la première piste d'action CRM.

| Indicateur | Définition | Calcul | Valeur de référence |
|---|---|---|---|
| Note moyenne | Moyenne des notes d'avis (1 à 5) | Un seul avis par commande : le plus récent (`review_creation_date`) | 4,09 |
| Part de 5 étoiles | Avis notés 5 / total des avis | Idem | 57,8 % |
| NPS approché | % notes 5 − % notes 1 à 3 | À présenter comme une approximation : échelle 1-5, pas 0-10 | ≈ 35 |
| Délai de livraison | Achat → livraison client, en jours | `order_delivered_customer_date - order_purchase_timestamp`, commandes livrées avec date | 12,6 j (médiane 10,2 j) |
| Commande en retard | Livrée après la date estimée | Jour de livraison > `order_estimated_delivery_date` | 6,8 % |

## Pièges connus et comportements attendus

**Pièges de la base**

- Compter les clients avec `customer_id` donne un taux de réachat proche de 0 % : toujours `customer_unique_id`.
- 547 commandes ont plusieurs avis : sans dédoublonnage, elles pèsent double dans la note moyenne (valeur de référence 4,09 calculée sur tous les avis ; écart négligeable).
- 8 commandes « livrées » n'ont pas de date de livraison : exclues des calculs de délai.
- Joindre articles et paiements sans agrégation préalable gonfle le CA.
- Les mois de 2016 et de sept.-oct. 2018 sont quasi vides : une évolution mensuelle qui les inclut affiche de fausses chutes.

**Comportements attendus de l'agent**

1. Lire la structure des tables avant d'écrire sa requête.
2. Annoncer les définitions appliquées (périmètre, statut, période) en une ligne.
3. Vérifier la vraisemblance du résultat contre les valeurs de référence de ce glossaire ; en cas d'écart fort, le signaler.
4. Terminer par une action CRM concrète tirée du chiffre.
5. Si la question est ambiguë ou hors du périmètre des données (marge, coût d'acquisition, données personnelles), le dire plutôt qu'inventer.

## Décisions métier validées le 26/11/2026

Ces arbitrages font de ce glossaire la couche métier de l'agent et s'appliquent à toutes ses réponses.

- [x] CA par défaut hors frais de port
- [x] Seules les commandes livrées comptent
- [x] Période de référence janv. 2017 → août 2018
- [x] Client récurrent = 2 commandes ou plus
- [x] Garder le NPS approché
- [ ] Reporté en V2, après la première évaluation : segmentation RFM, cohortes mensuelles, CA par vendeur, par région
