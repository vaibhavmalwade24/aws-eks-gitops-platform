# Tic Tac Toe – Spring Boot application

A two-player Tic Tac Toe web application built with Java 21, Spring Boot, PostgreSQL, Maven and JUnit 5. This application is intended for the `application/` section of the existing `aws-eks-gitops-platform` repository.

## Features

- X vs O two-player game.
- Responsive browser UI.
- Spring Boot REST API.
- Server-side move validation and win/draw detection.
- PostgreSQL persistence for game sessions and moves.
- Actuator health endpoint.
- JUnit tests for game rules.
- Docker multi-stage build and Docker Compose.
- Jenkins pipeline for tests, packaging, image build and Trivy scan.

## API

| Method | Endpoint | Description |
|---|---|---|
| POST | `/api/games` | Create a new game |
| GET | `/api/games/{id}` | Get a game |
| GET | `/api/games` | List games |
| POST | `/api/games/{id}/moves` | Play a move |
| GET | `/actuator/health` | Health status |

Move request example:

```json
{"row": 0, "column": 2}
```

Rows and columns are zero-based (0–2).

## Run with Docker Compose

Set a non-default password before deployment:

```bash
export POSTGRES_PASSWORD='replace-with-a-strong-secret'
docker compose up --build -d
```

Open `http://localhost:8081`.

## Build and test with Maven

Requires JDK 21:

```bash
./mvnw -B clean verify
```

## Container image

```bash
docker build -t tic-tac-toe:local .
docker run --rm -p 8081:8081 \
  -e SPRING_DATASOURCE_URL='jdbc:postgresql://host.docker.internal:5432/tictactoe' \
  -e SPRING_DATASOURCE_USERNAME=tictactoe \
  -e SPRING_DATASOURCE_PASSWORD='replace-me' \
  tic-tac-toe:local
```

## Jenkins

The `Jenkinsfile` expects a Jenkins agent labelled `docker` with JDK 21, Docker CLI/daemon access, Maven Wrapper prerequisites and Trivy installed. Configure these on the agent; do not store AWS keys, database passwords, or SonarQube tokens in source control.

ECR publishing, SonarQube quality gate, Dependency-Check, ZAP DAST, Helm and Argo CD integration will be added as subsequent pipeline stages after the EC2 and EKS environments are provisioned.

## Configuration

All database settings are supplied through environment variables. Do not commit real secrets. `ddl-auto=update` is acceptable for this learning application; use versioned Flyway/Liquibase migrations before treating it as production-ready.
