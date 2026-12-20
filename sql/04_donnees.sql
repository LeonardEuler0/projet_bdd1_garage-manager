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
