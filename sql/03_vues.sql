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
