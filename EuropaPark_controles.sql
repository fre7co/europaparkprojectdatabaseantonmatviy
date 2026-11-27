-- Europa-Park - Module 162 - contrôles de cohérence
-- Une ligne par règle : nombre d'anomalies dans les données. Résultat attendu : 0 partout
-- après EuropaPark_MPD.sql, EuropaPark_donnees_carte.sql et EuropaPark_jeu_essai.sql.
-- Le script ne modifie pas la base (table temporaire de session uniquement).
-- Les déclencheurs du MPD filtrent la création des lignes ; ce script détecte aussi une règle cassée
-- plus tard par une modification (UPDATE).

SET NAMES utf8mb4;
USE europapark;

SET @ancien_sql_notes = @@sql_notes;
SET sql_notes = 0;
DROP TEMPORARY TABLE IF EXISTS controle;
SET sql_notes = @ancien_sql_notes;
CREATE TEMPORARY TABLE controle AS
SELECT 1 AS ordre, 'CONTENIR (1,n)' AS regle, 'Quartier sans lieu' AS controle,
       (SELECT COUNT(*) FROM quartier q WHERE NOT EXISTS (SELECT 1 FROM lieu l WHERE l.id_quartier = q.id_quartier)) AS anomalies
UNION ALL SELECT 2, 'ABRITER (1,n)', 'Hébergement sans infrastructure',
       (SELECT COUNT(*) FROM hebergement h WHERE NOT EXISTS (SELECT 1 FROM lieu l WHERE l.id_hebergement = h.id_hebergement))
UNION ALL SELECT 3, 'OUVRIR (1,n)', 'Période sans lieu ouvert',
       (SELECT COUNT(*) FROM periode p WHERE NOT EXISTS (SELECT 1 FROM ouvrir o WHERE o.id_periode = p.id_periode))
UNION ALL SELECT 4, 'CLASSER_ATTRACTION (1,n)', 'Type d''attraction sans attraction',
       (SELECT COUNT(*) FROM type_attraction t WHERE NOT EXISTS (SELECT 1 FROM attraction a WHERE a.id_type_attraction = t.id_type_attraction))
UNION ALL SELECT 5, 'DESSERVIR (1,n)', 'Ligne de transport sans station',
       (SELECT COUNT(*) FROM ligne_transport t WHERE NOT EXISTS (SELECT 1 FROM attraction a WHERE a.id_ligne = t.id_ligne))
UNION ALL SELECT 6, 'CLASSER_INFRA (1,n)', 'Type d''infrastructure sans infrastructure',
       (SELECT COUNT(*) FROM type_infrastructure t WHERE NOT EXISTS (SELECT 1 FROM infrastructure i WHERE i.id_type_infrastructure = t.id_type_infrastructure))
UNION ALL SELECT 7, 'PRESENTER (1,n)', 'Spectacle sans séance',
       (SELECT COUNT(*) FROM spectacle s WHERE NOT EXISTS (SELECT 1 FROM seance x WHERE x.id_spectacle = s.id_spectacle))
UNION ALL SELECT 8, 'PROPOSER (1,n)', 'Point de restauration sans plat',
       (SELECT COUNT(*) FROM restauration r WHERE NOT EXISTS (SELECT 1 FROM proposer p WHERE p.id_restauration = r.id_lieu))
UNION ALL SELECT 9, 'PROPOSER (1,n)', 'Plat proposé nulle part',
       (SELECT COUNT(*) FROM plat p WHERE NOT EXISTS (SELECT 1 FROM proposer x WHERE x.id_plat = p.id_plat))
UNION ALL SELECT 10, 'PARLER (2,n) et RG01', 'Employé avec moins de 2 langues ou sans allemand',
       (SELECT COUNT(*) FROM v_employe_non_conforme)
UNION ALL SELECT 11, 'PARLER (1,n)', 'Langue parlée par aucun employé',
       (SELECT COUNT(*) FROM langue l WHERE NOT EXISTS (SELECT 1 FROM parler p WHERE p.id_langue = l.id_langue))
UNION ALL SELECT 12, 'AFFECTER (1,n)', 'Employé sans affectation',
       (SELECT COUNT(*) FROM employe e WHERE NOT EXISTS (SELECT 1 FROM affecter a WHERE a.id_employe = e.id_employe))
UNION ALL SELECT 13, 'AFFECTER (1,n)', 'Job sans affectation',
       (SELECT COUNT(*) FROM job j WHERE NOT EXISTS (SELECT 1 FROM affecter a WHERE a.id_job = j.id_job))
UNION ALL SELECT 14, 'AFFECTER (1,n)', 'Période sans affectation',
       (SELECT COUNT(*) FROM periode p WHERE NOT EXISTS (SELECT 1 FROM affecter a WHERE a.id_periode = p.id_periode))
UNION ALL SELECT 15, 'CORRESPONDRE (1,n)', 'Type de billet sans billet',
       (SELECT COUNT(*) FROM type_billet t WHERE NOT EXISTS (SELECT 1 FROM billet b WHERE b.id_type_billet = t.id_type_billet))
UNION ALL SELECT 16, 'CATEGORISER (1,n)', 'Type de matériel sans matériel',
       (SELECT COUNT(*) FROM type_materiel t WHERE NOT EXISTS (SELECT 1 FROM materiel m WHERE m.id_type_materiel = t.id_type_materiel))
UNION ALL SELECT 17, 'APPARTENIR (1,n)', 'Hébergement sans logement',
       (SELECT COUNT(*) FROM hebergement h WHERE NOT EXISTS (SELECT 1 FROM logement l WHERE l.id_hebergement = h.id_hebergement))
UNION ALL SELECT 18, 'TYPER_LOGEMENT (1,n)', 'Type de logement sans logement',
       (SELECT COUNT(*) FROM type_logement t WHERE NOT EXISTS (SELECT 1 FROM logement l WHERE l.id_type_logement = t.id_type_logement))
UNION ALL SELECT 19, 'TARIFER (1,n)', 'Type de logement sans tarif',
       (SELECT COUNT(*) FROM type_logement t WHERE NOT EXISTS (SELECT 1 FROM tarifer x WHERE x.id_type_logement = t.id_type_logement))
UNION ALL SELECT 20, 'TARIFER (1,n)', 'Hébergement sans tarif',
       (SELECT COUNT(*) FROM hebergement h WHERE NOT EXISTS (SELECT 1 FROM tarifer x WHERE x.id_hebergement = h.id_hebergement))
UNION ALL SELECT 21, 'OCCUPER (1,n)', 'Séjour sans logement',
       (SELECT COUNT(*) FROM sejour s WHERE NOT EXISTS (SELECT 1 FROM occuper o WHERE o.id_sejour = s.id_sejour))
UNION ALL SELECT 22, 'RG03', 'Quartier « Pays » sans pays, ou pays sur un autre type',
       (SELECT COUNT(*) FROM quartier WHERE (type_quartier = 'Pays') <> (id_pays IS NOT NULL))
UNION ALL SELECT 23, 'RG04', 'Lieu sans quartier ni hébergement, ou dans les deux',
       (SELECT COUNT(*) FROM lieu WHERE (id_quartier IS NULL) = (id_hebergement IS NULL))
UNION ALL SELECT 24, 'RG05 (XT)', 'Lieu ni attraction ni infrastructure, ou les deux',
       (SELECT COUNT(*) FROM lieu l WHERE (SELECT COUNT(*) FROM attraction a WHERE a.id_lieu = l.id_lieu)
                                        + (SELECT COUNT(*) FROM infrastructure i WHERE i.id_lieu = l.id_lieu) <> 1)
UNION ALL SELECT 25, 'RG07', 'Infrastructure de restauration sans sous-type RESTAURATION',
       (SELECT COUNT(*) FROM infrastructure i JOIN type_infrastructure t ON t.id_type_infrastructure = i.id_type_infrastructure
         WHERE t.categorie_infrastructure = 'Restauration' AND NOT EXISTS (SELECT 1 FROM restauration r WHERE r.id_lieu = i.id_lieu))
UNION ALL SELECT 26, 'RG07', 'Point de restauration hors catégorie Restauration',
       (SELECT COUNT(*) FROM restauration r JOIN infrastructure i ON i.id_lieu = r.id_lieu
         JOIN type_infrastructure t ON t.id_type_infrastructure = i.id_type_infrastructure WHERE t.categorie_infrastructure <> 'Restauration')
UNION ALL SELECT 27, 'RG08', 'Spectacle hors infrastructure de catégorie Spectacle',
       (SELECT COUNT(*) FROM spectacle s JOIN infrastructure i ON i.id_lieu = s.id_infrastructure
         JOIN type_infrastructure t ON t.id_type_infrastructure = i.id_type_infrastructure WHERE t.categorie_infrastructure <> 'Spectacle')
UNION ALL SELECT 28, 'RG10', 'Matériel remis ailleurs qu''à un point de location',
       (SELECT COUNT(*) FROM location x JOIN infrastructure i ON i.id_lieu = x.id_point_location
         JOIN type_infrastructure t ON t.id_type_infrastructure = i.id_type_infrastructure WHERE t.libelle_type_infrastructure <> 'Point de location')
UNION ALL SELECT 29, 'RG11', 'Matériel loué deux fois en même temps',
       (SELECT COUNT(*) FROM location a JOIN location b ON b.id_materiel = a.id_materiel AND b.id_location > a.id_location
         WHERE a.date_heure_debut_location < COALESCE(b.date_heure_retour, '9999-12-31')
           AND b.date_heure_debut_location < COALESCE(a.date_heure_retour, '9999-12-31'))
UNION ALL SELECT 30, 'RG13', 'Membre de plus de 12 ans à l''inscription',
       (SELECT COUNT(*) FROM membre_junior m JOIN visiteur v ON v.id_visiteur = m.id_visiteur
         WHERE TIMESTAMPDIFF(YEAR, v.date_naissance_visiteur, m.date_inscription_junior) > 12)
UNION ALL SELECT 31, 'RG14', 'Collecte sur un lieu hors programme Junior Club',
       (SELECT COUNT(*) FROM collecte c JOIN lieu l ON l.id_lieu = c.id_lieu WHERE l.points_junior IS NULL)
UNION ALL SELECT 32, 'RG15', 'Solde de points négatif',
       (SELECT COUNT(*) FROM v_solde_junior WHERE solde_points < 0)
UNION ALL SELECT 33, 'RG18', 'Logement occupé par deux séjours qui se chevauchent',
       (SELECT COUNT(*) FROM occuper o1 JOIN sejour s1 ON s1.id_sejour = o1.id_sejour
         JOIN occuper o2 ON o2.id_logement = o1.id_logement AND o2.id_sejour > o1.id_sejour
         JOIN sejour s2 ON s2.id_sejour = o2.id_sejour
         WHERE s1.statut_sejour <> 'Annulé' AND s2.statut_sejour <> 'Annulé'
           AND s1.date_arrivee < s2.date_depart AND s2.date_arrivee < s1.date_depart);

SELECT regle, controle, anomalies FROM controle ORDER BY ordre;
SELECT COUNT(*) AS controles, SUM(anomalies) AS total_anomalies FROM controle;
DROP TEMPORARY TABLE controle;
