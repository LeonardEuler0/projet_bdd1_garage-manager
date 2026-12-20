-- Script complet : schéma + déclencheurs + vues + données (généré à partir des fichiers 01 à 04)

-- ===== 01_schema.sql =====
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

-- ===== 02_triggers.sql =====
-- =====================================================================
-- Déclencheurs : règles de gestion R4 à R14
-- Les erreurs sont levées avec SIGNAL SQLSTATE '45000' ; l'application
-- affiche le message tel quel.
-- =====================================================================
SET NAMES utf8mb4;
USE garage;
DELIMITER $$

-- ---------------------------------------------------------------------
-- ORDRE_REPARATION
-- ---------------------------------------------------------------------
-- R4 : le kilométrage ne peut pas baisser par rapport aux ordres précédents du véhicule
CREATE TRIGGER trg_ordre_bi BEFORE INSERT ON ordre_reparation
FOR EACH ROW
BEGIN
    DECLARE km_max INT;
    SELECT MAX(km_entree) INTO km_max FROM ordre_reparation
     WHERE id_vehicule = NEW.id_vehicule AND statut_ordre <> 'annule';
    IF km_max IS NOT NULL AND NEW.km_entree < km_max THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R4 : le kilométrage est inférieur à celui d''un ordre précédent de ce véhicule.';
    END IF;
    IF NEW.statut_ordre NOT IN ('ouvert','en_cours') THEN
        SET NEW.statut_ordre = 'ouvert';
    END IF;
END$$

CREATE TRIGGER trg_ordre_bu BEFORE UPDATE ON ordre_reparation
FOR EACH ROW
BEGIN
    -- R5 : un ordre facturé ne peut plus être modifié ni annulé
    IF OLD.statut_ordre = 'facture' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R5 : cet ordre est facturé, il ne peut plus être modifié.';
    END IF;
    IF OLD.statut_ordre = 'annule' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R5 : cet ordre est annulé, il ne peut plus être modifié.';
    END IF;
    -- Le passage à « facturé » se fait uniquement par l'émission de la facture
    IF NEW.statut_ordre = 'facture' AND NOT EXISTS (SELECT 1 FROM facture WHERE id_ordre = NEW.id_ordre) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R12 : un ordre passe à « facturé » uniquement en émettant sa facture.';
    END IF;
    -- R11 : terminé seulement avec au moins une prestation
    IF NEW.statut_ordre = 'termine' AND OLD.statut_ordre <> 'termine' THEN
        IF NOT EXISTS (SELECT 1 FROM realiser WHERE id_ordre = NEW.id_ordre) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R11 : un ordre ne peut être terminé que s''il comporte au moins une prestation.';
        END IF;
        IF NEW.date_cloture IS NULL THEN
            SET NEW.date_cloture = CURRENT_DATE;
        END IF;
    END IF;
    -- Annulation : impossible si des paiements ont déjà été reçus
    IF NEW.statut_ordre = 'annule' AND OLD.statut_ordre <> 'annule'
       AND EXISTS (SELECT 1 FROM paiement WHERE id_ordre = NEW.id_ordre) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Annulation impossible : des paiements ont déjà été enregistrés sur cet ordre.';
    END IF;
END$$

-- Annulation : les pièces sorties reviennent en stock
CREATE TRIGGER trg_ordre_au AFTER UPDATE ON ordre_reparation
FOR EACH ROW
BEGIN
    IF NEW.statut_ordre = 'annule' AND OLD.statut_ordre <> 'annule' THEN
        UPDATE piece p JOIN utiliser u ON u.id_piece = p.id_piece
           SET p.quantite_stock = p.quantite_stock + u.quantite
         WHERE u.id_ordre = NEW.id_ordre;
    END IF;
END$$

-- ---------------------------------------------------------------------
-- REALISER (R5, R6)
-- ---------------------------------------------------------------------
CREATE TRIGGER trg_realiser_bi BEFORE INSERT ON realiser
FOR EACH ROW
BEGIN
    DECLARE v_statut VARCHAR(20);
    DECLARE v_fonction VARCHAR(20);
    DECLARE v_actif BOOLEAN;
    DECLARE v_tarif DECIMAL(12,2);
    SELECT statut_ordre INTO v_statut FROM ordre_reparation WHERE id_ordre = NEW.id_ordre;
    IF v_statut NOT IN ('ouvert','en_cours') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R5 : on ne peut plus ajouter de prestation à cet ordre (terminé, facturé ou annulé).';
    END IF;
    SELECT fonction, actif INTO v_fonction, v_actif FROM employe WHERE id_employe = NEW.id_employe;
    IF v_fonction NOT IN ('mecanicien','apprenti') OR NOT v_actif THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R6 : une prestation est réalisée par un mécanicien ou un apprenti en poste.';
    END IF;
    -- Prix par défaut : heures passées × tarif horaire de la prestation
    IF NEW.prix_applique IS NULL OR NEW.prix_applique = 0 THEN
        SELECT tarif_horaire INTO v_tarif FROM prestation WHERE id_prestation = NEW.id_prestation;
        SET NEW.prix_applique = ROUND(NEW.heures_passees * v_tarif, 0);
    END IF;
END$$

CREATE TRIGGER trg_realiser_ai AFTER INSERT ON realiser
FOR EACH ROW
BEGIN
    -- Le premier travail déclaré fait passer l'ordre « en cours »
    UPDATE ordre_reparation SET statut_ordre = 'en_cours'
     WHERE id_ordre = NEW.id_ordre AND statut_ordre = 'ouvert';
END$$

CREATE TRIGGER trg_realiser_bu BEFORE UPDATE ON realiser
FOR EACH ROW
BEGIN
    IF (SELECT statut_ordre FROM ordre_reparation WHERE id_ordre = OLD.id_ordre) NOT IN ('ouvert','en_cours') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R5 : les prestations de cet ordre ne sont plus modifiables.';
    END IF;
END$$

CREATE TRIGGER trg_realiser_bd BEFORE DELETE ON realiser
FOR EACH ROW
BEGIN
    IF (SELECT statut_ordre FROM ordre_reparation WHERE id_ordre = OLD.id_ordre) NOT IN ('ouvert','en_cours') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R5 : les prestations de cet ordre ne sont plus modifiables.';
    END IF;
END$$

-- ---------------------------------------------------------------------
-- UTILISER (R7, R8) : sortie de stock automatique
-- ---------------------------------------------------------------------
CREATE TRIGGER trg_utiliser_bi BEFORE INSERT ON utiliser
FOR EACH ROW
BEGIN
    DECLARE v_stock INT;
    DECLARE v_prix DECIMAL(12,2);
    IF (SELECT statut_ordre FROM ordre_reparation WHERE id_ordre = NEW.id_ordre) NOT IN ('ouvert','en_cours') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R5 : on ne peut plus ajouter de pièce à cet ordre (terminé, facturé ou annulé).';
    END IF;
    SELECT quantite_stock, prix_vente INTO v_stock, v_prix FROM piece WHERE id_piece = NEW.id_piece FOR UPDATE;
    IF NEW.quantite > v_stock THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R8 : stock insuffisant pour cette pièce.';
    END IF;
    -- R7 : le prix de vente du jour est figé sur la ligne
    IF NEW.prix_unitaire IS NULL OR NEW.prix_unitaire = 0 THEN
        SET NEW.prix_unitaire = v_prix;
    END IF;
END$$

CREATE TRIGGER trg_utiliser_ai AFTER INSERT ON utiliser
FOR EACH ROW
BEGIN
    UPDATE piece SET quantite_stock = quantite_stock - NEW.quantite WHERE id_piece = NEW.id_piece;
END$$

CREATE TRIGGER trg_utiliser_bu BEFORE UPDATE ON utiliser
FOR EACH ROW
BEGIN
    IF (SELECT statut_ordre FROM ordre_reparation WHERE id_ordre = OLD.id_ordre) NOT IN ('ouvert','en_cours') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R5 : les pièces de cet ordre ne sont plus modifiables.';
    END IF;
    IF NEW.id_piece <> OLD.id_piece THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pour changer de pièce, supprimez la ligne puis ajoutez-en une nouvelle.';
    END IF;
    IF NEW.quantite - OLD.quantite > (SELECT quantite_stock FROM piece WHERE id_piece = NEW.id_piece) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R8 : stock insuffisant pour cette pièce.';
    END IF;
END$$

CREATE TRIGGER trg_utiliser_au AFTER UPDATE ON utiliser
FOR EACH ROW
BEGIN
    UPDATE piece SET quantite_stock = quantite_stock - (NEW.quantite - OLD.quantite) WHERE id_piece = NEW.id_piece;
END$$

CREATE TRIGGER trg_utiliser_bd BEFORE DELETE ON utiliser
FOR EACH ROW
BEGIN
    IF (SELECT statut_ordre FROM ordre_reparation WHERE id_ordre = OLD.id_ordre) NOT IN ('ouvert','en_cours') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R5 : les pièces de cet ordre ne sont plus modifiables.';
    END IF;
END$$

CREATE TRIGGER trg_utiliser_ad AFTER DELETE ON utiliser
FOR EACH ROW
BEGIN
    UPDATE piece SET quantite_stock = quantite_stock + OLD.quantite WHERE id_piece = OLD.id_piece;
END$$

-- ---------------------------------------------------------------------
-- CONTENIR : réception des achats (R8, statut de l'achat)
-- ---------------------------------------------------------------------
CREATE TRIGGER trg_contenir_bi BEFORE INSERT ON contenir
FOR EACH ROW
BEGIN
    IF (SELECT statut_achat FROM achat WHERE id_achat = NEW.id_achat) <> 'commande' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'On ne peut ajouter des lignes qu''à un achat au statut « commandé ».';
    END IF;
    SET NEW.quantite_recue = 0;   -- la réception se fait ensuite, par mise à jour
END$$

CREATE TRIGGER trg_contenir_bu BEFORE UPDATE ON contenir
FOR EACH ROW
BEGIN
    IF (SELECT statut_achat FROM achat WHERE id_achat = OLD.id_achat) IN ('recu','annule') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cet achat est clos (reçu ou annulé).';
    END IF;
    IF NEW.quantite_recue < OLD.quantite_recue THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La quantité reçue ne peut pas diminuer.';
    END IF;
    IF NEW.quantite_recue > NEW.quantite_commandee THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La quantité reçue dépasse la quantité commandée.';
    END IF;
END$$

CREATE TRIGGER trg_contenir_au AFTER UPDATE ON contenir
FOR EACH ROW
BEGIN
    DECLARE reste INT;
    IF NEW.quantite_recue > OLD.quantite_recue THEN
        -- R8 : chaque réception augmente le stock
        UPDATE piece SET quantite_stock = quantite_stock + (NEW.quantite_recue - OLD.quantite_recue)
         WHERE id_piece = NEW.id_piece;
        SELECT SUM(quantite_commandee - quantite_recue) INTO reste FROM contenir WHERE id_achat = NEW.id_achat;
        UPDATE achat
           SET statut_achat   = IF(reste = 0, 'recu', 'recu_partiellement'),
               date_reception = IF(reste = 0, CURRENT_DATE, date_reception)
         WHERE id_achat = NEW.id_achat;
    END IF;
END$$

CREATE TRIGGER trg_contenir_bd BEFORE DELETE ON contenir
FOR EACH ROW
BEGIN
    IF OLD.quantite_recue > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ligne déjà (partiellement) reçue : suppression impossible.';
    END IF;
END$$

CREATE TRIGGER trg_achat_bu BEFORE UPDATE ON achat
FOR EACH ROW
BEGIN
    IF NEW.statut_achat = 'annule' AND OLD.statut_achat <> 'annule'
       AND EXISTS (SELECT 1 FROM contenir WHERE id_achat = OLD.id_achat AND quantite_recue > 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Annulation impossible : des pièces de cet achat ont déjà été reçues.';
    END IF;
END$$

-- ---------------------------------------------------------------------
-- FACTURE (R12) : montant calculé et figé à l'émission
-- ---------------------------------------------------------------------
CREATE TRIGGER trg_facture_bi BEFORE INSERT ON facture
FOR EACH ROW
BEGIN
    DECLARE v_statut VARCHAR(20);
    DECLARE v_mo DECIMAL(12,2);
    DECLARE v_pieces DECIMAL(12,2);
    DECLARE v_num INT;
    SELECT statut_ordre INTO v_statut FROM ordre_reparation WHERE id_ordre = NEW.id_ordre;
    IF v_statut <> 'termine' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R12 : seul un ordre terminé peut être facturé.';
    END IF;
    SELECT COALESCE(SUM(prix_applique),0) INTO v_mo FROM realiser WHERE id_ordre = NEW.id_ordre;
    SELECT COALESCE(SUM(quantite * prix_unitaire),0) INTO v_pieces FROM utiliser WHERE id_ordre = NEW.id_ordre;
    SET NEW.montant_ht = v_mo + v_pieces;
    -- R14 : les acomptes déjà versés ne doivent pas dépasser le total TTC
    IF (SELECT COALESCE(SUM(montant),0) FROM paiement WHERE id_ordre = NEW.id_ordre)
       > ROUND(NEW.montant_ht * (1 + COALESCE(NEW.taux_tva,18) / 100), 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R14 : les acomptes versés dépassent le total TTC de cette facture.';
    END IF;
    IF NEW.date_emission IS NULL THEN
        SET NEW.date_emission = CURRENT_DATE;
    END IF;
    IF NEW.numero_facture IS NULL OR NEW.numero_facture = '' THEN
        SELECT COUNT(*) + 1 INTO v_num FROM facture WHERE YEAR(date_emission) = YEAR(NEW.date_emission);
        SET NEW.numero_facture = CONCAT('FAC-', YEAR(NEW.date_emission), '-', LPAD(v_num, 4, '0'));
    END IF;
END$$

CREATE TRIGGER trg_facture_ai AFTER INSERT ON facture
FOR EACH ROW
BEGIN
    UPDATE ordre_reparation SET statut_ordre = 'facture' WHERE id_ordre = NEW.id_ordre;
END$$

CREATE TRIGGER trg_facture_bu BEFORE UPDATE ON facture
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R12 : une facture émise ne peut pas être modifiée.';
END$$

CREATE TRIGGER trg_facture_bd BEFORE DELETE ON facture
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R12 : une facture émise ne peut pas être supprimée.';
END$$

-- ---------------------------------------------------------------------
-- PAIEMENT (R13, R14)
-- ---------------------------------------------------------------------
CREATE TRIGGER trg_paiement_bi BEFORE INSERT ON paiement
FOR EACH ROW
BEGIN
    DECLARE v_statut VARCHAR(20);
    DECLARE v_ttc DECIMAL(12,2);
    DECLARE v_deja DECIMAL(12,2);
    SELECT statut_ordre INTO v_statut FROM ordre_reparation WHERE id_ordre = NEW.id_ordre;
    IF v_statut = 'annule' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Paiement impossible : cet ordre est annulé.';
    END IF;
    IF NEW.mode_paiement IN ('wave','orange_money','virement') AND (NEW.reference_transaction IS NULL OR NEW.reference_transaction = '') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La référence de transaction est obligatoire pour Wave, Orange Money et virement.';
    END IF;
    SELECT ROUND(montant_ht * (1 + taux_tva / 100), 0) INTO v_ttc FROM facture WHERE id_ordre = NEW.id_ordre;
    IF v_ttc IS NULL THEN
        -- Avant la facture, seuls les acomptes sont acceptés
        IF NEW.nature <> 'acompte' THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R13 : avant l''émission de la facture, seul un acompte peut être enregistré.';
        END IF;
    ELSE
        SELECT COALESCE(SUM(montant),0) INTO v_deja FROM paiement WHERE id_ordre = NEW.id_ordre;
        IF v_deja + NEW.montant > v_ttc THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'R14 : la somme des paiements dépasserait le total TTC de la facture.';
        END IF;
    END IF;
END$$

CREATE TRIGGER trg_paiement_bu BEFORE UPDATE ON paiement
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un paiement enregistré ne se modifie pas.';
END$$

DELIMITER ;

-- ===== 03_vues.sql =====
-- =====================================================================
-- Vues : lectures courantes de l'application et indicateurs du gérant
-- =====================================================================
SET NAMES utf8mb4;
USE garage;

-- Ordre avec son véhicule et son client (retrouvé par le véhicule, R3)
CREATE OR REPLACE VIEW v_ordre AS
SELECT o.id_ordre, o.date_ouverture, o.date_cloture, o.km_entree, o.motif, o.statut_ordre,
       v.id_vehicule, v.immatriculation, m.marque, m.nom_modele,
       c.id_client, c.nom AS client_nom, c.prenom AS client_prenom, c.telephone AS client_telephone,
       o.id_employe, CONCAT(e.prenom, ' ', e.nom) AS ouvert_par
FROM ordre_reparation o
JOIN vehicule v ON v.id_vehicule = o.id_vehicule
JOIN modele   m ON m.id_modele   = v.id_modele
JOIN client   c ON c.id_client   = v.id_client
JOIN employe  e ON e.id_employe  = o.id_employe;

-- Montant en cours d'un ordre (main-d'œuvre + pièces), avant ou après facture
CREATE OR REPLACE VIEW v_montant_ordre AS
SELECT o.id_ordre,
       COALESCE((SELECT SUM(r.prix_applique) FROM realiser r WHERE r.id_ordre = o.id_ordre), 0) AS main_oeuvre,
       COALESCE((SELECT SUM(u.quantite * u.prix_unitaire) FROM utiliser u WHERE u.id_ordre = o.id_ordre), 0) AS pieces
FROM ordre_reparation o;

-- Situation de chaque facture : TTC, payé, reste dû (R14)
CREATE OR REPLACE VIEW v_situation_facture AS
SELECT f.id_facture, f.numero_facture, f.date_emission, f.id_ordre,
       f.montant_ht, f.taux_tva,
       ROUND(f.montant_ht * (1 + f.taux_tva / 100), 0) AS montant_ttc,
       COALESCE(p.paye, 0) AS montant_paye,
       ROUND(f.montant_ht * (1 + f.taux_tva / 100), 0) - COALESCE(p.paye, 0) AS reste_a_payer
FROM facture f
LEFT JOIN (SELECT id_ordre, SUM(montant) AS paye FROM paiement GROUP BY id_ordre) p
       ON p.id_ordre = f.id_ordre;

-- R9 : pièces au niveau ou sous le seuil d'alerte
CREATE OR REPLACE VIEW v_alerte_stock AS
SELECT id_piece, reference, designation, categorie_piece, quantite_stock, seuil_alerte,
       seuil_alerte - quantite_stock AS manque
FROM piece
WHERE quantite_stock <= seuil_alerte;

-- Historique d'un véhicule (UC-09)
CREATE OR REPLACE VIEW v_historique_vehicule AS
SELECT o.id_vehicule, o.id_ordre, o.date_ouverture, o.date_cloture, o.km_entree, o.motif, o.statut_ordre,
       mo.main_oeuvre, mo.pieces, f.numero_facture
FROM ordre_reparation o
JOIN v_montant_ordre mo ON mo.id_ordre = o.id_ordre
LEFT JOIN facture f ON f.id_ordre = o.id_ordre;

-- Chiffre d'affaires et marge sur pièces par mois (UC-10)
-- Coût d'une pièce = prix d'achat moyen constaté dans les achats
CREATE OR REPLACE VIEW v_cout_piece AS
SELECT id_piece, ROUND(SUM(quantite_commandee * prix_achat_unitaire) / SUM(quantite_commandee), 0) AS cout_moyen
FROM contenir GROUP BY id_piece;

CREATE OR REPLACE VIEW v_ca_mensuel AS
SELECT DATE_FORMAT(f.date_emission, '%Y-%m') AS mois,
       COUNT(*) AS nb_factures,
       SUM(f.montant_ht) AS ca_ht,
       SUM(ROUND(f.montant_ht * (1 + f.taux_tva / 100), 0)) AS ca_ttc,
       SUM(f.montant_ht) - SUM(COALESCE(cp.cout, 0)) AS marge_brute
FROM facture f
LEFT JOIN (SELECT u.id_ordre, SUM(u.quantite * COALESCE(c.cout_moyen, 0)) AS cout
             FROM utiliser u LEFT JOIN v_cout_piece c ON c.id_piece = u.id_piece
            GROUP BY u.id_ordre) cp ON cp.id_ordre = f.id_ordre
GROUP BY DATE_FORMAT(f.date_emission, '%Y-%m');

-- Productivité des mécaniciens et apprentis (UC-10)
CREATE OR REPLACE VIEW v_productivite AS
SELECT e.id_employe, e.prenom, e.nom, e.fonction,
       COUNT(DISTINCT r.id_ordre) AS nb_ordres,
       COALESCE(SUM(r.heures_passees), 0) AS heures,
       COALESCE(SUM(r.prix_applique), 0) AS main_oeuvre_facturable
FROM employe e
LEFT JOIN realiser r ON r.id_employe = e.id_employe
WHERE e.fonction IN ('mecanicien','apprenti')
GROUP BY e.id_employe, e.prenom, e.nom, e.fonction;

-- Pannes fréquentes : catégories de prestations les plus réalisées (UC-10)
CREATE OR REPLACE VIEW v_pannes_frequentes AS
SELECT cp.libelle_categorie, COUNT(*) AS nb_interventions, COUNT(DISTINCT r.id_ordre) AS nb_ordres
FROM realiser r
JOIN prestation p ON p.id_prestation = r.id_prestation
JOIN cat_prestation cp ON cp.id_cat_prestation = p.id_cat_prestation
GROUP BY cp.libelle_categorie;

-- ===== 04_donnees.sql =====
-- =====================================================================
-- Données fictives (garage à Dakar, septembre à décembre 2026)
-- À charger après 01_schema, 02_triggers et 03_vues : les déclencheurs
-- mettent à jour le stock, les statuts et les montants des factures.
-- =====================================================================
USE garage;


-- Clients
INSERT INTO client (nom, prenom, telephone, type_client, adresse, date_enregistrement) VALUES ('Diop','Awa','771234567','particulier','Sicap Liberté 2, Dakar','2025-03-12');
INSERT INTO client (nom, prenom, telephone, type_client, adresse, date_enregistrement) VALUES ('Fall','Moussa','776543210','particulier','Parcelles Assainies U17','2025-06-02');
INSERT INTO client (nom, prenom, telephone, type_client, adresse, date_enregistrement) VALUES ('Sotrac SA',NULL,'338201122','entreprise','Zone industrielle, Hann','2024-11-20');
INSERT INTO client (nom, prenom, telephone, type_client, adresse, date_enregistrement) VALUES ('Ndiaye','Fatou','704455667','particulier','Mermoz, Dakar','2026-01-15');
INSERT INTO client (nom, prenom, telephone, type_client, adresse, date_enregistrement) VALUES ('Sy','Ibrahima','775556677','particulier','Rufisque Est','2025-09-08');
INSERT INTO client (nom, prenom, telephone, type_client, adresse, date_enregistrement) VALUES ('Transports Baobab',NULL,'338654321','transport','Route de Rufisque, Thiaroye','2024-07-01');
INSERT INTO client (nom, prenom, telephone, type_client, adresse, date_enregistrement) VALUES ('Ba','Mariama','781112233','particulier','Ouakam','2026-02-20');
INSERT INTO client (nom, prenom, telephone, type_client, adresse, date_enregistrement) VALUES ('Gaye','Cheikh','772223344','particulier','Grand Yoff','2025-12-03');
INSERT INTO client (nom, prenom, telephone, type_client, adresse, date_enregistrement) VALUES ('Kane','Abdoulaye','763334455','particulier','Pikine Nord','2026-04-11');
INSERT INTO client (nom, prenom, telephone, type_client, adresse, date_enregistrement) VALUES ('Faye','Ndeye','779998877','particulier','Liberté 6','2026-05-30');
INSERT INTO client (nom, prenom, telephone, type_client, adresse, date_enregistrement) VALUES ('Senelec Agence Hann',NULL,'338399000','entreprise','Hann Bel-Air','2025-01-10');
INSERT INTO client (nom, prenom, telephone, type_client, adresse, date_enregistrement) VALUES ('Thiam','Ousmane','705556644','particulier','Keur Massar','2026-07-14');
INSERT INTO client (nom, prenom, telephone, type_client, adresse, date_enregistrement) VALUES ('Allo Taxi Dakar',NULL,'338776655','transport','Colobane','2025-04-18');
INSERT INTO client (nom, prenom, telephone, type_client, adresse, date_enregistrement) VALUES ('Mbaye','Khady','774441122','particulier','Yoff Tonghor','2026-08-22');
INSERT INTO client (nom, prenom, telephone, type_client, adresse, date_enregistrement) VALUES ('Cisse','Modou','768887766','particulier','Guédiawaye','2026-09-05');

-- Modèles
INSERT INTO modele (marque, nom_modele, carburant) VALUES ('Toyota','Corolla','essence');
INSERT INTO modele (marque, nom_modele, carburant) VALUES ('Peugeot','308','diesel');
INSERT INTO modele (marque, nom_modele, carburant) VALUES ('Hyundai','Tucson','diesel');
INSERT INTO modele (marque, nom_modele, carburant) VALUES ('Renault','Clio','essence');
INSERT INTO modele (marque, nom_modele, carburant) VALUES ('Toyota','Hilux','diesel');
INSERT INTO modele (marque, nom_modele, carburant) VALUES ('Toyota','HiAce','diesel');
INSERT INTO modele (marque, nom_modele, carburant) VALUES ('Kia','Picanto','essence');
INSERT INTO modele (marque, nom_modele, carburant) VALUES ('Mercedes','Sprinter','diesel');
INSERT INTO modele (marque, nom_modele, carburant) VALUES ('Nissan','Almera','essence');
INSERT INTO modele (marque, nom_modele, carburant) VALUES ('Toyota','RAV4','hybride');
INSERT INTO modele (marque, nom_modele, carburant) VALUES ('Peugeot','Partner','diesel');
INSERT INTO modele (marque, nom_modele, carburant) VALUES ('Suzuki','Alto','essence');

-- Véhicules (le propriétaire est le client de leurs ordres)
INSERT INTO vehicule (immatriculation, numero_chassis, couleur, annee_mise_en_circulation, id_modele, id_client) VALUES ('DK-4521-AB','JTDBR32E720045671','Gris',2012,1,1);
INSERT INTO vehicule (immatriculation, numero_chassis, couleur, annee_mise_en_circulation, id_modele, id_client) VALUES ('TH-2087-C',NULL,'Blanc',2015,2,2);
INSERT INTO vehicule (immatriculation, numero_chassis, couleur, annee_mise_en_circulation, id_modele, id_client) VALUES ('DK-9930-BA','KMHJ381ABCU45678','Noir',2019,3,3);
INSERT INTO vehicule (immatriculation, numero_chassis, couleur, annee_mise_en_circulation, id_modele, id_client) VALUES ('DK-1174-AF',NULL,'Rouge',2010,4,4);
INSERT INTO vehicule (immatriculation, numero_chassis, couleur, annee_mise_en_circulation, id_modele, id_client) VALUES ('SL-3310-A',NULL,'Blanc',2014,5,5);
INSERT INTO vehicule (immatriculation, numero_chassis, couleur, annee_mise_en_circulation, id_modele, id_client) VALUES ('DK-6612-BB','JTFSS22P900123456','Blanc',2016,6,6);
INSERT INTO vehicule (immatriculation, numero_chassis, couleur, annee_mise_en_circulation, id_modele, id_client) VALUES ('DK-6613-BB',NULL,'Blanc',2017,6,6);
INSERT INTO vehicule (immatriculation, numero_chassis, couleur, annee_mise_en_circulation, id_modele, id_client) VALUES ('DK-2045-AH',NULL,'Bleu',2018,7,7);
INSERT INTO vehicule (immatriculation, numero_chassis, couleur, annee_mise_en_circulation, id_modele, id_client) VALUES ('DK-7788-AC','WDB9066331S123456','Blanc',2013,8,6);
INSERT INTO vehicule (immatriculation, numero_chassis, couleur, annee_mise_en_circulation, id_modele, id_client) VALUES ('DK-3021-AD',NULL,'Gris',2011,9,8);
INSERT INTO vehicule (immatriculation, numero_chassis, couleur, annee_mise_en_circulation, id_modele, id_client) VALUES ('DK-5540-AE',NULL,'Noir',2020,10,9);
INSERT INTO vehicule (immatriculation, numero_chassis, couleur, annee_mise_en_circulation, id_modele, id_client) VALUES ('DK-8123-AG',NULL,'Blanc',2016,11,11);
INSERT INTO vehicule (immatriculation, numero_chassis, couleur, annee_mise_en_circulation, id_modele, id_client) VALUES ('DK-8124-AG',NULL,'Blanc',2016,11,11);
INSERT INTO vehicule (immatriculation, numero_chassis, couleur, annee_mise_en_circulation, id_modele, id_client) VALUES ('DK-1990-AK',NULL,'Jaune',2009,1,13);
INSERT INTO vehicule (immatriculation, numero_chassis, couleur, annee_mise_en_circulation, id_modele, id_client) VALUES ('DK-1991-AK',NULL,'Jaune',2008,9,13);
INSERT INTO vehicule (immatriculation, numero_chassis, couleur, annee_mise_en_circulation, id_modele, id_client) VALUES ('DK-4410-AL',NULL,'Vert',2014,12,10);
INSERT INTO vehicule (immatriculation, numero_chassis, couleur, annee_mise_en_circulation, id_modele, id_client) VALUES ('DK-2277-AM',NULL,'Gris',2013,4,12);
INSERT INTO vehicule (immatriculation, numero_chassis, couleur, annee_mise_en_circulation, id_modele, id_client) VALUES ('DK-6001-AN',NULL,'Blanc',2018,7,14);
INSERT INTO vehicule (immatriculation, numero_chassis, couleur, annee_mise_en_circulation, id_modele, id_client) VALUES ('DK-9050-AP',NULL,'Bleu',2012,2,15);
INSERT INTO vehicule (immatriculation, numero_chassis, couleur, annee_mise_en_circulation, id_modele, id_client) VALUES ('DK-3399-BC','JTMRF4DV0A1234567','Argent',2021,10,3);

-- Employés et comptes d'accès (mot de passe des comptes de démonstration : garage2026)
INSERT INTO employe (nom, prenom, telephone, fonction, date_embauche, actif, login, mot_de_passe_hash) VALUES ('Diop','Mamadou','771000001','gerant','2015-02-01',1,'mdiop','$2y$10$X4zfKjg1iJLQUx6CWjSpcOHmGS3Qjv1Sl.6sQJGP83Ac2Qly0I3mi');
INSERT INTO employe (nom, prenom, telephone, fonction, date_embauche, actif, login, mot_de_passe_hash) VALUES ('Fall','Aïssatou','771000002','receptionniste','2019-06-15',1,'afall','$2y$10$X4zfKjg1iJLQUx6CWjSpcOHmGS3Qjv1Sl.6sQJGP83Ac2Qly0I3mi');
INSERT INTO employe (nom, prenom, telephone, fonction, date_embauche, actif, login, mot_de_passe_hash) VALUES ('Ndoye','Babacar','771000003','mecanicien','2016-09-01',1,'bndoye','$2y$10$X4zfKjg1iJLQUx6CWjSpcOHmGS3Qjv1Sl.6sQJGP83Ac2Qly0I3mi');
INSERT INTO employe (nom, prenom, telephone, fonction, date_embauche, actif, login, mot_de_passe_hash) VALUES ('Sy','Pape','771000004','mecanicien','2018-03-12',1,'psy','$2y$10$X4zfKjg1iJLQUx6CWjSpcOHmGS3Qjv1Sl.6sQJGP83Ac2Qly0I3mi');
INSERT INTO employe (nom, prenom, telephone, fonction, date_embauche, actif, login, mot_de_passe_hash) VALUES ('Mane','Lamine','771000005','mecanicien','2021-01-04',1,'lmane','$2y$10$X4zfKjg1iJLQUx6CWjSpcOHmGS3Qjv1Sl.6sQJGP83Ac2Qly0I3mi');
INSERT INTO employe (nom, prenom, telephone, fonction, date_embauche, actif, login, mot_de_passe_hash) VALUES ('Gueye','Ousmane','771000006','apprenti','2024-10-01',1,NULL,NULL);
INSERT INTO employe (nom, prenom, telephone, fonction, date_embauche, actif, login, mot_de_passe_hash) VALUES ('Seck','Ibrahima','771000007','magasinier','2020-05-18',1,'iseck','$2y$10$X4zfKjg1iJLQUx6CWjSpcOHmGS3Qjv1Sl.6sQJGP83Ac2Qly0I3mi');
INSERT INTO employe (nom, prenom, telephone, fonction, date_embauche, actif, login, mot_de_passe_hash) VALUES ('Sarr','Daouda','771000008','apprenti','2023-02-01',0,NULL,NULL);

-- Catégories de prestations
INSERT INTO cat_prestation (libelle_categorie) VALUES ('Entretien');
INSERT INTO cat_prestation (libelle_categorie) VALUES ('Freinage');
INSERT INTO cat_prestation (libelle_categorie) VALUES ('Moteur');
INSERT INTO cat_prestation (libelle_categorie) VALUES ('Électricité');
INSERT INTO cat_prestation (libelle_categorie) VALUES ('Suspension et direction');
INSERT INTO cat_prestation (libelle_categorie) VALUES ('Transmission');
INSERT INTO cat_prestation (libelle_categorie) VALUES ('Climatisation et refroidissement');
INSERT INTO cat_prestation (libelle_categorie) VALUES ('Diagnostic');

-- Prestations (tarifs horaires en FCFA)
INSERT INTO prestation (libelle_prestation, duree_standard, tarif_horaire, id_cat_prestation) VALUES ('Vidange moteur + filtre',1.0,8000,1);
INSERT INTO prestation (libelle_prestation, duree_standard, tarif_horaire, id_cat_prestation) VALUES ('Révision complète',3.0,8000,1);
INSERT INTO prestation (libelle_prestation, duree_standard, tarif_horaire, id_cat_prestation) VALUES ('Remplacement plaquettes avant',1.5,9000,2);
INSERT INTO prestation (libelle_prestation, duree_standard, tarif_horaire, id_cat_prestation) VALUES ('Remplacement disques et plaquettes',2.5,9000,2);
INSERT INTO prestation (libelle_prestation, duree_standard, tarif_horaire, id_cat_prestation) VALUES ('Purge liquide de frein',1.0,8000,2);
INSERT INTO prestation (libelle_prestation, duree_standard, tarif_horaire, id_cat_prestation) VALUES ('Remplacement courroie de distribution',4.0,12000,3);
INSERT INTO prestation (libelle_prestation, duree_standard, tarif_horaire, id_cat_prestation) VALUES ('Remplacement joint de culasse',8.0,12000,3);
INSERT INTO prestation (libelle_prestation, duree_standard, tarif_horaire, id_cat_prestation) VALUES ('Réglage injection',2.0,12000,3);
INSERT INTO prestation (libelle_prestation, duree_standard, tarif_horaire, id_cat_prestation) VALUES ('Remplacement batterie',0.5,8000,4);
INSERT INTO prestation (libelle_prestation, duree_standard, tarif_horaire, id_cat_prestation) VALUES ('Réparation alternateur',2.0,10000,4);
INSERT INTO prestation (libelle_prestation, duree_standard, tarif_horaire, id_cat_prestation) VALUES ('Remplacement amortisseurs',2.5,9000,5);
INSERT INTO prestation (libelle_prestation, duree_standard, tarif_horaire, id_cat_prestation) VALUES ('Changement rotules / biellettes',1.5,9000,5);
INSERT INTO prestation (libelle_prestation, duree_standard, tarif_horaire, id_cat_prestation) VALUES ('Remplacement embrayage',5.0,11000,6);
INSERT INTO prestation (libelle_prestation, duree_standard, tarif_horaire, id_cat_prestation) VALUES ('Recharge climatisation',1.0,10000,7);
INSERT INTO prestation (libelle_prestation, duree_standard, tarif_horaire, id_cat_prestation) VALUES ('Remplacement radiateur',2.0,10000,7);
INSERT INTO prestation (libelle_prestation, duree_standard, tarif_horaire, id_cat_prestation) VALUES ('Diagnostic électronique',1.0,10000,8);
INSERT INTO prestation (libelle_prestation, duree_standard, tarif_horaire, id_cat_prestation) VALUES ('Géométrie / parallélisme',1.0,9000,5);

-- Pièces (stock initial)
INSERT INTO piece (reference, designation, categorie_piece, etat, prix_vente, quantite_stock, seuil_alerte) VALUES ('FH-TY-01','Filtre à huile Toyota','filtration','neuve',4500,14,5);
INSERT INTO piece (reference, designation, categorie_piece, etat, prix_vente, quantite_stock, seuil_alerte) VALUES ('FH-PG-01','Filtre à huile Peugeot','filtration','neuve',5000,10,4);
INSERT INTO piece (reference, designation, categorie_piece, etat, prix_vente, quantite_stock, seuil_alerte) VALUES ('FA-UNI-01','Filtre à air universel','filtration','neuve',6000,12,4);
INSERT INTO piece (reference, designation, categorie_piece, etat, prix_vente, quantite_stock, seuil_alerte) VALUES ('HM-5W30','Huile moteur 5W30 (5 L)','consommable','neuve',22000,20,6);
INSERT INTO piece (reference, designation, categorie_piece, etat, prix_vente, quantite_stock, seuil_alerte) VALUES ('HM-15W40','Huile moteur 15W40 (5 L)','consommable','neuve',16000,22,6);
INSERT INTO piece (reference, designation, categorie_piece, etat, prix_vente, quantite_stock, seuil_alerte) VALUES ('LF-DOT4','Liquide de frein DOT4 (1 L)','consommable','neuve',5500,9,6);
INSERT INTO piece (reference, designation, categorie_piece, etat, prix_vente, quantite_stock, seuil_alerte) VALUES ('PL-PG-308','Plaquettes AV Peugeot 308','freinage','neuve',28000,6,4);
INSERT INTO piece (reference, designation, categorie_piece, etat, prix_vente, quantite_stock, seuil_alerte) VALUES ('PL-TY-COR','Plaquettes AV Toyota Corolla','freinage','neuve',26000,7,3);
INSERT INTO piece (reference, designation, categorie_piece, etat, prix_vente, quantite_stock, seuil_alerte) VALUES ('DS-TY-COR','Disques AV Toyota Corolla (paire)','freinage','neuve',55000,3,2);
INSERT INTO piece (reference, designation, categorie_piece, etat, prix_vente, quantite_stock, seuil_alerte) VALUES ('CD-HY-22','Kit courroie distribution Hyundai','moteur','neuve',85000,3,2);
INSERT INTO piece (reference, designation, categorie_piece, etat, prix_vente, quantite_stock, seuil_alerte) VALUES ('CD-TY-HIA','Kit courroie distribution Toyota HiAce','moteur','neuve',95000,3,2);
INSERT INTO piece (reference, designation, categorie_piece, etat, prix_vente, quantite_stock, seuil_alerte) VALUES ('JC-NS-ALM','Joint de culasse Nissan Almera','moteur','neuve',35000,2,1);
INSERT INTO piece (reference, designation, categorie_piece, etat, prix_vente, quantite_stock, seuil_alerte) VALUES ('BT-70AH','Batterie 70 Ah','electricite','neuve',65000,6,2);
INSERT INTO piece (reference, designation, categorie_piece, etat, prix_vente, quantite_stock, seuil_alerte) VALUES ('BT-45AH','Batterie 45 Ah','electricite','neuve',45000,4,2);
INSERT INTO piece (reference, designation, categorie_piece, etat, prix_vente, quantite_stock, seuil_alerte) VALUES ('ALT-TY-REC','Alternateur Toyota (reconditionné)','electricite','occasion',90000,2,1);
INSERT INTO piece (reference, designation, categorie_piece, etat, prix_vente, quantite_stock, seuil_alerte) VALUES ('AM-AV-308','Amortisseur AV Peugeot 308','suspension','neuve',42000,4,2);
INSERT INTO piece (reference, designation, categorie_piece, etat, prix_vente, quantite_stock, seuil_alerte) VALUES ('RT-UNI-01','Rotule de direction','suspension','neuve',15000,8,3);
INSERT INTO piece (reference, designation, categorie_piece, etat, prix_vente, quantite_stock, seuil_alerte) VALUES ('KE-RN-CLIO','Kit embrayage Renault Clio','transmission','neuve',120000,2,1);
INSERT INTO piece (reference, designation, categorie_piece, etat, prix_vente, quantite_stock, seuil_alerte) VALUES ('KE-TY-HIL','Kit embrayage Toyota Hilux','transmission','neuve',165000,1,1);
INSERT INTO piece (reference, designation, categorie_piece, etat, prix_vente, quantite_stock, seuil_alerte) VALUES ('RD-TY-COR','Radiateur Toyota Corolla','refroidissement','occasion',70000,2,1);
INSERT INTO piece (reference, designation, categorie_piece, etat, prix_vente, quantite_stock, seuil_alerte) VALUES ('LR-5L','Liquide de refroidissement (5 L)','consommable','neuve',9000,10,4);
INSERT INTO piece (reference, designation, categorie_piece, etat, prix_vente, quantite_stock, seuil_alerte) VALUES ('GZ-R134','Gaz climatisation R134a','consommable','neuve',18000,5,2);
INSERT INTO piece (reference, designation, categorie_piece, etat, prix_vente, quantite_stock, seuil_alerte) VALUES ('BG-NGK','Bougie d''allumage NGK','moteur','neuve',4000,24,8);
INSERT INTO piece (reference, designation, categorie_piece, etat, prix_vente, quantite_stock, seuil_alerte) VALUES ('ES-UNI-01','Balai d''essuie-glace','carrosserie','neuve',3500,10,4);

-- Fournisseurs
INSERT INTO fournisseur (nom, telephone, adresse, delai_moyen) VALUES ('CFAO Motors Pièces','338497700','Boulevard du Centenaire, Dakar',5);
INSERT INTO fournisseur (nom, telephone, adresse, delai_moyen) VALUES ('Sénégal Auto Pièces','338231010','Avenue Lamine Guèye, Dakar',3);
INSERT INTO fournisseur (nom, telephone, adresse, delai_moyen) VALUES ('Colobane Pièces Occasion','776661122','Marché Colobane',1);
INSERT INTO fournisseur (nom, telephone, adresse, delai_moyen) VALUES ('Total Lubrifiants Sénégal','338890000','Route des Hydrocarbures, Bel-Air',4);

-- Achats : lignes commandées puis réception (le stock augmente par déclencheur)
INSERT INTO achat (date_commande, id_fournisseur) VALUES ('2026-09-02',4);
INSERT INTO contenir (id_achat, id_piece, quantite_commandee, prix_achat_unitaire) VALUES (1,4,20,15500);
INSERT INTO contenir (id_achat, id_piece, quantite_commandee, prix_achat_unitaire) VALUES (1,5,20,11000);
INSERT INTO contenir (id_achat, id_piece, quantite_commandee, prix_achat_unitaire) VALUES (1,21,10,6000);
UPDATE contenir SET quantite_recue = quantite_commandee WHERE id_achat = 1;
UPDATE achat SET date_reception = '2026-09-06' WHERE id_achat = 1;
INSERT INTO achat (date_commande, id_fournisseur) VALUES ('2026-09-15',1);
INSERT INTO contenir (id_achat, id_piece, quantite_commandee, prix_achat_unitaire) VALUES (2,1,15,2800);
INSERT INTO contenir (id_achat, id_piece, quantite_commandee, prix_achat_unitaire) VALUES (2,7,6,19000);
INSERT INTO contenir (id_achat, id_piece, quantite_commandee, prix_achat_unitaire) VALUES (2,8,6,18000);
INSERT INTO contenir (id_achat, id_piece, quantite_commandee, prix_achat_unitaire) VALUES (2,13,4,48000);
UPDATE contenir SET quantite_recue = quantite_commandee WHERE id_achat = 2;
UPDATE achat SET date_reception = '2026-09-20' WHERE id_achat = 2;
INSERT INTO achat (date_commande, id_fournisseur) VALUES ('2026-10-10',2);
INSERT INTO contenir (id_achat, id_piece, quantite_commandee, prix_achat_unitaire) VALUES (3,10,2,62000);
INSERT INTO contenir (id_achat, id_piece, quantite_commandee, prix_achat_unitaire) VALUES (3,11,2,70000);
INSERT INTO contenir (id_achat, id_piece, quantite_commandee, prix_achat_unitaire) VALUES (3,17,6,10000);
INSERT INTO contenir (id_achat, id_piece, quantite_commandee, prix_achat_unitaire) VALUES (3,23,20,2500);
UPDATE contenir SET quantite_recue = quantite_commandee WHERE id_achat = 3;
UPDATE achat SET date_reception = '2026-10-13' WHERE id_achat = 3;
INSERT INTO achat (date_commande, id_fournisseur) VALUES ('2026-11-05',3);
INSERT INTO contenir (id_achat, id_piece, quantite_commandee, prix_achat_unitaire) VALUES (4,15,2,60000);
INSERT INTO contenir (id_achat, id_piece, quantite_commandee, prix_achat_unitaire) VALUES (4,20,1,48000);
UPDATE contenir SET quantite_recue = quantite_commandee WHERE id_achat = 4;
UPDATE achat SET date_reception = '2026-11-06' WHERE id_achat = 4;
INSERT INTO achat (date_commande, id_fournisseur) VALUES ('2026-12-08',1);
INSERT INTO contenir (id_achat, id_piece, quantite_commandee, prix_achat_unitaire) VALUES (5,2,10,3200);
INSERT INTO contenir (id_achat, id_piece, quantite_commandee, prix_achat_unitaire) VALUES (5,6,10,3500);
INSERT INTO contenir (id_achat, id_piece, quantite_commandee, prix_achat_unitaire) VALUES (5,16,4,30000);
INSERT INTO contenir (id_achat, id_piece, quantite_commandee, prix_achat_unitaire) VALUES (5,18,2,85000);
UPDATE contenir SET quantite_recue = quantite_commandee WHERE id_achat = 5 AND id_piece IN (2,6);
INSERT INTO achat (date_commande, id_fournisseur) VALUES ('2026-12-18',2);
INSERT INTO contenir (id_achat, id_piece, quantite_commandee, prix_achat_unitaire) VALUES (6,9,4,38000);
INSERT INTO contenir (id_achat, id_piece, quantite_commandee, prix_achat_unitaire) VALUES (6,12,2,24000);
INSERT INTO contenir (id_achat, id_piece, quantite_commandee, prix_achat_unitaire) VALUES (6,14,4,31000);

-- Ordres de réparation, travaux, pièces, factures et paiements

-- Ordre 1
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-09-01',113000,'Fuite de liquide de refroidissement',2,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (1,15,3,1.60,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (1,20,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (1,21,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-09-02' WHERE id_ordre = 1;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-09-02',18.00,1);

-- Ordre 2
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-09-01',93000,'Révision périodique',19,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (2,2,3,3.00,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (2,2,6,1.50,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (2,4,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (2,1,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (2,3,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (2,23,4,0) ON DUPLICATE KEY UPDATE quantite = quantite + 4;
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) VALUES ('2026-09-01',5000,'acompte','especes',NULL,2);
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-09-03' WHERE id_ordre = 2;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-09-03',18.00,2);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-09-03', reste_a_payer, 'solde', 'especes', NULL, id_ordre FROM v_situation_facture WHERE id_ordre = 2 AND reste_a_payer > 0;

-- Ordre 3
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-09-05',125000,'Freins qui vibrent',2,1);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (3,4,5,2.00,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (3,4,6,1.00,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (3,9,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (3,8,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-09-06' WHERE id_ordre = 3;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-09-06',18.00,3);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-09-06', reste_a_payer, 'solde', 'wave', 'WA33960779', id_ordre FROM v_situation_facture WHERE id_ordre = 3 AND reste_a_payer > 0;

-- Ordre 4
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-09-05',138000,'Voyant batterie allumé',2,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (4,10,4,2.40,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (4,15,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) VALUES ('2026-09-05',5000,'acompte','especes',NULL,4);
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-09-06' WHERE id_ordre = 4;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-09-06',18.00,4);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-09-06', reste_a_payer, 'solde', 'especes', NULL, id_ordre FROM v_situation_facture WHERE id_ordre = 4 AND reste_a_payer > 0;

-- Ordre 5
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-09-06',94000,'Bruit au freinage',14,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (5,3,4,2.25,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (5,7,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (5,1,3,1.00,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (5,4,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (5,1,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) VALUES ('2026-09-06',5000,'acompte','especes',NULL,5);
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-09-06' WHERE id_ordre = 5;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-09-06',18.00,5);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-09-06', reste_a_payer, 'solde', 'orange_money', 'OR28689916', id_ordre FROM v_situation_facture WHERE id_ordre = 5 AND reste_a_payer > 0;

-- Ordre 6
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-09-12',127000,'Fuite de liquide de refroidissement',18,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (6,15,3,3.00,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (6,20,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (6,21,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (6,1,4,1.00,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (6,4,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (6,1,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-09-12' WHERE id_ordre = 6;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-09-12',18.00,6);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-09-12', ROUND(reste_a_payer/2,0), 'partiel', 'virement', 'VI57484087', id_ordre FROM v_situation_facture WHERE id_ordre = 6 AND reste_a_payer > 1;

-- Ordre 7
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-09-15',85000,'Train avant bruyant',4,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (7,11,5,2.50,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (7,11,6,1.25,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (7,16,2,0) ON DUPLICATE KEY UPDATE quantite = quantite + 2;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-09-18' WHERE id_ordre = 7;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-09-18',18.00,7);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-09-18', reste_a_payer, 'solde', 'cheque', NULL, id_ordre FROM v_situation_facture WHERE id_ordre = 7 AND reste_a_payer > 0;

-- Ordre 8
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-09-18',117000,'Révision périodique',12,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (8,2,5,3.60,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (8,4,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (8,1,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (8,3,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (8,23,4,0) ON DUPLICATE KEY UPDATE quantite = quantite + 4;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-09-20' WHERE id_ordre = 8;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-09-20',18.00,8);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-09-20', reste_a_payer, 'solde', 'virement', 'VI79571586', id_ordre FROM v_situation_facture WHERE id_ordre = 8 AND reste_a_payer > 0;

-- Ordre 9
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-09-27',177000,'Jeu dans la direction',16,1);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (9,12,4,1.50,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (9,12,6,0.75,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (9,17,2,0) ON DUPLICATE KEY UPDATE quantite = quantite + 2;
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (9,1,5,0.80,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (9,4,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (9,1,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) VALUES ('2026-09-27',5000,'acompte','especes',NULL,9);
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-09-30' WHERE id_ordre = 9;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-09-30',18.00,9);

-- Ordre 10
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-09-30',201000,'Ne démarre plus le matin',11,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (10,9,5,0.60,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (10,13,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (10,16,4,1.50,0);
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-10-01' WHERE id_ordre = 10;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-10-01',18.00,10);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-10-01', reste_a_payer, 'solde', 'cheque', NULL, id_ordre FROM v_situation_facture WHERE id_ordre = 10 AND reste_a_payer > 0;

-- Ordre 11
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-09-30',102000,'Voyant moteur allumé',19,1);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (11,16,4,1.00,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (11,16,6,0.50,0);
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-09-30' WHERE id_ordre = 11;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-09-30',18.00,11);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-09-30', reste_a_payer, 'solde', 'cheque', NULL, id_ordre FROM v_situation_facture WHERE id_ordre = 11 AND reste_a_payer > 0;

-- Ordre 12
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-10-02',88000,'Freins qui vibrent',10,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (12,4,3,3.00,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (12,9,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (12,8,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) VALUES ('2026-10-02',10000,'acompte','especes',NULL,12);
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-10-03' WHERE id_ordre = 12;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-10-03',18.00,12);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-10-03', reste_a_payer, 'solde', 'virement', 'VI40026139', id_ordre FROM v_situation_facture WHERE id_ordre = 12 AND reste_a_payer > 0;

-- Ordre 13
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-10-03',170000,'Train avant bruyant',3,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (13,11,3,2.50,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (13,16,2,0) ON DUPLICATE KEY UPDATE quantite = quantite + 2;
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (13,1,4,0.80,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (13,4,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (13,1,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-10-03' WHERE id_ordre = 13;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-10-03',18.00,13);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-10-03', reste_a_payer, 'solde', 'wave', 'WA54492893', id_ordre FROM v_situation_facture WHERE id_ordre = 13 AND reste_a_payer > 0;

-- Ordre 14
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-10-05',208000,'Embrayage qui patine',11,1);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (14,13,3,5.00,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (14,13,6,2.50,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (14,18,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-10-06' WHERE id_ordre = 14;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-10-06',18.00,14);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-10-06', ROUND(reste_a_payer/2,0), 'partiel', 'wave', 'WA27388652', id_ordre FROM v_situation_facture WHERE id_ordre = 14 AND reste_a_payer > 1;

-- Ordre 15
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-10-05',184000,'Courroie de distribution à remplacer',15,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (15,6,5,6.00,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (15,10,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-10-07' WHERE id_ordre = 15;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-10-07',18.00,15);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-10-07', ROUND(reste_a_payer/2,0), 'partiel', 'especes', NULL, id_ordre FROM v_situation_facture WHERE id_ordre = 15 AND reste_a_payer > 1;

-- Ordre 16
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-10-09',202000,'Climatisation ne refroidit plus',6,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (16,14,5,0.80,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (16,14,6,0.40,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (16,22,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-10-10' WHERE id_ordre = 16;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-10-10',18.00,16);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-10-10', reste_a_payer, 'solde', 'especes', NULL, id_ordre FROM v_situation_facture WHERE id_ordre = 16 AND reste_a_payer > 0;

-- Ordre 17
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-10-09',212000,'Bruit au freinage',11,2);
UPDATE ordre_reparation SET statut_ordre = 'annule' WHERE id_ordre = 17;

-- Ordre 18
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-10-11',149000,'Jeu dans la direction',2,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (18,12,3,1.50,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (18,17,2,0) ON DUPLICATE KEY UPDATE quantite = quantite + 2;
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) VALUES ('2026-10-11',5000,'acompte','especes',NULL,18);
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-10-12' WHERE id_ordre = 18;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-10-12',18.00,18);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-10-12', reste_a_payer, 'solde', 'wave', 'WA16761851', id_ordre FROM v_situation_facture WHERE id_ordre = 18 AND reste_a_payer > 0;

-- Ordre 19
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-10-11',177000,'Climatisation ne refroidit plus',3,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (19,14,5,1.20,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (19,22,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (19,1,4,1.00,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (19,4,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (19,1,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-10-11' WHERE id_ordre = 19;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-10-11',18.00,19);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-10-11', reste_a_payer, 'solde', 'especes', NULL, id_ordre FROM v_situation_facture WHERE id_ordre = 19 AND reste_a_payer > 0;

-- Ordre 20
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-10-14',223000,'Embrayage qui patine',11,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (20,13,3,6.00,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (20,18,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (20,1,5,1.20,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (20,4,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (20,1,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-10-17' WHERE id_ordre = 20;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-10-17',18.00,20);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-10-17', reste_a_payer, 'solde', 'orange_money', 'OR51309941', id_ordre FROM v_situation_facture WHERE id_ordre = 20 AND reste_a_payer > 0;

-- Ordre 21
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-10-16',190000,'Révision périodique',15,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (21,2,4,3.00,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (21,4,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (21,1,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (21,3,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (21,23,4,0) ON DUPLICATE KEY UPDATE quantite = quantite + 4;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-10-17' WHERE id_ordre = 21;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-10-17',18.00,21);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-10-17', reste_a_payer, 'solde', 'especes', NULL, id_ordre FROM v_situation_facture WHERE id_ordre = 21 AND reste_a_payer > 0;

-- Ordre 22
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-10-16',116000,'Climatisation ne refroidit plus',19,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (22,14,5,1.20,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (22,22,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (22,1,5,1.00,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (22,1,6,0.50,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (22,4,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (22,1,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-10-19' WHERE id_ordre = 22;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-10-19',18.00,22);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-10-19', reste_a_payer, 'solde', 'especes', NULL, id_ordre FROM v_situation_facture WHERE id_ordre = 22 AND reste_a_payer > 0;

-- Ordre 23
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-10-17',187000,'Embrayage qui patine',16,1);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (23,13,4,7.50,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (23,13,6,3.75,0);
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-10-19' WHERE id_ordre = 23;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-10-19',18.00,23);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-10-19', reste_a_payer, 'solde', 'especes', NULL, id_ordre FROM v_situation_facture WHERE id_ordre = 23 AND reste_a_payer > 0;

-- Ordre 24
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-10-21',119000,'Jeu dans la direction',19,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (24,12,5,2.25,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (24,12,6,1.12,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (24,17,2,0) ON DUPLICATE KEY UPDATE quantite = quantite + 2;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-10-21' WHERE id_ordre = 24;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-10-21',18.00,24);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-10-21', reste_a_payer, 'solde', 'especes', NULL, id_ordre FROM v_situation_facture WHERE id_ordre = 24 AND reste_a_payer > 0;

-- Ordre 25
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-10-23',73000,'Voyant moteur allumé',13,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (25,16,4,0.80,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (25,1,3,1.00,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (25,4,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (25,1,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-10-24' WHERE id_ordre = 25;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-10-24',18.00,25);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-10-24', reste_a_payer, 'solde', 'virement', 'VI90068835', id_ordre FROM v_situation_facture WHERE id_ordre = 25 AND reste_a_payer > 0;

-- Ordre 26
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-10-26',150000,'Ne démarre plus le matin',1,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (26,9,5,0.40,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (26,13,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-10-27' WHERE id_ordre = 26;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-10-27',18.00,26);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-10-27', reste_a_payer, 'solde', 'orange_money', 'OR77695536', id_ordre FROM v_situation_facture WHERE id_ordre = 26 AND reste_a_payer > 0;

-- Ordre 27
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-10-28',216000,'Révision périodique',20,1);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (27,2,5,4.50,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (27,4,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (27,1,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (27,3,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (27,23,4,0) ON DUPLICATE KEY UPDATE quantite = quantite + 4;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-10-29' WHERE id_ordre = 27;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-10-29',18.00,27);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-10-29', reste_a_payer, 'solde', 'especes', NULL, id_ordre FROM v_situation_facture WHERE id_ordre = 27 AND reste_a_payer > 0;

-- Ordre 28
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-10-31',83000,'Embrayage qui patine',5,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (28,13,5,6.00,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (28,13,6,3.00,0);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) VALUES ('2026-10-31',5000,'acompte','especes',NULL,28);
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-11-03' WHERE id_ordre = 28;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-11-03',18.00,28);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-11-03', reste_a_payer, 'solde', 'wave', 'WA10444841', id_ordre FROM v_situation_facture WHERE id_ordre = 28 AND reste_a_payer > 0;

-- Ordre 29
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-11-01',77000,'Voyant moteur allumé',13,1);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (29,16,4,1.20,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (29,1,3,1.00,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (29,4,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (29,1,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) VALUES ('2026-11-01',10000,'acompte','especes',NULL,29);
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-11-04' WHERE id_ordre = 29;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-11-04',18.00,29);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-11-04', reste_a_payer, 'solde', 'cheque', NULL, id_ordre FROM v_situation_facture WHERE id_ordre = 29 AND reste_a_payer > 0;

-- Ordre 30
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-11-01',197000,'Révision périodique',16,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (30,2,5,4.50,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (30,4,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (30,1,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (30,3,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (30,23,4,0) ON DUPLICATE KEY UPDATE quantite = quantite + 4;
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) VALUES ('2026-11-01',5000,'acompte','especes',NULL,30);
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-11-03' WHERE id_ordre = 30;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-11-03',18.00,30);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-11-03', reste_a_payer, 'solde', 'wave', 'WA97447461', id_ordre FROM v_situation_facture WHERE id_ordre = 30 AND reste_a_payer > 0;

-- Ordre 31
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-11-02',216000,'Voyant moteur allumé',9,2);
UPDATE ordre_reparation SET statut_ordre = 'annule' WHERE id_ordre = 31;

-- Ordre 32
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-11-02',80000,'Voyant batterie allumé',13,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (32,10,4,2.40,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (32,15,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-11-05' WHERE id_ordre = 32;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-11-05',18.00,32);

-- Ordre 33
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-11-03',105000,'Surchauffe moteur, fumée blanche',14,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (33,7,3,9.60,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (33,7,6,4.80,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (33,12,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (33,21,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (33,1,5,0.80,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (33,4,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-11-05' WHERE id_ordre = 33;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-11-05',18.00,33);

-- Ordre 34
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-11-03',133000,'Courroie de distribution à remplacer',18,1);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (34,6,4,6.00,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (34,10,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (34,1,5,1.00,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (34,4,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-11-03' WHERE id_ordre = 34;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-11-03',18.00,34);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-11-03', reste_a_payer, 'solde', 'virement', 'VI59014774', id_ordre FROM v_situation_facture WHERE id_ordre = 34 AND reste_a_payer > 0;

-- Ordre 35
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-11-06',187000,'Bruit au freinage',3,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (35,3,5,1.80,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (35,7,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (35,1,5,1.00,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (35,1,6,0.50,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (35,4,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-11-08' WHERE id_ordre = 35;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-11-08',18.00,35);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-11-08', ROUND(reste_a_payer/2,0), 'partiel', 'especes', NULL, id_ordre FROM v_situation_facture WHERE id_ordre = 35 AND reste_a_payer > 1;

-- Ordre 36
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-11-06',156000,'Bruit au freinage',8,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (36,3,3,1.20,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (36,7,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-11-08' WHERE id_ordre = 36;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-11-08',18.00,36);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-11-08', reste_a_payer, 'solde', 'wave', 'WA59958791', id_ordre FROM v_situation_facture WHERE id_ordre = 36 AND reste_a_payer > 0;

-- Ordre 37
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-11-07',165000,'Vidange',8,1);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (37,1,4,1.20,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (37,4,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-11-07' WHERE id_ordre = 37;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-11-07',18.00,37);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-11-07', reste_a_payer, 'solde', 'cheque', NULL, id_ordre FROM v_situation_facture WHERE id_ordre = 37 AND reste_a_payer > 0;

-- Ordre 38
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-11-09',229000,'Courroie de distribution à remplacer',9,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (38,6,4,6.00,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (38,6,6,3.00,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (38,10,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-11-12' WHERE id_ordre = 38;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-11-12',18.00,38);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-11-12', ROUND(reste_a_payer/2,0), 'partiel', 'especes', NULL, id_ordre FROM v_situation_facture WHERE id_ordre = 38 AND reste_a_payer > 1;

-- Ordre 39
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-11-10',118000,'Voyant batterie allumé',14,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (39,10,3,1.60,0);
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-11-11' WHERE id_ordre = 39;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-11-11',18.00,39);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-11-11', reste_a_payer, 'solde', 'virement', 'VI48414230', id_ordre FROM v_situation_facture WHERE id_ordre = 39 AND reste_a_payer > 0;

-- Ordre 40
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-11-12',94000,'Embrayage qui patine',5,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (40,13,4,5.00,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (40,13,6,2.50,0);
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-11-14' WHERE id_ordre = 40;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-11-14',18.00,40);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-11-14', reste_a_payer, 'solde', 'wave', 'WA98046202', id_ordre FROM v_situation_facture WHERE id_ordre = 40 AND reste_a_payer > 0;

-- Ordre 41
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-11-17',90000,'Révision périodique',13,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (41,2,3,3.00,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (41,2,6,1.50,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (41,4,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (41,3,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (41,23,4,0) ON DUPLICATE KEY UPDATE quantite = quantite + 4;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-11-20' WHERE id_ordre = 41;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-11-20',18.00,41);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-11-20', reste_a_payer, 'solde', 'orange_money', 'OR39531289', id_ordre FROM v_situation_facture WHERE id_ordre = 41 AND reste_a_payer > 0;

-- Ordre 42
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-11-17',98000,'Ralenti instable',13,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (42,8,4,2.00,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (42,1,3,1.00,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (42,4,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-11-18' WHERE id_ordre = 42;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-11-18',18.00,42);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-11-18', reste_a_payer, 'solde', 'especes', NULL, id_ordre FROM v_situation_facture WHERE id_ordre = 42 AND reste_a_payer > 0;

-- Ordre 43
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-11-19',158000,'Freins qui vibrent',2,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (43,4,4,3.00,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (43,9,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (43,8,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) VALUES ('2026-11-19',10000,'acompte','especes',NULL,43);
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-11-21' WHERE id_ordre = 43;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-11-21',18.00,43);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-11-21', reste_a_payer, 'solde', 'especes', NULL, id_ordre FROM v_situation_facture WHERE id_ordre = 43 AND reste_a_payer > 0;

-- Ordre 44
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-11-19',198000,'Freins qui vibrent',3,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (44,4,4,3.00,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (44,8,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-11-21' WHERE id_ordre = 44;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-11-21',18.00,44);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-11-21', ROUND(reste_a_payer/2,0), 'partiel', 'cheque', NULL, id_ordre FROM v_situation_facture WHERE id_ordre = 44 AND reste_a_payer > 1;

-- Ordre 45
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-11-21',88000,'Surchauffe moteur, fumée blanche',4,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (45,7,5,9.60,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (45,12,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (45,21,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) VALUES ('2026-11-21',10000,'acompte','especes',NULL,45);
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-11-24' WHERE id_ordre = 45;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-11-24',18.00,45);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-11-24', ROUND(reste_a_payer/2,0), 'partiel', 'especes', NULL, id_ordre FROM v_situation_facture WHERE id_ordre = 45 AND reste_a_payer > 1;

-- Ordre 46
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-11-28',139000,'Révision périodique',18,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (46,2,5,2.40,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (46,3,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-12-01' WHERE id_ordre = 46;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-12-01',18.00,46);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-12-01', reste_a_payer, 'solde', 'especes', NULL, id_ordre FROM v_situation_facture WHERE id_ordre = 46 AND reste_a_payer > 0;

-- Ordre 47
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-12-01',219000,'Ralenti instable',20,1);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (47,8,3,2.00,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (47,16,5,1.50,0);
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-12-01' WHERE id_ordre = 47;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-12-01',18.00,47);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-12-01', reste_a_payer, 'solde', 'especes', NULL, id_ordre FROM v_situation_facture WHERE id_ordre = 47 AND reste_a_payer > 0;

-- Ordre 48
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-12-02',129000,'Train avant bruyant',12,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (48,11,3,3.75,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (48,11,6,1.88,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (48,1,4,1.00,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (48,1,6,0.50,0);
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-12-03' WHERE id_ordre = 48;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-12-03',18.00,48);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-12-03', reste_a_payer, 'solde', 'wave', 'WA80635798', id_ordre FROM v_situation_facture WHERE id_ordre = 48 AND reste_a_payer > 0;

-- Ordre 49
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-12-04',94000,'Révision périodique',4,1);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (49,2,3,3.00,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (49,2,6,1.50,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (49,3,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-12-07' WHERE id_ordre = 49;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-12-07',18.00,49);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-12-07', reste_a_payer, 'solde', 'especes', NULL, id_ordre FROM v_situation_facture WHERE id_ordre = 49 AND reste_a_payer > 0;

-- Ordre 50
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-12-04',210000,'Ne démarre plus le matin',16,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (50,9,5,0.50,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (50,13,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (50,16,3,1.20,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (50,16,6,0.60,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (50,1,5,1.00,0);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) VALUES ('2026-12-04',10000,'acompte','especes',NULL,50);
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-12-05' WHERE id_ordre = 50;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-12-05',18.00,50);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-12-05', reste_a_payer, 'solde', 'wave', 'WA36029282', id_ordre FROM v_situation_facture WHERE id_ordre = 50 AND reste_a_payer > 0;

-- Ordre 51
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-12-06',100000,'Révision périodique',5,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (51,2,3,3.00,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (51,3,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-12-07' WHERE id_ordre = 51;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-12-07',18.00,51);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-12-07', reste_a_payer, 'solde', 'especes', NULL, id_ordre FROM v_situation_facture WHERE id_ordre = 51 AND reste_a_payer > 0;

-- Ordre 52
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-12-06',101000,'Révision périodique',10,1);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (52,2,4,3.00,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (52,2,6,1.50,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (52,3,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) VALUES ('2026-12-06',5000,'acompte','especes',NULL,52);
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-12-09' WHERE id_ordre = 52;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-12-09',18.00,52);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-12-09', reste_a_payer, 'solde', 'especes', NULL, id_ordre FROM v_situation_facture WHERE id_ordre = 52 AND reste_a_payer > 0;

-- Ordre 53
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-12-09',234000,'Ne démarre plus le matin',9,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (53,9,3,0.40,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (53,13,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-12-10' WHERE id_ordre = 53;
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL,'2026-12-10',18.00,53);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) SELECT '2026-12-10', reste_a_payer, 'solde', 'virement', 'VI80437138', id_ordre FROM v_situation_facture WHERE id_ordre = 53 AND reste_a_payer > 0;

-- Ordre 54
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-12-12',80000,'Vidange',17,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (54,1,4,1.20,0);
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-12-12' WHERE id_ordre = 54;

-- Ordre 55
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-12-13',103000,'Embrayage qui patine',5,1);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (55,13,5,4.00,0);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) VALUES ('2026-12-13',10000,'acompte','especes',NULL,55);
UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = '2026-12-15' WHERE id_ordre = 55;

-- Ordre 56
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-12-16',95000,'Courroie de distribution à remplacer',17,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (56,6,4,4.00,0);

-- Ordre 57
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-12-17',242000,'Voyant batterie allumé',9,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (57,10,5,2.00,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (57,16,4,0.80,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (57,16,6,0.40,0);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) VALUES ('2026-12-17',5000,'acompte','especes',NULL,57);

-- Ordre 58
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-12-18',209000,'Surchauffe moteur, fumée blanche',6,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (58,7,4,8.00,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (58,21,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;

-- Ordre 59
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-12-18',172000,'Voyant batterie allumé',8,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (59,10,3,1.60,0);
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) VALUES ('2026-12-18',10000,'acompte','especes',NULL,59);

-- Ordre 60
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-12-19',99000,'Climatisation ne refroidit plus',7,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (60,14,4,1.00,0);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (60,14,6,0.50,0);
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (60,22,1,0) ON DUPLICATE KEY UPDATE quantite = quantite + 1;

-- Ordre 61
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-12-19',186000,'Train avant bruyant',8,2);
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (61,11,4,2.50,0);

-- Ordre 62
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES ('2026-12-20',110000,'Embrayage qui patine',13,1);
