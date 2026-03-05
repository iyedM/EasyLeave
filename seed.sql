
-- Extension for UUID
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Table type_conges
CREATE TABLE IF NOT EXISTS type_conges (
    id SERIAL PRIMARY KEY,
    nom VARCHAR(255) NOT NULL,
    duree_max INTEGER NOT NULL
);

-- Table solde_conges
CREATE TABLE IF NOT EXISTS solde_conges (
    id SERIAL PRIMARY KEY,
    utilisateur_id UUID REFERENCES users(user_id) ON DELETE CASCADE,
    type_conge_id INTEGER REFERENCES type_conges(id) ON DELETE CASCADE,
    annee INTEGER NOT NULL,
    solde_initial INTEGER NOT NULL,
    solde_restant INTEGER NOT NULL
);

-- Table demandes_conge
CREATE TABLE IF NOT EXISTS demandes_conge (
    id SERIAL PRIMARY KEY,
    utilisateur_id UUID REFERENCES users(user_id) ON DELETE CASCADE,
    type_conge_id INTEGER REFERENCES type_conges(id) ON DELETE CASCADE,
    date_debut DATE NOT NULL,
    date_fin DATE NOT NULL,
    raison TEXT,
    statut VARCHAR(50) DEFAULT 'En attente',
    date_creation TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    commentaire TEXT,
    approbateur_id UUID REFERENCES users(user_id),
    date_reponse TIMESTAMP
);

-- Clean up existing data to avoid duplicates if re-run
DELETE FROM demandes_conge;
DELETE FROM solde_conges;
DELETE FROM type_conges;
DELETE FROM users WHERE user_email != 'admin@easyleave.com';

-- Insert Leave Types
INSERT INTO type_conges (nom, duree_max) VALUES 
('Congés Annuels', 25),
('Maladie', 30),
('RTT', 12),
('Congé Parental', 90),
('Congé sans solde', 30);

-- Insert Users (Password is 'admin123')
INSERT INTO users (user_name, user_email, user_password, role) VALUES 
('HR User', 'hr@easyleave.com', '$2b$10$53f/UfXKA2sUWhAFxnjq2O9zjs7JXbUQ4SnMDYvIjkPVwOEs7GpPK', 'rh'),
('Manager User', 'manager@easyleave.com', '$2b$10$53f/UfXKA2sUWhAFxnjq2O9zjs7JXbUQ4SnMDYvIjkPVwOEs7GpPK', 'manager'),
('Manager 2', 'manager2@easyleave.com', '$2b$10$53f/UfXKA2sUWhAFxnjq2O9zjs7JXbUQ4SnMDYvIjkPVwOEs7GpPK', 'manager'),
('Employee One', 'employee1@easyleave.com', '$2b$10$53f/UfXKA2sUWhAFxnjq2O9zjs7JXbUQ4SnMDYvIjkPVwOEs7GpPK', 'employee'),
('Employee Two', 'employee2@easyleave.com', '$2b$10$53f/UfXKA2sUWhAFxnjq2O9zjs7JXbUQ4SnMDYvIjkPVwOEs7GpPK', 'employee'),
('Iyed', 'iyed@easyleave.com', '$2b$10$53f/UfXKA2sUWhAFxnjq2O9zjs7JXbUQ4SnMDYvIjkPVwOEs7GpPK', 'employee'),
('Jean Dupont', 'jean.dupont@easyleave.com', '$2b$10$53f/UfXKA2sUWhAFxnjq2O9zjs7JXbUQ4SnMDYvIjkPVwOEs7GpPK', 'employee'),
('Marie Martin', 'marie.martin@easyleave.com', '$2b$10$53f/UfXKA2sUWhAFxnjq2O9zjs7JXbUQ4SnMDYvIjkPVwOEs7GpPK', 'employee'),
('Pierre Bernard', 'pierre.bernard@easyleave.com', '$2b$10$53f/UfXKA2sUWhAFxnjq2O9zjs7JXbUQ4SnMDYvIjkPVwOEs7GpPK', 'employee'),
('Sophie Moreau', 'sophie.moreau@easyleave.com', '$2b$10$53f/UfXKA2sUWhAFxnjq2O9zjs7JXbUQ4SnMDYvIjkPVwOEs7GpPK', 'employee'),
('Luc Lefebvre', 'luc.lefebvre@easyleave.com', '$2b$10$53f/UfXKA2sUWhAFxnjq2O9zjs7JXbUQ4SnMDYvIjkPVwOEs7GpPK', 'employee'),
('Anne Dubois', 'anne.dubois@easyleave.com', '$2b$10$53f/UfXKA2sUWhAFxnjq2O9zjs7JXbUQ4SnMDYvIjkPVwOEs7GpPK', 'employee');

-- Initialize balances for all users (including existing admin)
INSERT INTO solde_conges (utilisateur_id, type_conge_id, annee, solde_initial, solde_restant)
SELECT u.user_id, t.id, 2026, 
  CASE 
    WHEN t.nom = 'Congés Annuels' THEN 25
    WHEN t.nom = 'Maladie' THEN 30
    WHEN t.nom = 'RTT' THEN 12
    WHEN t.nom = 'Congé Parental' THEN 90
    WHEN t.nom = 'Congé sans solde' THEN 30
    ELSE t.duree_max 
  END,
  CASE 
    WHEN t.nom = 'Congés Annuels' THEN 25
    WHEN t.nom = 'Maladie' THEN 30
    WHEN t.nom = 'RTT' THEN 12
    WHEN t.nom = 'Congé Parental' THEN 90
    WHEN t.nom = 'Congé sans solde' THEN 30
    ELSE t.duree_max 
  END
FROM users u, type_conges t;

-- Insert Leave Requests with various statuses
INSERT INTO demandes_conge (utilisateur_id, type_conge_id, date_debut, date_fin, raison, statut, date_creation, approbateur_id, date_reponse, commentaire)
VALUES 
-- APPROVED REQUESTS
((SELECT user_id FROM users WHERE user_email = 'employee1@easyleave.com'), (SELECT id FROM type_conges WHERE nom = 'Congés Annuels'), '2026-03-01', '2026-03-05', 'Vacances hivernales', 'Approuve', CURRENT_TIMESTAMP - INTERVAL '10 days', (SELECT user_id FROM users WHERE user_email = 'manager@easyleave.com'), CURRENT_TIMESTAMP - INTERVAL '9 days', 'Approuvé - Bon repos!'),
((SELECT user_id FROM users WHERE user_email = 'employee2@easyleave.com'), (SELECT id FROM type_conges WHERE nom = 'Maladie'), '2026-02-20', '2026-02-22', 'Grippe', 'Approuve', CURRENT_TIMESTAMP - INTERVAL '15 days', (SELECT user_id FROM users WHERE user_email = 'manager@easyleave.com'), CURRENT_TIMESTAMP - INTERVAL '14 days', 'Reposez-vous bien'),
((SELECT user_id FROM users WHERE user_email = 'jean.dupont@easyleave.com'), (SELECT id FROM type_conges WHERE nom = 'Congés Annuels'), '2026-04-15', '2026-04-22', 'Visite famille', 'Approuve', CURRENT_TIMESTAMP - INTERVAL '20 days', (SELECT user_id FROM users WHERE user_email = 'manager2@easyleave.com'), CURRENT_TIMESTAMP - INTERVAL '19 days', ''),
((SELECT user_id FROM users WHERE user_email = 'marie.martin@easyleave.com'), (SELECT id FROM type_conges WHERE nom = 'RTT'), '2026-03-10', '2026-03-11', 'Repos', 'Approuve', CURRENT_TIMESTAMP - INTERVAL '5 days', (SELECT user_id FROM users WHERE user_email = 'manager@easyleave.com'), CURRENT_TIMESTAMP - INTERVAL '4 days', ''),
((SELECT user_id FROM users WHERE user_email = 'pierre.bernard@easyleave.com'), (SELECT id FROM type_conges WHERE nom = 'Maladie'), '2026-02-28', '2026-03-02', 'Mal de dos', 'Approuve', CURRENT_TIMESTAMP - INTERVAL '8 days', (SELECT user_id FROM users WHERE user_email = 'manager2@easyleave.com'), CURRENT_TIMESTAMP - INTERVAL '7 days', 'Attestation médicale reçue'),

-- REJECTED REQUESTS
((SELECT user_id FROM users WHERE user_email = 'sophie.moreau@easyleave.com'), (SELECT id FROM type_conges WHERE nom = 'Congés Annuels'), '2026-03-15', '2026-03-25', 'Voyage imprévu', 'Refusé', CURRENT_TIMESTAMP - INTERVAL '6 days', (SELECT user_id FROM users WHERE user_email = 'manager@easyleave.com'), CURRENT_TIMESTAMP - INTERVAL '5 days', 'Conflit avec période critique - Nous pouvons reprogrammer'),
((SELECT user_id FROM users WHERE user_email = 'luc.lefebvre@easyleave.com'), (SELECT id FROM type_conges WHERE nom = 'Congés Annuels'), '2026-05-05', '2026-05-12', 'Congé non justifié', 'Refusé', CURRENT_TIMESTAMP - INTERVAL '3 days', (SELECT user_id FROM users WHERE user_email = 'manager2@easyleave.com'), CURRENT_TIMESTAMP - INTERVAL '2 days', 'Demande insuffisamment documentée'),
((SELECT user_id FROM users WHERE user_email = 'anne.dubois@easyleave.com'), (SELECT id FROM type_conges WHERE nom = 'Maladie'), '2026-03-08', '2026-03-15', 'Convalescence', 'Refusé', CURRENT_TIMESTAMP - INTERVAL '12 days', (SELECT user_id FROM users WHERE user_email = 'manager@easyleave.com'), CURRENT_TIMESTAMP - INTERVAL '11 days', 'Certificat médical manquant'),

-- PENDING REQUESTS
((SELECT user_id FROM users WHERE user_email = 'iyed@easyleave.com'), (SELECT id FROM type_conges WHERE nom = 'RTT'), '2026-04-10', '2026-04-11', 'Besoin personnel', 'En attente', CURRENT_TIMESTAMP - INTERVAL '2 days', NULL, NULL, NULL),
((SELECT user_id FROM users WHERE user_email = 'employee1@easyleave.com'), (SELECT id FROM type_conges WHERE nom = 'Congés Annuels'), '2026-05-01', '2026-05-15', 'Voyage d''été', 'En attente', CURRENT_TIMESTAMP - INTERVAL '1 day', NULL, NULL, NULL),
((SELECT user_id FROM users WHERE user_email = 'jean.dupont@easyleave.com'), (SELECT id FROM type_conges WHERE nom = 'Maladie'), '2026-03-06', '2026-03-07', 'Grippe saisonnière', 'En attente', CURRENT_TIMESTAMP, NULL, NULL, NULL),
((SELECT user_id FROM users WHERE user_email = 'marie.martin@easyleave.com'), (SELECT id FROM type_conges WHERE nom = 'Congés Annuels'), '2026-06-01', '2026-06-10', 'Vacances', 'En attente', CURRENT_TIMESTAMP, NULL, NULL, NULL),
((SELECT user_id FROM users WHERE user_email = 'pierre.bernard@easyleave.com'), (SELECT id FROM type_conges WHERE nom = 'RTT'), '2026-03-20', '2026-03-20', 'Jour de repos', 'En attente', CURRENT_TIMESTAMP - INTERVAL '3 hours', NULL, NULL, NULL),
((SELECT user_id FROM users WHERE user_email = 'sophie.moreau@easyleave.com'), (SELECT id FROM type_conges WHERE nom = 'Congés Annuels'), '2026-04-01', '2026-04-08', 'Vacances de printemps', 'En attente', CURRENT_TIMESTAMP - INTERVAL '1 day', NULL, NULL, NULL),
((SELECT user_id FROM users WHERE user_email = 'luc.lefebvre@easyleave.com'), (SELECT id FROM type_conges WHERE nom = 'Maladie'), '2026-03-12', '2026-03-14', 'Problème dentaire', 'En attente', CURRENT_TIMESTAMP, NULL, NULL, NULL),
((SELECT user_id FROM users WHERE user_email = 'anne.dubois@easyleave.com'), (SELECT id FROM type_conges WHERE nom = 'Congé Parental'), '2026-06-01', '2026-08-31', 'Congé maternité', 'En attente', CURRENT_TIMESTAMP, NULL, NULL, NULL);
