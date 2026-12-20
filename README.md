# Garage · application de gestion (version locale)

Application PHP de gestion d'un garage de mécanique, construite sur le modèle
retenu dans le rapport (MLD à 15 tables, client de l'ordre retrouvé par le véhicule).

## Lancer en local avec XAMPP

1. Copier le dossier `garage` dans `C:\xampp\htdocs\` (ou `/Applications/XAMPP/htdocs/`).
2. Démarrer **Apache** et **MySQL** dans le panneau XAMPP.
3. Ouvrir http://localhost/phpmyadmin, onglet **Importer**, et charger
   `sql/garage_complet.sql` (crée la base `garage`, les déclencheurs, les vues et les données fictives).
4. Ouvrir http://localhost/garage/ et se connecter avec un compte de démonstration :
   `mdiop` (gérant), `afall` (réception), `bndoye` ou `psy` ou `lmane` (mécaniciens),
   `iseck` (magasinier). Mot de passe : `garage2026`.

La connexion à MySQL (`connexion.php`) utilise par défaut `root` sans mot de passe,
comme XAMPP. En ligne, les paramètres viennent des variables d'environnement
`DB_HOST`, `DB_USER`, `DB_PASSWORD`, `DB_NAME` et `DB_PORT`.

## Organisation

| Fichier | Rôle |
|---|---|
| `connexion.php` | connexion mysqli (variables d'environnement ou valeurs XAMPP) |
| `fonctions.php` | fonctions communes, libellés, droits par fonction |
| `entete.php`, `pied.php` | gabarit commun (menu latéral) |
| `index.php` | tableau de bord |
| `recherche.php` | recherche globale (plaque, client, n° d'ordre ou de facture, pièce) ; touche « / » pour y accéder |
| `clients.php`, `client.php` | clients et leurs véhicules (UC-01) |
| `vehicules.php`, `vehicule.php` | véhicules et historique (UC-09) |
| `ordres.php`, `ordre_ajouter.php`, `ordre.php` | ordres, prestations, pièces, facture, paiements (UC-02 à UC-04, UC-07, UC-08) |
| `factures.php`, `facture.php`, `paiements.php` | caisse |
| `stock.php`, `achats.php`, `achat.php`, `fournisseurs.php` | magasin (UC-05, UC-06) |
| `catalogue.php`, `employes.php`, `statistiques.php` | gestion (UC-10) |
| `sql/` | scripts SQL (01 schéma, 02 déclencheurs, 03 vues, 04 données, 05 tests des règles) |

## Règles de gestion

Les règles R4 à R14 sont appliquées **dans la base** par des déclencheurs
(`sql/02_triggers.sql`) ; l'application affiche simplement le message renvoyé.
`sql/05_tests_regles.sql` contient une instruction qui doit échouer pour chaque règle.

- Le stock baisse automatiquement quand une pièce est utilisée sur un ordre, et
  remonte à chaque réception d'achat ou si l'ordre est annulé (R8).
- Le montant HT de la facture est calculé et figé par la base à l'émission (R12).
- Avant la facture, seul un acompte est accepté ; ensuite, la somme des
  paiements ne peut pas dépasser le TTC (R13, R14).

## Connexion et droits

Chaque employé qui utilise l'application a un compte dans la table EMPLOYE :
`login` (identifiant unique) et `mot_de_passe_hash` (mot de passe chiffré avec
`password_hash` de PHP, jamais stocké en clair). Un employé sans identifiant n'a
pas accès à l'application, et un employé désactivé ne peut plus se connecter.
Le gérant crée les comptes et change les mots de passe depuis la page Employés.
Les pages visibles dépendent de la fonction de l'employé (voir `DROITS` dans `fonctions.php`).

## Style

Menu graphite, fond clair, une seule couleur d'accent (orange) pour les actions
et les alertes, police Inter et police à chasse fixe pour les plaques, références
et montants. Pas d'animation. Tout est dans `css/style.css`.
