# Rapport — Semaine 3 : Analyse semantique

| Champ | Valeur |
|---|---|
| Module | Langages formels et compilation |
| Projet | Projet 4 — Fonctions et procedures |
| Groupe | Groupe 4 |
| Livrable | S3 — Analyse semantique |
| Version | `v1.0-final` |

## 1. Objectif

Cette derniere etape complete le mini-compilateur avec une table des symboles, la gestion des portees et les controles semantiques.

## 2. Table des symboles

La table est implantee dans `src/parser.y` sous forme de piles de portees. Chaque symbole contient :

- son nom ;
- sa categorie : variable, parametre, fonction ou procedure ;
- son type, pour les variables et les fonctions ;
- la liste et les types des parametres des sous-programmes.

Une nouvelle portee est creee pour chaque fonction ou procedure. Elle est supprimee a la fin du sous-programme.

## 3. Controles implementes

- declaration obligatoire des variables et parametres ;
- interdiction des declarations multiples dans la meme portee ;
- compatibilite des affectations ;
- compatibilite des expressions arithmetiques ;
- verification du nombre et du type des arguments ;
- verification qu'un appel cible bien une fonction ou une procedure ;
- interdiction de `Retourner` dans une procedure ;
- verification du type retourne pour une fonction ;
- verification de `Lire` sur une variable ou un parametre.

## 4. Types

Le compilateur distingue les types `Entier`, `Reel` et inconnu. Une expression contenant au moins un reel produit un type reel. Affecter un reel a une variable entiere est refuse.

## 5. Tests

Les tests valides couvrent les structures minimales, les fonctions, les expressions avec priorites et les appels. Les tests invalides couvrent notamment :

- identifiant non declare ;
- declaration dupliquee ;
- affectation Reel vers Entier ;
- arite incorrecte ;
- `Retourner` dans une procedure.

Exemple de test complet :

```bash
make test
./compilateur tests/valides/projet4.algo
./compilateur tests/invalides/sem_identifiant_non_declare.algo
```
