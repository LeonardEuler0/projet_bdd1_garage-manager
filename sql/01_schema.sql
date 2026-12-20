-- =====================================================================
-- Garage mécanique : schéma de la base (MLD retenu, 15 tables)
-- Compatible MySQL 8 / MariaDB 10.4+ (XAMPP)
-- =====================================================================
SET NAMES utf8mb4;
DROP DATABASE IF EXISTS garage;
CREATE DATABASE garage CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE garage;

-- 1. CLIENT
CREATE TABLE client (
    id_client           INT AUTO_INCREMENT PRIMARY KEY,
    nom                 VARCHAR(100) NOT NULL,          -- nom ou raison sociale
    prenom              VARCHAR(100) NULL,              -- vide pour une entreprise
    telephone           VARCHAR(20)  NOT NULL,
    type_client         VARCHAR(20)  NOT NULL DEFAULT 'particulier',
    adresse             VARCHAR(200) NULL,
    date_enregistrement DATE NOT NULL DEFAULT (CURRENT_DATE),
    CONSTRAINT ck_client_type CHECK (type_client IN ('particulier','transport','entreprise'))
) ENGINE=InnoDB;

-- 2. MODELE
CREATE TABLE modele (
    id_modele  INT AUTO_INCREMENT PRIMARY KEY,
    marque     VARCHAR(50) NOT NULL,
    nom_modele VARCHAR(50) NOT NULL,
    carburant  VARCHAR(20) NOT NULL,
    CONSTRAINT uq_modele UNIQUE (marque, nom_modele, carburant),
    CONSTRAINT ck_modele_carburant CHECK (carburant IN ('essence','diesel','hybride','electrique','gaz'))
) ENGINE=InnoDB;

-- 3. VEHICULE (R1, R2)
CREATE TABLE vehicule (
    id_vehicule               INT AUTO_INCREMENT PRIMARY KEY,
    immatriculation           VARCHAR(20) NOT NULL,
    numero_chassis            VARCHAR(30) NULL,
    couleur                   VARCHAR(30) NULL,
    annee_mise_en_circulation SMALLINT NULL,
    id_modele                 INT NOT NULL,
    id_client                 INT NOT NULL,
    CONSTRAINT uq_vehicule_immat   UNIQUE (immatriculation),
    CONSTRAINT uq_vehicule_chassis UNIQUE (numero_chassis),
    CONSTRAINT ck_vehicule_annee   CHECK (annee_mise_en_circulation IS NULL OR annee_mise_en_circulation BETWEEN 1950 AND 2100),
    CONSTRAINT fk_vehicule_modele FOREIGN KEY (id_modele) REFERENCES modele(id_modele),
    CONSTRAINT fk_vehicule_client FOREIGN KEY (id_client) REFERENCES client(id_client)
) ENGINE=InnoDB;

-- 4. EMPLOYE (et comptes d'accès à l'application)
CREATE TABLE employe (
    id_employe    INT AUTO_INCREMENT PRIMARY KEY,
    nom           VARCHAR(100) NOT NULL,
    prenom        VARCHAR(100) NOT NULL,
    telephone     VARCHAR(20)  NULL,
    fonction      VARCHAR(20)  NOT NULL,
    date_embauche DATE NOT NULL,
    actif         BOOLEAN NOT NULL DEFAULT TRUE,
    login             VARCHAR(50)  NULL,    -- identifiant de connexion (vide = pas d'accès)
    mot_de_passe_hash VARCHAR(255) NULL,    -- mot de passe chiffré (bcrypt, password_hash de PHP)
    CONSTRAINT uq_employe_login UNIQUE (login),
    -- un compte a toujours un mot de passe
    CONSTRAINT ck_employe_compte CHECK (login IS NULL OR mot_de_passe_hash IS NOT NULL),
    CONSTRAINT ck_employe_fonction CHECK (fonction IN ('gerant','receptionniste','mecanicien','apprenti','magasinier'))
) ENGINE=InnoDB;

-- 5. CAT_PRESTATION
CREATE TABLE cat_prestation (
    id_cat_prestation INT AUTO_INCREMENT PRIMARY KEY,
    libelle_categorie VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- 6. PRESTATION
CREATE TABLE prestation (
    id_prestation      INT AUTO_INCREMENT PRIMARY KEY,
    libelle_prestation VARCHAR(100) NOT NULL,
    duree_standard     DECIMAL(5,2) NOT NULL,
    tarif_horaire      DECIMAL(12,2) NOT NULL,
    id_cat_prestation  INT NOT NULL,
    CONSTRAINT ck_prestation_duree  CHECK (duree_standard > 0),
    CONSTRAINT ck_prestation_tarif  CHECK (tarif_horaire > 0),
    CONSTRAINT fk_prestation_cat FOREIGN KEY (id_cat_prestation) REFERENCES cat_prestation(id_cat_prestation)
) ENGINE=InnoDB;

-- 7. PIECE (R8)
CREATE TABLE piece (
    id_piece        INT AUTO_INCREMENT PRIMARY KEY,
    reference       VARCHAR(30)  NOT NULL UNIQUE,
    designation     VARCHAR(150) NOT NULL,
    categorie_piece VARCHAR(30)  NOT NULL,
    etat            VARCHAR(10)  NOT NULL DEFAULT 'neuve',
    prix_vente      DECIMAL(12,2) NOT NULL,
    quantite_stock  INT NOT NULL DEFAULT 0,
    seuil_alerte    INT NOT NULL DEFAULT 0,
    CONSTRAINT ck_piece_categorie CHECK (categorie_piece IN ('filtration','freinage','moteur','electricite','suspension','transmission','refroidissement','consommable','carrosserie')),
    CONSTRAINT ck_piece_etat  CHECK (etat IN ('neuve','occasion')),
    CONSTRAINT ck_piece_prix  CHECK (prix_vente > 0),
    CONSTRAINT ck_piece_stock CHECK (quantite_stock >= 0),
    CONSTRAINT ck_piece_seuil CHECK (seuil_alerte >= 0)
) ENGINE=InnoDB;

-- 8. FOURNISSEUR
CREATE TABLE fournisseur (
    id_fournisseur INT AUTO_INCREMENT PRIMARY KEY,
    nom            VARCHAR(100) NOT NULL,
    telephone      VARCHAR(20)  NOT NULL,
    adresse        VARCHAR(200) NULL,
    delai_moyen    INT NULL,
    CONSTRAINT ck_fournisseur_delai CHECK (delai_moyen IS NULL OR delai_moyen >= 0)
) ENGINE=InnoDB;

-- 9. ACHAT (R10)
CREATE TABLE achat (
    id_achat       INT AUTO_INCREMENT PRIMARY KEY,
    date_commande  DATE NOT NULL,
    date_reception DATE NULL,
    statut_achat   VARCHAR(20) NOT NULL DEFAULT 'commande',
    id_fournisseur INT NOT NULL,
    CONSTRAINT ck_achat_statut CHECK (statut_achat IN ('commande','recu_partiellement','recu','annule')),
    CONSTRAINT ck_achat_dates  CHECK (date_reception IS NULL OR date_reception >= date_commande),
    CONSTRAINT fk_achat_fournisseur FOREIGN KEY (id_fournisseur) REFERENCES fournisseur(id_fournisseur)
) ENGINE=InnoDB;

-- 10. ORDRE_REPARATION (R3, R4, R5, R11)
-- Le client de l'ordre est le propriétaire du véhicule : pas de id_client ici.
CREATE TABLE ordre_reparation (
    id_ordre       INT AUTO_INCREMENT PRIMARY KEY,
    date_ouverture DATE NOT NULL,
    date_cloture   DATE NULL,
    km_entree      INT NOT NULL,
    motif          VARCHAR(255) NOT NULL,
    statut_ordre   VARCHAR(20) NOT NULL DEFAULT 'ouvert',
    id_vehicule    INT NOT NULL,
    id_employe     INT NOT NULL,
    CONSTRAINT ck_ordre_statut CHECK (statut_ordre IN ('ouvert','en_cours','termine','facture','annule')),
    CONSTRAINT ck_ordre_km     CHECK (km_entree >= 0),
    CONSTRAINT ck_ordre_dates  CHECK (date_cloture IS NULL OR date_cloture >= date_ouverture),
    CONSTRAINT fk_ordre_vehicule FOREIGN KEY (id_vehicule) REFERENCES vehicule(id_vehicule),
    CONSTRAINT fk_ordre_employe  FOREIGN KEY (id_employe)  REFERENCES employe(id_employe)
) ENGINE=InnoDB;

-- 11. FACTURE (R12) : une facture au plus par ordre
CREATE TABLE facture (
    id_facture     INT AUTO_INCREMENT PRIMARY KEY,
    numero_facture VARCHAR(20) NOT NULL,
    date_emission  DATE NOT NULL,
    montant_ht     DECIMAL(12,2) NOT NULL DEFAULT 0,
    taux_tva       DECIMAL(5,2)  NOT NULL DEFAULT 18.00,
    id_ordre       INT NOT NULL,
    CONSTRAINT uq_facture_numero UNIQUE (numero_facture),
    CONSTRAINT uq_facture_ordre  UNIQUE (id_ordre),
    CONSTRAINT ck_facture_ht  CHECK (montant_ht >= 0),
    CONSTRAINT ck_facture_tva CHECK (taux_tva >= 0 AND taux_tva <= 100),
    CONSTRAINT fk_facture_ordre FOREIGN KEY (id_ordre) REFERENCES ordre_reparation(id_ordre)
) ENGINE=InnoDB;

-- 12. PAIEMENT (R13, R14)
CREATE TABLE paiement (
    id_paiement           INT AUTO_INCREMENT PRIMARY KEY,
    date_paiement         DATE NOT NULL,
    montant               DECIMAL(12,2) NOT NULL,
    nature                VARCHAR(10) NOT NULL,
    mode_paiement         VARCHAR(20) NOT NULL,
    reference_transaction VARCHAR(50) NULL,
    id_ordre              INT NOT NULL,
    CONSTRAINT ck_paiement_montant CHECK (montant > 0),
    CONSTRAINT ck_paiement_nature  CHECK (nature IN ('acompte','partiel','solde')),
    CONSTRAINT ck_paiement_mode    CHECK (mode_paiement IN ('especes','wave','orange_money','cheque','virement')),
    CONSTRAINT fk_paiement_ordre FOREIGN KEY (id_ordre) REFERENCES ordre_reparation(id_ordre)
) ENGINE=InnoDB;

-- 13. REALISER : ordre × prestation × employé (R6)
CREATE TABLE realiser (
    id_ordre       INT NOT NULL,
    id_prestation  INT NOT NULL,
    id_employe     INT NOT NULL,
    heures_passees DECIMAL(5,2) NOT NULL,
    prix_applique  DECIMAL(12,2) NOT NULL,   -- montant de la ligne, figé à la date des travaux
    PRIMARY KEY (id_ordre, id_prestation, id_employe),
    CONSTRAINT ck_realiser_heures CHECK (heures_passees > 0),
    CONSTRAINT ck_realiser_prix   CHECK (prix_applique >= 0),
    CONSTRAINT fk_realiser_ordre      FOREIGN KEY (id_ordre)      REFERENCES ordre_reparation(id_ordre),
    CONSTRAINT fk_realiser_prestation FOREIGN KEY (id_prestation) REFERENCES prestation(id_prestation),
    CONSTRAINT fk_realiser_employe    FOREIGN KEY (id_employe)    REFERENCES employe(id_employe)
) ENGINE=InnoDB;

-- 14. UTILISER : ordre × pièce (R7)
CREATE TABLE utiliser (
    id_ordre      INT NOT NULL,
    id_piece      INT NOT NULL,
    quantite      INT NOT NULL,
    prix_unitaire DECIMAL(12,2) NOT NULL,   -- prix de vente figé
    PRIMARY KEY (id_ordre, id_piece),
    CONSTRAINT ck_utiliser_qte  CHECK (quantite > 0),
    CONSTRAINT ck_utiliser_prix CHECK (prix_unitaire >= 0),
    CONSTRAINT fk_utiliser_ordre FOREIGN KEY (id_ordre) REFERENCES ordre_reparation(id_ordre),
    CONSTRAINT fk_utiliser_piece FOREIGN KEY (id_piece) REFERENCES piece(id_piece)
) ENGINE=InnoDB;

-- 15. CONTENIR : achat × pièce
CREATE TABLE contenir (
    id_achat            INT NOT NULL,
    id_piece            INT NOT NULL,
    quantite_commandee  INT NOT NULL,
    quantite_recue      INT NOT NULL DEFAULT 0,
    prix_achat_unitaire DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (id_achat, id_piece),
    CONSTRAINT ck_contenir_cmd  CHECK (quantite_commandee > 0),
    CONSTRAINT ck_contenir_recu CHECK (quantite_recue >= 0 AND quantite_recue <= quantite_commandee),
    CONSTRAINT ck_contenir_prix CHECK (prix_achat_unitaire > 0),
    CONSTRAINT fk_contenir_achat FOREIGN KEY (id_achat) REFERENCES achat(id_achat),
    CONSTRAINT fk_contenir_piece FOREIGN KEY (id_piece) REFERENCES piece(id_piece)
) ENGINE=InnoDB;

-- Index utiles aux recherches fréquentes
CREATE INDEX idx_vehicule_client ON vehicule(id_client);
CREATE INDEX idx_ordre_vehicule  ON ordre_reparation(id_vehicule, date_ouverture);
CREATE INDEX idx_ordre_statut    ON ordre_reparation(statut_ordre);
CREATE INDEX idx_paiement_ordre  ON paiement(id_ordre);
CREATE INDEX idx_client_nom      ON client(nom);
