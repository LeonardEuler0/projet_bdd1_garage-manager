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
