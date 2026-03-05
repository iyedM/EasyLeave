# Run Guide (EasyLeave)

## Prérequis
- Docker
- Docker Compose

## Démarrer le projet (dev)
Depuis la racine du projet :

```bash
docker compose -f docker-compose.dev.yml up --build -d
```

Vérifier l’état des services :

```bash
docker compose -f docker-compose.dev.yml ps
```

## Charger la base de données
Créer le schéma puis injecter les données :

```bash
docker exec -i smartHome_postgres_dev psql -U postgres -d smarthome_db < server/init_database.sql
docker exec -i smartHome_postgres_dev psql -U postgres -d smarthome_db < seed.sql
```

## Arrêter le projet
Arrêt simple :

```bash
docker compose -f docker-compose.dev.yml down
```

Arrêt + suppression des volumes (reset complet) :

```bash
docker compose -f docker-compose.dev.yml down -v --remove-orphans
```

## Relancer rapidement
```bash
docker compose -f docker-compose.dev.yml up -d
```

## URLs
- Frontend: http://localhost:3000
- API: http://localhost:5001
