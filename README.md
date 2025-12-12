# Microservices Orchestration with Spring Cloud

A comprehensive microservices project demonstrating service discovery, dynamic routing, and inter-service communication using the Spring Cloud ecosystem.

## 🚀 Project Overview

This project implements a microservices architecture for managing Clients and Cars. It demonstrates how to orchestrate multiple Spring Boot applications to work together as a cohesive system.

### 🏗 Architecture

The system consists of 4 main components:

1.  **Eureka Server (Registry)**
    *   **Port:** `8761`
    *   **Role:** Acts as the service registry where all other microservices register themselves.
2.  **Gateway Service**
    *   **Port:** `8888`
    *   **Role:** The single entry point (API Gateway). It dynamically routes requests to the appropriate service based on the URL.
3.  **Client Service (Producer)**
    *   **Port:** `8081`
    *   **Role:** Manages `Client` entities. Exposes REST API to CRUD clients.
4.  **Car Service (Consumer)**
    *   **Port:** `8082`
    *   **Role:** Manages `Car` entities. Connects to `Client Service` via `RestTemplate` to fetch owner details for each car.

## 🛠 Technology Stack

*   **Java 21**
*   **Spring Boot 3.5.8**
*   **Spring Cloud 2025.0.0** (Eureka Server, Eureka Client, Gateway)
*   **Spring Data JPA** (Hibernate)
*   **MySQL Database**
*   **Lombok**
*   **Maven**

## ⚙️ Configuration & Setup

### Prerequisites
*   Java Development Kit (JDK) 21
*   Maven
*   MySQL Server (Running on port **3307** as per configuration)

### Database Setup
Ensure you have a MySQL server running on port `3307`. The applications are configured with `createDatabaseIfNotExist=true`, so you just need the connection to be valid.

*   **Username:** `root`
*   **Password:** `""` (Empty)
*   **Databases:** 
    *   `clientservicedb`
    *   `carservicedb`

*(Note: You can change these settings in `src/main/resources/application.yaml` of each service if your setup differs.)*

## 🏃‍♂️ How to Run

### Automatic Startup (Windows)
A helper script is provided to launch the ecosystem in the correct order:

1.  Open terminals/cmd in the project root.
2.  Run the batch script:
    ```bash
    .\run_all.bat
    ```
    This will open 4 separate windows for each service.

### Manual Startup
Start the services in the following order:

1.  **Eureka Server:** `.\mvnw spring-boot:run`
2.  **Client Service:** `cd service-client && ..\mvnw spring-boot:run`
3.  **Gateway Service:** `cd gateway-service && ..\mvnw spring-boot:run`
4.  **Car Service:** `cd service-car && ..\mvnw spring-boot:run`

## ✅ Verification & Testing

Once all services are up, you can verify the system:

### 1. Eureka Dashboard
Access **[http://localhost:8761](http://localhost:8761)** to confirm that `SERVICE-CLIENT`, `SERVICE-CAR`, and `GATEWAY` are registered.

### 2. API Endpoints (Via Gateway)

| Service | Method | URL | Description |
| :--- | :--- | :--- | :--- |
| **Client** | GET | `http://localhost:8888/SERVICE-CLIENT/api/client` | List all clients |
| **Car** | GET | `http://localhost:8888/SERVICE-CAR/api/car` | List all cars with complete client details |

### 3. Example Output (Car Service)
Requesting `GET http://localhost:8888/SERVICE-CAR/api/car` should return a JSON response where the `client` object is populated by fetching data from the Client Service:

```json
[
    {
        "id": 1,
        "brand": "Toyota",
        "model": "Corolla",
        "matricule": "A1-123",
        "client": {
            "id": 1,
            "name": "Ali",
            "age": 23.0
        }
    },
    {
        "id": 2,
        "brand": "Renault",
        "model": "Clio",
        "matricule": "B2-456",
        "client": {
            "id": 2,
            "name": "Meryem",
            "age": 22.0
        }
    }
]
```

## 📝 License
This project is created for educational purposes.
