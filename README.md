# Agent analyste CRM — questions métier en langage naturel sur 100 000 commandes e-commerce

Un agent IA qui répond en français à des questions CRM (« Quelle part du CA vient des clients récurrents ? », « Les retards de livraison dégradent-ils la satisfaction ? ») : il lit la structure de la base, écrit et exécute le SQL, vérifie la vraisemblance du résultat, puis répond **avec une action CRM**.

> **Mon apport principal : la couche métier.** Un glossaire d'indicateurs arbitré, des garde-fous de sécurité testés, et une évaluation sur 20 questions figées *avant* de construire l'agent.

<!-- Démo : déposer un GIF de 1-2 min dans docs/demo.gif puis retirer les balises de commentaire de la ligne suivante -->
<!-- ![Démo](docs/demo.gif) -->

---

## Résultats (V1, décembre 2026)

| Indicateur | Résultat |
|---|---|
| Score sur 20 questions figées à l'avance | **90 %** (16 justes, 4 partielles) |
| Chiffres principaux faux | **0** |
| Questions pièges déjouées | **2 / 2** (marge brute inexistante dans la base, mois sans données) |
| Coût moyen par question | **≈ 0,13 centime de dollar** (Claude Haiku) |

Les 4 réponses partielles portent toutes sur la qualité de la **recommandation** ou d'une définition, pas sur les données. Tous les chiffres secondaires ont été recontrôlés en Python.

Détail question par question, analyse des écarts et exemples de réponses : [`evaluation/resultats_v1.md`](evaluation/resultats_v1.md)

---

## Architecture

```mermaid
flowchart LR
    U[Utilisateur<br/>question en français] --> C[n8n<br/>Chat Trigger]
    C --> A[AI Agent<br/>prompt système + glossaire]
    A <--> M[Claude Haiku<br/>température 0]
    A <--> S[(Mémoire<br/>de conversation)]
    A -->|SQL généré| T[Outil executer_sql]
    T -->|compte lecture seule<br/>SSL vérifié| DB[(Supabase PostgreSQL<br/>8 tables Olist)]
    DB --> T --> A
    A --> R[Réponse chiffrée<br/>+ définition utilisée<br/>+ action CRM]
```

**Stack** : jeu de données Olist (Kaggle) · Supabase PostgreSQL · n8n · API Claude (Anthropic)

---

## La couche métier : le glossaire

L'agent annonce les définitions qu'il applique. Décisions arbitrées avant la construction :

- **Chiffre d'affaires** : hors frais de port
- **Périmètre** : commandes livrées uniquement
- **Période de référence** : janvier 2017 → août 2018 (mois complets)
- **Client récurrent** : 2 commandes ou plus (identifiant client unique, pas l'identifiant de commande)
- **NPS approché** : calculé à partir des notes d'avis (1-5), signalé comme approximation
- Hors périmètre, l'agent **refuse d'inventer** (ex. : la marge brute n'existe pas dans la base)

Glossaire complet : [`docs/glossaire.md`](docs/glossaire.md)

---

## Garde-fous

| Risque | Mesure en place | Testé |
|---|---|---|
| L'agent modifie ou supprime des données | Utilisateur PostgreSQL dédié en **lecture seule** (SELECT uniquement, transactions read-only) | ✅ DELETE et CREATE TABLE refusés |
| Requête trop lourde | Délai max de 15 s par requête, 3 connexions max | ✅ |
| Exposition des données via l'API publique | RLS activé sur toutes les tables | ✅ |
| Interception de la connexion | Connexion n8n → Supabase chiffrée, certificat CA vérifié (pas de « ignore SSL ») | ✅ |
| Dérive des coûts | Crédit API plafonné, sans rechargement automatique | ✅ |
| Fuite de secrets | Clés et mots de passe stockés uniquement dans n8n, jamais dans le dépôt | ✅ |
| Évaluation biaisée | Jeu de 20 questions et réponses calculées **avant** de construire l'agent ; le prompt ne contient aucune réponse | ✅ |

---

## Méthode d'évaluation

- **20 questions** : 6 faciles, 8 moyennes, 4 difficiles, 2 pièges
- Réponses de référence calculées en SQL selon le glossaire, avant la construction de l'agent
- Un chat neuf par question, température 0
- Grille de notation fixée avant de noter, identique entre V1 et V2 : *Oui* / *Partiel* / *Non*

### Ce que la V1 a appris → correctifs V2

1. **Action CRM parfois réduite à une offre d'analyse** (« je peux calculer… ») → exiger une action opérationnelle : cible, levier, moment
2. **Dénominateur des parts mal défini** (75 % au lieu de 77 %) → part = commandes concernées / total des commandes distinctes
3. **Ordre de grandeur du prompt repris comme résultat** → ordres de grandeur réservés au contrôle de vraisemblance
4. **Connaissance extérieure mêlée aux données** → séparer explicitement données et contexte externe (« Hors données : »)

Une erreur de référence a aussi été trouvée **dans mon propre jeu d'évaluation** (commandes totales vs commandes avec avis) : l'agent avait raison.

---

## Quelques chiffres de la base

- 99 441 commandes (sept. 2016 → oct. 2018), dont 97 % livrées
- 96 096 clients uniques ; **taux de réachat de 3 %** seulement
- Commandes livrées en retard : note moyenne **2,27** contre **4,29** à l'heure
- Intégrité référentielle vérifiée : aucune clé orpheline entre les 8 tables

---

## Contenu du dépôt

```
├── sql/
│   ├── 01_creation_tables.sql        # tables typées, clés primaires et étrangères, RLS
│   ├── 02_acces_lecture_seule.sql    # utilisateur agent_lecture
│   ├── 03_verification.sql           # comptages et intégrité
│   └── 04_test_lecture_seule.sql     # preuves que l'écriture est refusée
├── n8n/
│   └── agent_analyste_crm_v1.json    # export du workflow (sans identifiants)
├── prompts/
│   ├── prompt_systeme_v1.md
│   └── prompt_systeme_v2.md          # intègre les 4 correctifs issus de l'évaluation
├── docs/
│   ├── glossaire.md
│   └── journal_de_bord.md            # difficultés rencontrées et solutions
└── evaluation/
    └── resultats_v1.md               # 20 questions, réponses de référence, notes, analyse
```

---

## Reproduire le projet

1. Télécharger le [jeu de données Olist sur Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (non inclus ici : licence CC BY-NC-SA 4.0)
2. Créer un projet Supabase, exécuter `sql/01`, importer les CSV, puis exécuter `sql/02` à `sql/04` (remplacer d'abord le mot de passe provisoire dans `sql/02`)
3. Importer `n8n/agent_analyste_crm_v1.json` dans n8n
4. Créer dans n8n les identifiants : clé API Anthropic et connexion PostgreSQL avec l'utilisateur `agent_lecture` (certificat CA Supabase)
5. Ouvrir le chat du workflow et poser une question

---

## Feuille de route

- [x] V1 : agent fonctionnel, évalué à 90 %
- [x] V2 : prompt corrigé ([`prompt_systeme_v2.md`](prompts/prompt_systeme_v2.md))
- [ ] V2 : réévaluation sur les mêmes 20 questions, même grille de notation
- [ ] Indicateurs avancés : segmentation RFM, cohortes, CA par vendeur et par région

---

## Auteur

**Julien** — 25 ans en stratégie data et digitale (CDP, analytics, IA), ex-CDO par intérim chez TF1.
<!-- Ajouter le lien LinkedIn -->
