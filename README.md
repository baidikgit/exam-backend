# Exam backend

Online exam backend built to survive deadline spikes and crashes. Work in progress (M0).

## Run (PowerShell)
    docker compose up -d --wait
    .\mvnw.cmd spring-boot:run

Health check: http://localhost:8080/actuator/health

## Test
    .\mvnw.cmd verify

Reset all local data: `docker compose down -v`
