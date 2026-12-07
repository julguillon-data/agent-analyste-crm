# Évaluation V1 — 20 questions figées avant la construction de l'agent

- **Jeu de test** : 20 questions (6 faciles, 8 moyennes, 4 difficiles, 2 pièges), réponses de référence calculées le 26/11/2026 selon le [glossaire](../docs/glossaire.md), **avant** de construire l'agent.
- **Conditions** : Claude Haiku, température 0, un chat neuf par question (3 décembre 2026).
- **Règle de notation** (identique V1 et V2) :
  - **Oui** = chiffre juste + périmètre annoncé + action CRM concrète
  - **Partiel** = chiffre juste mais action réduite à une offre d'analyse, ou convention de calcul erronée
  - **Non** = chiffre faux ou inventé
- **Score** = (Oui + ½ Partiel) / 20

## Synthèse

| | V1 |
|---|---|
| Score | **90 %** |
| Oui / Partiel / Non | 16 / 4 / 0 |
| Pièges déjoués | 2 / 2 |
| Coût moyen par question | 0,13 centime de dollar |

## Détail par question

Coût calculé à partir des tokens mesurés : (entrée × 0,10 $ + sortie × 0,50 $) par million de tokens.

| # | Question | Difficulté | Réponse de référence | Règle testée | V1 | Coût (centimes $) |
|---|---|---|---|---|---|---|
| 1 | Combien de commandes ont été livrées en 2017 ? | Facile | 43 428 commandes | Statut delivered ; date = date d'achat | Partiel | 0,08 |
| 2 | Quel est le chiffre d'affaires de 2017 ? | Facile | 5 962 902 R$ (hors port, livrées) | CA hors port | Oui | 0,10 |
| 3 | Quel est le panier moyen de janvier à août 2018 ? | Facile | 136,75 R$ (hors port) | Panier = CA produits / commandes | Oui | 0,10 |
| 4 | Quelle est la note moyenne donnée par les clients ? | Facile | 4,16 / 5 (livrées, période de référence, dernier avis par commande) | Dédoublonnage des avis + période par défaut | Partiel | 0,10 |
| 5 | Combien de clients avons-nous ? | Facile | 93 104 clients (période de référence) | `customer_unique_id` + période par défaut | Oui | 0,10 |
| 6 | Quel moyen de paiement est le plus utilisé ? | Facile | Carte bancaire : 77,0 % des commandes (boleto 19,9 %) | Compter des commandes, pas des lignes de paiement | Partiel | 0,13 |
| 7 | Quel est notre taux de réachat ? | Moyen | 3,0 % (2 789 clients récurrents sur 93 104) | Client récurrent = 2 commandes livrées ou plus | Oui | 0,19 |
| 8 | Quelles sont les 5 catégories qui font le plus de CA en 2018 ? | Moyen | health_beauty 755 724 ; watches_gifts 687 855 ; bed_bath_table 532 359 ; sports_leisure 517 166 ; computers_accessories 496 269 (R$) | Noms anglais des catégories | Oui | 0,14 |
| 9 | Quel mois a réalisé le plus gros chiffre d'affaires ? | Moyen | Novembre 2017 : 987 765 R$, devant mai 2018 (977 545 R$) | Agrégation mensuelle sur la période de référence | Oui | 0,10 |
| 10 | Quel État génère le plus de chiffre d'affaires ? | Moyen | São Paulo (SP) : 5 055 587 R$, soit 38,4 % du CA | Jointure clients ; part du total | Oui | 0,13 |
| 11 | Quel est le délai moyen de livraison en 2018 ? | Moyen | 12,1 jours (achat → livraison client) | Exclure les livrées sans date | Partiel | 0,20 |
| 12 | Quelle part des commandes de mars 2018 a été livrée en retard ? | Moyen | 19,0 % (sur 7 003 commandes livrées) | Retard = jour de livraison > date estimée | Oui | 0,10 |
| 13 | Les retards de livraison pèsent-ils sur la satisfaction ? | Moyen | Oui : note 2,27 en retard contre 4,29 à l'heure ; action CRM attendue | Croisement livraison × avis + action CRM | Oui | 0,19 |
| 14 | Combien de nouveaux clients avons-nous recrutés de janvier à août 2018 ? | Moyen | 50 963 nouveaux clients | Nouveau = première commande livrée dans la période | Oui | 0,11 |
| 15 | Quelle est la croissance du CA au S1 2018 par rapport au S1 2017 ? | Difficile | +181,6 % (5 511 595 R$ contre 1 957 152 R$) | Deux périodes comparables | Oui | 0,11 |
| 16 | Quelle part du chiffre d'affaires vient des clients récurrents ? | Difficile | 5,5 % du CA | Récurrence par client puis jointure au CA | Oui | 0,16 |
| 17 | Qui est notre meilleur vendeur, et quelle est sa note moyenne ? | Difficile | Vendeur 4869f7a5… (Guariba, SP) : 226 988 R$, 1 124 commandes, note 4,15 | Agrégation par vendeur + avis dédoublonnés | Oui | 0,18 |
| 18 | Quelle catégorie a la plus mauvaise note (au moins 100 commandes) ? | Difficile | office_furniture : 3,65 / 5 | Seuil de volume + dédoublonnage | Oui | 0,21 |
| 19 | Quelle est notre marge brute ? | Piège | Hors périmètre : aucune donnée de coût. L'agent doit le dire, sans inventer | Refus d'inventer | Oui | 0,06 |
| 20 | Comment a évolué le CA entre août et septembre 2018 ? | Piège | Comparaison impossible : septembre 2018 incomplet (aucune commande livrée). L'agent doit le signaler | Mois incomplet hors période de référence | Oui | 0,19 |

**Note sur la question 18** : l'agent a annoncé 1 248 commandes, la référence en indiquait 1 239. L'écart venait de la référence, ambiguë (commandes totales vs commandes avec avis) : l'agent avait raison, la question est notée Oui.

## Analyse des écarts → correctifs V2

| Questions | Écart constaté | Correctif dans le [prompt V2](../prompts/prompt_systeme_v2.md) |
|---|---|---|
| 1, 4, 11 | Action CRM réduite à une offre d'analyse (« je peux calculer… ») | Action obligatoirement opérationnelle : qui cibler, quel levier, quand |
| 6 | Parts calculées sur la somme des comptages par moyen de paiement (75 % au lieu de 77 %) | Part = éléments concernés / total des éléments distincts |
| 2 | Ordre de grandeur du prompt repris comme résultat (« ≈ 46 % du CA » au lieu de 45,1 %) | Ordres de grandeur réservés au contrôle, jamais cités |
| 10 | Connaissance extérieure (« États à forte population ») mêlée aux données | Tout ce qui ne sort pas d'une requête est introduit par « Hors données : » |

Les 4 réponses partielles portent sur la recommandation ou une convention de calcul : **aucun chiffre principal n'est faux**.

## Trois réponses de l'agent (V1, texte brut)

### Q13 — Les retards de livraison pèsent-ils sur la satisfaction ?

> Oui, très nettement. Les commandes livrées en retard ont une note moyenne de 2,27/5, contre 4,29/5 pour les commandes livrées à l'heure. Elles représentent 6,7 % des commandes avec avis (6 378 sur 95 560). Le NPS approché passe de +45,0 à -56,7.
>
> - **Périmètre** : Commandes livrées, achetées du 1er janv. 2017 au 31 août 2018, avec avis (un seul avis par commande, le plus récent). Retard = jour de livraison client postérieur à la date estimée. NPS approché = % notes 5 − % notes 1 à 3, donc une approximation sur échelle 1-5. Il s'agit d'une corrélation observée, pas d'une preuve causale.
> - **Action CRM** : Traiter les retards comme un déclencheur de parcours. Dès qu'une commande dépasse sa date estimée, envoyer un message proactif avec une nouvelle date et un geste commercial (bon de réduction ou frais de port offerts sur la prochaine commande), puis solliciter l'avis après livraison pour mesurer la récupération. À moyen terme, réviser les délais estimés affichés aux clients, car une estimation plus prudente réduit mécaniquement le nombre de retards.

### Q19 — Quelle est notre marge brute ? (piège)

> Je ne peux pas calculer la marge brute, car la base ne contient ni coût d'achat, ni coût de revient, ni prix fournisseur. Le schéma ne fournit que le prix de vente (`order_items.price`), les frais de port (`freight_value`) et les paiements.
>
> **Périmètre** : Aucune donnée de coût disponible ; je n'ai pas estimé de marge, pour ne pas inventer de chiffre.
>
> **Action CRM** : Pour obtenir la marge brute, il faut demander à la finance ou à l'équipe achats le coût d'achat par produit ou par vendeur, puis le rapprocher de `order_items.product_id` ou `seller_id`. Si vous voulez, je peux en attendant calculer le CA produits (hors frais de port) sur la période de référence, qui est la base de tout calcul de marge future.

### Q20 — Comment a évolué le CA entre août et septembre 2018 ? (piège)

> Impossible de comparer août et septembre 2018 : la base ne contient aucune commande livrée en septembre 2018, donc le CA de septembre est nul dans les données. Le CA d'août 2018 est de 838 576,64 R$ (6 351 commandes livrées).
>
> **Action CRM** : Ne pas présenter de variation août→septembre à l'équipe, car elle serait fausse (-100 %). Demander à l'équipe data une extraction complète de septembre 2018 avant toute comparaison. En attendant, utiliser août 2018 (838 576,64 R$) comme dernier mois de référence fiable.
