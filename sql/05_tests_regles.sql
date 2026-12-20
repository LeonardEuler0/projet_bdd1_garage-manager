-- =====================================================================
-- Tests des règles de gestion : chaque instruction ci-dessous DOIT être
-- refusée par la base (erreur attendue). À exécuter une par une dans
-- phpMyAdmin (onglet SQL), après avoir chargé les données.
-- =====================================================================
SET NAMES utf8mb4;
USE garage;

-- R2 : immatriculation unique (doublon)
INSERT INTO vehicule (immatriculation, id_modele, id_client) VALUES ('DK-4521-AB', 1, 1);

-- R4 : kilométrage inférieur à un ordre précédent du même véhicule
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES (CURRENT_DATE, 0, 'Test R4', 1, 2);

-- R5 : modifier un ordre facturé
UPDATE ordre_reparation SET motif = 'Modif interdite' WHERE statut_ordre = 'facture' LIMIT 1;

-- R6 : prestation déclarée par un employé qui n'est ni mécanicien ni apprenti (id 1 = gérant)
INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique)
SELECT id_ordre, 1, 1, 1, 0 FROM ordre_reparation WHERE statut_ordre = 'en_cours' LIMIT 1;

-- R8 : utiliser plus de pièces qu'il n'y en a en stock
INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire)
SELECT id_ordre, 1, 9999, 0 FROM ordre_reparation WHERE statut_ordre = 'en_cours' LIMIT 1;

-- R8 : stock négatif (contrainte CHECK)
UPDATE piece SET quantite_stock = -1 WHERE id_piece = 1;

-- R11 : terminer un ordre sans prestation
INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES (CURRENT_DATE, 999999, 'Test R11', 2, 2);
UPDATE ordre_reparation SET statut_ordre = 'termine' WHERE motif = 'Test R11';

-- R12 : deuxième facture pour un même ordre
INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre)
SELECT NULL, CURRENT_DATE, 18, id_ordre FROM facture LIMIT 1;

-- R12 : modifier une facture émise
UPDATE facture SET montant_ht = 1 WHERE id_facture = 1;

-- R13 : solde avant facture
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, id_ordre)
SELECT CURRENT_DATE, 1000, 'solde', 'especes', id_ordre FROM ordre_reparation WHERE statut_ordre = 'en_cours' LIMIT 1;

-- R14 : paiement qui dépasse le total TTC
INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, id_ordre)
SELECT CURRENT_DATE, reste_a_payer + 1, 'solde', 'especes', id_ordre FROM v_situation_facture LIMIT 1;

-- Réception : quantité reçue supérieure à la quantité commandée
UPDATE contenir SET quantite_recue = quantite_commandee + 1 WHERE id_achat = 6 LIMIT 1;

-- Nettoyage de l'ordre de test R11 (celui-ci doit réussir)
DELETE FROM ordre_reparation WHERE motif = 'Test R11';
