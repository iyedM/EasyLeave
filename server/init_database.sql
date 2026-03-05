-- Create users table
CREATE TABLE IF NOT EXISTS users (
    user_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_name VARCHAR(255) NOT NULL,
    user_email VARCHAR(255) NOT NULL UNIQUE,
    user_password VARCHAR(255) NOT NULL,
    role VARCHAR(50) DEFAULT 'employee',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create type_conges table
CREATE TABLE IF NOT EXISTS type_conges (
    id SERIAL PRIMARY KEY,
    nom VARCHAR(255) NOT NULL UNIQUE,
    duree_max INTEGER NOT NULL
);

-- Create solde_conges table
CREATE TABLE IF NOT EXISTS solde_conges (
    id SERIAL PRIMARY KEY,
    utilisateur_id UUID REFERENCES users(user_id) ON DELETE CASCADE,
    type_conge_id INTEGER REFERENCES type_conges(id) ON DELETE CASCADE,
    annee INTEGER NOT NULL,
    solde_initial INTEGER NOT NULL,
    solde_restant INTEGER NOT NULL,
    UNIQUE(utilisateur_id, type_conge_id, annee)
);

-- Create demandes_conge table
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

-- Create satisfaction table
CREATE TABLE IF NOT EXISTS satisfaction (
    id SERIAL PRIMARY KEY,
    utilisateur_id UUID REFERENCES users(user_id) ON DELETE CASCADE,
    score INTEGER CHECK (score >= 1 AND score <= 5),
    commentaire TEXT,
    date_creation TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
