-- Europa-Park - Module 162 - jeu d'essai FICTIF
-- Les personnes, adresses, prix, horaires, logements et réservations ci-dessous sont inventés pour la démonstration.
-- La carte 2026 ne donne ni employés, ni billets, ni séances, ni logements : ce jeu d'essai les ajoute pour que
-- chaque cardinalité minimale du MCD soit respectée (vérification : EuropaPark_controles.sql).
-- À exécuter après EuropaPark_donnees_carte.sql. Réexécutable : il efface d'abord son propre contenu.
-- Tous les enregistrements passent par les déclencheurs du MPD.

SET NAMES utf8mb4;
USE europapark;

-- 1. Effacement du jeu d'essai précédent (les données de la carte sont conservées)
SET @ancien_safe_updates = @@SQL_SAFE_UPDATES;
SET SQL_SAFE_UPDATES = 0;
DELETE FROM occuper;
DELETE FROM sejour;
DELETE FROM tarifer;
DELETE FROM logement;
DELETE FROM type_logement;
DELETE FROM debloquer;
DELETE FROM collecte;
DELETE FROM membre_junior;
DELETE FROM goodie;
DELETE FROM location;
DELETE FROM materiel;
DELETE FROM visite;
DELETE FROM billet;
DELETE FROM type_billet;
DELETE FROM employe;                          -- supprime aussi parler et affecter (ON DELETE CASCADE)
DELETE FROM job;
DELETE FROM seance;
DELETE FROM proposer WHERE id_plat >= 100;
DELETE FROM plat WHERE id_plat >= 100;
DELETE FROM lieu WHERE id_lieu >= 1000;       -- supprime aussi infrastructure et ouvrir
DELETE FROM visiteur;
DELETE FROM localite;
SET SQL_SAFE_UPDATES = @ancien_safe_updates;

START TRANSACTION;

-- 2. Localités
INSERT INTO localite (id_localite, code_postal, nom_localite, id_pays) VALUES
  (1, '77977', 'Rust', (SELECT id_pays FROM pays WHERE code_iso_pays = 'DE')),
  (2, '1003', 'Lausanne', (SELECT id_pays FROM pays WHERE code_iso_pays = 'CH')),
  (3, '67000', 'Strasbourg', (SELECT id_pays FROM pays WHERE code_iso_pays = 'FR'));

-- 3. Personnel : chaque employé parle l'allemand (saisi en premier) et au moins une autre langue
INSERT INTO employe (id_employe, matricule, nom_employe, prenom_employe, date_naissance_employe, email_employe,
                     telephone_employe, adresse_employe, date_embauche, date_fin_contrat, id_pays_nationalite, id_localite) VALUES
  (1, 'EP-000101', 'Müller', 'Lena', '1998-04-17', 'lena.mueller@example.com', NULL, 'Hauptstrasse 12', '2024-03-01', NULL,
      (SELECT id_pays FROM pays WHERE code_iso_pays = 'DE'), 1),
  (2, 'EP-000102', 'Bianchi', 'Luca', '1995-09-03', 'luca.bianchi@example.com', NULL, 'Karl-Friedrich-Strasse 8', '2023-04-15', NULL,
      (SELECT id_pays FROM pays WHERE code_iso_pays = 'IT'), 1),
  (3, 'EP-000103', 'Martin', 'Camille', '2001-02-11', 'camille.martin@example.com', NULL, 'Rue des Vosges 5', '2025-06-01', '2027-01-10',
      (SELECT id_pays FROM pays WHERE code_iso_pays = 'FR'), 3),
  (4, 'EP-000104', 'Weber', 'Jonas', '1992-12-01', 'jonas.weber@example.com', NULL, 'Lindenweg 3', '2022-02-01', NULL,
      (SELECT id_pays FROM pays WHERE code_iso_pays = 'DE'), 1);

INSERT INTO parler (id_employe, id_langue, niveau_langue) VALUES
  (1, (SELECT id_langue FROM langue WHERE code_langue = 'DE'), 'Natif'),
  (2, (SELECT id_langue FROM langue WHERE code_langue = 'DE'), 'C1'),
  (3, (SELECT id_langue FROM langue WHERE code_langue = 'DE'), 'B2'),
  (4, (SELECT id_langue FROM langue WHERE code_langue = 'DE'), 'Natif');
INSERT INTO parler (id_employe, id_langue, niveau_langue) VALUES
  (1, (SELECT id_langue FROM langue WHERE code_langue = 'FR'), 'B2'),
  (2, (SELECT id_langue FROM langue WHERE code_langue = 'IT'), 'Natif'),
  (2, (SELECT id_langue FROM langue WHERE code_langue = 'EN'), 'B2'),
  (3, (SELECT id_langue FROM langue WHERE code_langue = 'FR'), 'Natif'),
  (4, (SELECT id_langue FROM langue WHERE code_langue = 'EN'), 'C1');

INSERT INTO job (id_job, intitule_job, salaire_horaire) VALUES
  (1, 'Opérateur d''attraction', 16.50),
  (2, 'Serveur', 15.20),
  (3, 'Réceptionniste', 17.00),
  (4, 'Agent de location', 15.50);

-- 4. Infrastructures d'hébergement et WC (types du cahier des charges sans lieu nommé sur la carte)
INSERT INTO lieu (id_lieu, numero_carte, nom_lieu, wifi_lieu, reserve_residents, points_junior, id_quartier, id_hebergement) VALUES
  (1001, NULL, 'Réception – Krønasår', TRUE, TRUE, NULL, NULL, (SELECT id_hebergement FROM hebergement WHERE nom_hebergement = 'Krønasår')),
  (1002, NULL, 'Réception – Bell Rock', TRUE, TRUE, NULL, NULL, (SELECT id_hebergement FROM hebergement WHERE nom_hebergement = 'Bell Rock')),
  (1003, NULL, 'Réception – Colosseo', TRUE, TRUE, NULL, NULL, (SELECT id_hebergement FROM hebergement WHERE nom_hebergement = 'Colosseo')),
  (1004, NULL, 'Réception – Santa Isabel', TRUE, TRUE, NULL, NULL, (SELECT id_hebergement FROM hebergement WHERE nom_hebergement = 'Santa Isabel')),
  (1005, NULL, 'Réception – Castillo Alcazar', TRUE, TRUE, NULL, NULL, (SELECT id_hebergement FROM hebergement WHERE nom_hebergement = 'Castillo Alcazar')),
  (1006, NULL, 'Réception – El Andaluz', TRUE, TRUE, NULL, NULL, (SELECT id_hebergement FROM hebergement WHERE nom_hebergement = 'El Andaluz')),
  (1007, NULL, 'Réception – Silver Lake City', TRUE, TRUE, NULL, NULL, (SELECT id_hebergement FROM hebergement WHERE nom_hebergement = 'Silver Lake City')),
  (1008, NULL, 'Piscine – Bell Rock', FALSE, TRUE, NULL, NULL, (SELECT id_hebergement FROM hebergement WHERE nom_hebergement = 'Bell Rock')),
  (1009, NULL, 'Spa – Bell Rock', FALSE, TRUE, NULL, NULL, (SELECT id_hebergement FROM hebergement WHERE nom_hebergement = 'Bell Rock')),
  (1010, NULL, 'Sauna – Colosseo', FALSE, TRUE, NULL, NULL, (SELECT id_hebergement FROM hebergement WHERE nom_hebergement = 'Colosseo')),
  (1011, NULL, 'Fitness – Colosseo', TRUE, TRUE, NULL, NULL, (SELECT id_hebergement FROM hebergement WHERE nom_hebergement = 'Colosseo')),
  (1012, NULL, 'WC – Haupteingang', FALSE, FALSE, NULL, (SELECT id_quartier FROM quartier WHERE code_quartier = 'EP'), NULL);

INSERT INTO infrastructure (id_lieu, capacite_accueil, id_type_infrastructure)
SELECT l.id_lieu, NULL, t.id_type_infrastructure
FROM lieu l
JOIN type_infrastructure t ON t.libelle_type_infrastructure =
     CASE WHEN l.nom_lieu LIKE 'Réception%' THEN 'Réception'
          WHEN l.nom_lieu LIKE 'Piscine%' THEN 'Piscine'
          WHEN l.nom_lieu LIKE 'Spa%' THEN 'Spa'
          WHEN l.nom_lieu LIKE 'Sauna%' THEN 'Sauna'
          WHEN l.nom_lieu LIKE 'Fitness%' THEN 'Fitness'
          WHEN l.nom_lieu LIKE 'WC%' THEN 'WC' END
WHERE l.id_lieu BETWEEN 1001 AND 1012;

INSERT INTO ouvrir (id_lieu, id_periode)
SELECT l.id_lieu, p.id_periode FROM lieu l, periode p
WHERE l.id_lieu BETWEEN 1001 AND 1012 AND p.libelle_periode = 'HALLOWinter 2026';

-- 5. Affectations : Jonas Weber est polyvalent (deux jobs pendant la même période)
INSERT INTO affecter (id_employe, id_job, id_periode, id_lieu, taux_activite) VALUES
  (1, 1, (SELECT id_periode FROM periode WHERE libelle_periode = 'HALLOWinter 2026'), (SELECT id_lieu FROM v_lieu_carte WHERE code_carte = 'FR 70'), 100),
  (2, 2, (SELECT id_periode FROM periode WHERE libelle_periode = 'HALLOWinter 2026'), (SELECT id_lieu FROM v_lieu_carte WHERE code_carte = 'IT 31'), 100),
  (3, 3, (SELECT id_periode FROM periode WHERE libelle_periode = 'HALLOWinter 2026'), 1002, 80),
  (4, 4, (SELECT id_periode FROM periode WHERE libelle_periode = 'HALLOWinter 2026'),
         (SELECT id_lieu FROM lieu WHERE nom_lieu = 'Point de location – Haupteingang'), 50),
  (4, 1, (SELECT id_periode FROM periode WHERE libelle_periode = 'HALLOWinter 2026'), (SELECT id_lieu FROM v_lieu_carte WHERE code_carte = 'RU 40'), 50);

-- 6. Restauration : chaque point de restauration vend au moins une boisson (prix fictif)
INSERT INTO plat (id_plat, nom_plat, categorie_plat, id_quartier_typique) VALUES
  (101, 'Boisson fraîche', 'Boisson', NULL);
INSERT INTO proposer (id_restauration, id_plat, prix_plat)
SELECT id_lieu, 101, 3.50 FROM restauration;

-- 7. Séances des spectacles de la carte (horaires fictifs)
INSERT INTO seance (id_seance, date_heure_seance, id_spectacle) VALUES
  (1, '2026-12-12 14:00:00', (SELECT id_spectacle FROM spectacle WHERE titre_spectacle = 'Zorro')),
  (2, '2026-12-12 17:00:00', (SELECT id_spectacle FROM spectacle WHERE titre_spectacle = 'Zorro')),
  (3, '2026-12-12 11:00:00', (SELECT id_spectacle FROM spectacle WHERE titre_spectacle LIKE 'Dino Mates 4D%')),
  (4, '2026-12-12 17:30:00', (SELECT id_spectacle FROM spectacle WHERE titre_spectacle = 'Ed''s Halloween Parade')),
  (5, '2026-12-12 18:30:00', (SELECT id_spectacle FROM spectacle WHERE titre_spectacle = 'Wiener Wasser Walzer'));

-- 8. Une famille de visiteurs, ses billets et ses visites
INSERT INTO visiteur (id_visiteur, nom_visiteur, prenom_visiteur, date_naissance_visiteur, email_visiteur,
                      telephone_visiteur, adresse_visiteur, id_localite) VALUES
  (1, 'Dupont', 'Sophie', '1985-03-14', 'sophie.dupont@example.com', NULL, 'Rue du Lac 4', 2),
  (2, 'Dupont', 'Marc', '1983-07-22', NULL, NULL, 'Rue du Lac 4', 2),
  (3, 'Dupont', 'Léo', '2016-05-10', NULL, NULL, 'Rue du Lac 4', 2);

INSERT INTO type_billet (id_type_billet, libelle_type_billet, nb_jours_validite, tarif_billet) VALUES
  (1, 'Adulte 1 jour', 1, 62.00),
  (2, 'Enfant 1 jour', 1, 53.00);

INSERT INTO billet (id_billet, code_barres, date_achat, date_debut_validite, prix_paye, id_visiteur, id_type_billet) VALUES
  (1, 'EP2026000000001', '2026-11-20', '2026-12-12', 62.00, 1, 1),
  (2, 'EP2026000000002', '2026-11-20', '2026-12-12', 62.00, 2, 1),
  (3, 'EP2026000000003', '2026-11-20', '2026-12-12', 53.00, 3, 2);

INSERT INTO visite (id_visite, date_heure_entree, date_heure_sortie, id_billet) VALUES
  (1, '2026-12-12 10:05:00', '2026-12-12 18:40:00', 1),
  (2, '2026-12-12 10:05:00', '2026-12-12 18:40:00', 2),
  (3, '2026-12-12 10:05:00', '2026-12-12 18:40:00', 3);

-- 9. Location d'une poussette à l'entrée du parc (tarifs fictifs)
UPDATE type_materiel SET tarif_journalier = 6.00, montant_caution = 20.00 WHERE libelle_type_materiel = 'Poussette';
UPDATE type_materiel SET tarif_journalier = 0.00, montant_caution = 50.00 WHERE libelle_type_materiel = 'Chaise roulante';

INSERT INTO materiel (id_materiel, numero_inventaire, etat_materiel, id_type_materiel) VALUES
  (1, 'POU-0001', 'Disponible', (SELECT id_type_materiel FROM type_materiel WHERE libelle_type_materiel = 'Poussette')),
  (2, 'POU-0002', 'Disponible', (SELECT id_type_materiel FROM type_materiel WHERE libelle_type_materiel = 'Poussette')),
  (3, 'CHR-0001', 'Disponible', (SELECT id_type_materiel FROM type_materiel WHERE libelle_type_materiel = 'Chaise roulante'));

INSERT INTO location (id_location, date_heure_debut_location, date_heure_retour, montant_facture, id_visiteur, id_materiel, id_point_location) VALUES
  (1, '2026-12-12 10:10:00', '2026-12-12 17:45:00', 6.00, 1, 1,
      (SELECT id_lieu FROM lieu WHERE nom_lieu = 'Point de location – Haupteingang'));

-- 10. Junior Club : Léo (10 ans) collecte 3 points et débloque un badge
INSERT INTO membre_junior (id_membre, numero_carte_junior, date_inscription_junior, id_visiteur, id_responsable) VALUES
  (1, 'JC-000001', '2026-12-12', 3, 1);

INSERT INTO collecte (id_collecte, date_heure_collecte, points_gagnes, id_membre, id_lieu) VALUES
  (1, '2026-12-12 11:00:00', 1, 1, (SELECT id_lieu FROM v_lieu_carte WHERE code_carte = 'FR 10')),
  (2, '2026-12-12 12:00:00', 1, 1, (SELECT id_lieu FROM v_lieu_carte WHERE code_carte = 'DE 20')),
  (3, '2026-12-12 13:00:00', 1, 1, (SELECT id_lieu FROM v_lieu_carte WHERE code_carte = 'GMW 40'));

INSERT INTO goodie (id_goodie, nom_goodie, points_requis, stock_goodie) VALUES
  (1, 'Badge Ed', 2, 100),
  (2, 'Peluche Ed', 10, 50);

INSERT INTO debloquer (id_membre, id_goodie, date_deblocage, points_debites) VALUES
  (1, 1, '2026-12-12 16:00:00', 2);

-- 11. Logements, tarifs et séjours (prix fictifs)
INSERT INTO type_logement (id_type_logement, libelle_type_logement, capacite_logement) VALUES
  (1, 'Chambre double', 2),
  (2, 'Chambre familiale', 4),
  (3, 'Suite', 4),
  (4, 'Tipi', 5),
  (5, 'Emplacement caravane', 6),
  (6, 'Emplacement tente', 4);

INSERT INTO logement (id_logement, numero_logement, etage, id_hebergement, id_type_logement) VALUES
  (1, '101', 1, (SELECT id_hebergement FROM hebergement WHERE nom_hebergement = 'Krønasår'), 1),
  (2, '102', 1, (SELECT id_hebergement FROM hebergement WHERE nom_hebergement = 'Krønasår'), 2),
  (3, '101', 1, (SELECT id_hebergement FROM hebergement WHERE nom_hebergement = 'Bell Rock'), 1),
  (4, '102', 1, (SELECT id_hebergement FROM hebergement WHERE nom_hebergement = 'Bell Rock'), 2),
  (5, '101', 1, (SELECT id_hebergement FROM hebergement WHERE nom_hebergement = 'Colosseo'), 1),
  (6, '102', 1, (SELECT id_hebergement FROM hebergement WHERE nom_hebergement = 'Colosseo'), 2),
  (7, '101', 1, (SELECT id_hebergement FROM hebergement WHERE nom_hebergement = 'Santa Isabel'), 1),
  (8, '102', 1, (SELECT id_hebergement FROM hebergement WHERE nom_hebergement = 'Santa Isabel'), 2),
  (9, '101', 1, (SELECT id_hebergement FROM hebergement WHERE nom_hebergement = 'Castillo Alcazar'), 1),
  (10, '102', 1, (SELECT id_hebergement FROM hebergement WHERE nom_hebergement = 'Castillo Alcazar'), 2),
  (11, '101', 1, (SELECT id_hebergement FROM hebergement WHERE nom_hebergement = 'El Andaluz'), 1),
  (12, '102', 1, (SELECT id_hebergement FROM hebergement WHERE nom_hebergement = 'El Andaluz'), 2),
  (13, '501', 5, (SELECT id_hebergement FROM hebergement WHERE nom_hebergement = 'Colosseo'), 3),
  (14, 'T01', NULL, (SELECT id_hebergement FROM hebergement WHERE nom_hebergement = 'Silver Lake City'), 4),
  (15, 'C01', NULL, (SELECT id_hebergement FROM hebergement WHERE nom_hebergement = 'Silver Lake City'), 5),
  (16, 'E01', NULL, (SELECT id_hebergement FROM hebergement WHERE nom_hebergement = 'Silver Lake City'), 6);

INSERT INTO tarifer (id_hebergement, id_type_logement, prix_nuit)
SELECT h.id_hebergement, t.id_type_logement, x.prix
FROM (SELECT 'Krønasår' AS hebergement, 'Chambre double' AS type_logement, 260.00 AS prix
      UNION ALL SELECT 'Krønasår', 'Chambre familiale', 340.00
      UNION ALL SELECT 'Bell Rock', 'Chambre double', 250.00
      UNION ALL SELECT 'Bell Rock', 'Chambre familiale', 330.00
      UNION ALL SELECT 'Colosseo', 'Chambre double', 240.00
      UNION ALL SELECT 'Colosseo', 'Chambre familiale', 320.00
      UNION ALL SELECT 'Colosseo', 'Suite', 450.00
      UNION ALL SELECT 'Santa Isabel', 'Chambre double', 245.00
      UNION ALL SELECT 'Santa Isabel', 'Chambre familiale', 325.00
      UNION ALL SELECT 'Castillo Alcazar', 'Chambre double', 210.00
      UNION ALL SELECT 'Castillo Alcazar', 'Chambre familiale', 290.00
      UNION ALL SELECT 'El Andaluz', 'Chambre double', 200.00
      UNION ALL SELECT 'El Andaluz', 'Chambre familiale', 280.00
      UNION ALL SELECT 'Silver Lake City', 'Tipi', 120.00
      UNION ALL SELECT 'Silver Lake City', 'Emplacement caravane', 45.00
      UNION ALL SELECT 'Silver Lake City', 'Emplacement tente', 35.00) x
JOIN hebergement h ON h.nom_hebergement = x.hebergement
JOIN type_logement t ON t.libelle_type_logement = x.type_logement;

INSERT INTO sejour (id_sejour, date_reservation, date_arrivee, date_depart, nb_adultes, nb_enfants, statut_sejour, id_visiteur) VALUES
  (1, '2026-10-02', '2026-12-11', '2026-12-13', 2, 1, 'Réservé', 1),
  (2, '2026-11-05', '2027-01-02', '2027-01-04', 1, 0, 'Réservé', 2);

INSERT INTO occuper (id_sejour, id_logement, prix_nuit_applique) VALUES
  (1, 4, 330.00),
  (2, 14, 120.00);

COMMIT;
