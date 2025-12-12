@echo off
echo Starting Microservices Ecosystem...

echo Starting Eureka Server...
start "Eureka Server" cmd /k "mvnw spring-boot:run"

echo Waiting for Eureka to initialize (15s)...
timeout /t 15

echo Starting Client Service...
start "Client Service" cmd /k "cd service-client && ..\mvnw spring-boot:run"

echo Starting Gateway Service...
start "Gateway Service" cmd /k "cd gateway-service && ..\mvnw spring-boot:run"

echo Starting Car Service...
start "Car Service" cmd /k "cd service-car && ..\mvnw spring-boot:run"

echo All services launched!
echo 1. Eureka Dashboard: http://localhost:8761
echo 2. Service Client: http://localhost:8081/api/client
echo 3. Gateway Routing: http://localhost:8888/SERVICE-CLIENT/api/client
echo 4. Service Car (Direct): http://localhost:8082/api/car
echo 5. Service Car (Via Gateway): http://localhost:8888/SERVICE-CAR/api/car

pause
