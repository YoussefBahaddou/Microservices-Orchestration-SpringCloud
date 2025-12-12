Here is the comprehensive guide to completing the **Microservices Architecture with RestTemplate** workshop.

This guide assumes you have already initialized your Spring Boot projects with the necessary dependencies (Spring Web, Spring Data JPA, MySQL Driver, Eureka Server/Client, etc.) as requested.

-----

# Project Guide: Microservices Orchestration with Spring Cloud & RestTemplate

## 1\. Setup the Eureka Server (Service Discovery)

[cite_start]**Goal:** Create the central registry where all microservices will register themselves[cite: 6].

  * **Task 1.1: Configure `application.yml`**
    [cite_start]Modify `src/main/resources/application.yml` to set the server port and disable the server from registering itself as a client[cite: 10, 22].

    ```yaml
    server:
      port: 8761
    eureka:
      client:
        register-with-eureka: false
        fetch-registry: false
    logging:
      level:
        com.netflix.eureka: OFF
        com.netflix.discovery: OFF
    ```

    [cite_start][cite: 12, 13, 16, 17, 20, 21]

  * **Task 1.2: Enable Eureka Server**
    [cite_start]Open your main application class (e.g., `EurekaServerApplication`) and add the `@EnableEurekaServer` annotation[cite: 24, 29].

    ```java
    @EnableEurekaServer
    @SpringBootApplication
    public class EurekaServerApplication {
        public static void main(String[] args) {
            SpringApplication.run(EurekaServerApplication.class, args);
        }
    }
    ```

    [cite_start][cite: 29, 30, 31, 34]

  * **Task 1.3: Verification**
    [cite_start]Run the application and open `http://localhost:8761` in your browser to see the Eureka dashboard[cite: 44].

-----

## 2\. Implement the Client Service (Producer)

[cite_start]**Goal:** Create a microservice that manages `Client` entities using a MySQL database and exposes REST endpoints[cite: 49, 50].

  * **Task 2.1: Configure `application.yml`**
    [cite_start]Set the port to `8081` and configure the MySQL connection[cite: 79, 86].

    ```yaml
    server:
      port: 8081
    spring:
      application:
        name: SERVICE-CLIENT
      datasource:
        url: jdbc:mysql://localhost:3306/clientservicedb?createDatabaseIfNotExist=true
        username: "root"
        password: ""
      jpa:
        hibernate:
          ddl-auto: update
        show-sql: true
    ```

    [cite_start][cite: 78, 79, 82, 86, 94]

  * **Task 2.2: Create the `Client` Entity**
    Create the class `com.example.client.entities.Client`. [cite_start]Based on the screenshots and text, it requires an ID, Name, and Age[cite: 97, 116].

    ```java
    @Entity
    @Data @AllArgsConstructor @NoArgsConstructor
    public class Client {
        @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
        private Long id;
        private String nom;
        private Float age;
    }
    ```

    [cite_start][cite: 108, 112, 115, 116, 117]

  * **Task 2.3: Create the Repository**
    [cite_start]Create interface `ClientRepository` extending `JpaRepository`[cite: 121, 128].

    ```java
    @Repository
    public interface ClientRepository extends JpaRepository<Client, Long> {}
    ```

    [cite_start][cite: 127, 128]

  * **Task 2.4: Create the Service Layer**
    [cite_start]Create `ClientService` to handle business logic[cite: 130, 147].

    ```java
    @Service
    public class ClientService {
        @Autowired
        private ClientRepository clientRepository;

        public List<Client> findAll() {
            return clientRepository.findAll();
        }
        
        public Client findById(Long id) throws Exception {
            return clientRepository.findById(id).orElseThrow(() -> new Exception("Invalid Client ID"));
        }
        
        public void addClient(Client client) {
            clientRepository.save(client);
        }
    }
    ```

    [cite_start][cite: 143, 147, 149, 150, 153]

  * **Task 2.5: Create the REST Controller**
    [cite_start]Expose the data via `ClientController` at `/api/client`[cite: 159, 169].

    ```java
    @RestController
    @RequestMapping("api/client")
    public class ClientController {
        @Autowired
        private ClientService service;

        @GetMapping
        public List<Client> findAll() { return service.findAll(); }

        @GetMapping("/{id}")
        public Client findById(@PathVariable Long id) throws Exception { return service.findById(id); }

        @PostMapping
        public void save(@RequestBody Client client) { service.addClient(client); }
    }
    ```

    [cite_start][cite: 168, 169, 178, 182, 186]

-----

## 3\. Implement the Gateway Service

[cite_start]**Goal:** Create a central entry point (API Gateway) that dynamically routes requests to microservices registered in Eureka[cite: 191, 192].

  * **Task 3.1: Configure `application.yml`**
    [cite_start]Set the port to `8888` and enable Eureka discovery[cite: 223, 230].

    ```yaml
    server:
      port: 8888
    spring:
      application:
        name: Gateway
      cloud:
        discovery:
          eureka:
            enabled: true
    eureka:
      instance:
        hostname: localhost
    ```

    [cite_start][cite: 222, 226, 230, 232]

  * **Task 3.2: Configure Dynamic Routing**
    [cite_start]In your main `GatewayApplication` class, define a bean to automatically create routes based on services found in Eureka[cite: 242, 254].

    ```java
    @Bean
    public DiscoveryClientRouteDefinitionLocator routesDynamic(
            ReactiveDiscoveryClient reactiveDiscoveryClient,
            DiscoveryLocatorProperties discoveryLocatorProperties) {
        return new DiscoveryClientRouteDefinitionLocator(reactiveDiscoveryClient, discoveryLocatorProperties);
    }
    ```

    [cite_start][cite: 253, 254, 257]

  * **Task 3.3: Verification**
    Start Eureka, the Client Service, and the Gateway. [cite_start]Access `http://localhost:8888/SERVICE-CLIENT/api/client` to confirm the Gateway routes requests correctly[cite: 292, 293].

-----

## 4\. Implement the Car Service (Consumer)

[cite_start]**Goal:** Create a service managing `Car` data that communicates with the Client Service via `RestTemplate` to fetch owner details[cite: 319, 406].

  * **Task 4.1: Configure `application.yml`**
    [cite_start]Set port to `8082`, name to `SERVICE-CAR`, and configure the database[cite: 349, 352].

    ```yaml
    server:
      port: 8082
    spring:
      application:
        name: SERVICE-CAR
      datasource:
        url: jdbc:mysql://localhost:3306/carservicedb?createDatabaseIfNotExist=true
        username: "root"
    ```

    [cite_start][cite: 348, 352, 355]

  * **Task 4.2: Create Entities and Models**
    [cite_start]You need a `Car` entity (DB table) and a `Client` POJO (to map data fetched from Client Service)[cite: 363].

      * **Car Entity:**

        ```java
        @Entity
        @Data @AllArgsConstructor @NoArgsConstructor
        public class Car {
            @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
            private Long id;
            private String brand;
            private String model;
            private String matricule;
            private Long client_id; // Links to the Client Service ID
        }
        ```

        [cite_start][cite: 373, 378, 381]

      * **Client POJO:**

        ```java
        @Data @AllArgsConstructor @NoArgsConstructor
        public class Client {
            private Long id;
            private String name;
            private Integer age;
        }
        ```

        [cite_start][cite: 385, 386, 387]

      * **CarResponse Model:** (For the final combined JSON output)

        ```java
        @Builder @Data @AllArgsConstructor @NoArgsConstructor
        public class CarResponse {
            private Long id;
            private String brand;
            private String model;
            private String matricule;
            private Client client; // Nested client object
        }
        ```

        [cite_start][cite: 398, 400, 403]

  * **Task 4.3: Configure RestTemplate**
    In the main `CarApplication` class, register a `RestTemplate` bean. [cite_start]This is the tool used for inter-service communication[cite: 406, 413].

    ```java
    @Bean
    public RestTemplate restTemplate() {
        RestTemplate restTemplate = new RestTemplate();
        SimpleClientHttpRequestFactory requestFactory = new SimpleClientHttpRequestFactory();
        requestFactory.setConnectTimeout(5000);
        requestFactory.setReadTimeout(5000);
        restTemplate.setRequestFactory(requestFactory);
        return restTemplate;
    }
    ```

    [cite_start][cite: 413, 418, 420, 423]

  * **Task 4.4: Create CarController and Service**
    The `CarController` exposes endpoints to fetch cars. [cite_start]Internally, it should use the `RestTemplate` (injected into the service) to fetch the associated Client details using the `client_id` stored in the `Car` table[cite: 431, 406].

      * **Controller:**
        ```java
        @RestController
        @RequestMapping("api/car")
        public class CarController {
            @Autowired
            private CarService carService;

            @GetMapping
            public List<CarResponse> findAll() { return carService.findAll(); }

            @GetMapping("/{id}")
            public CarResponse findById(@PathVariable Long id) throws Exception { 
                return carService.findById(id); 
            }
        }
        ```
        [cite_start][cite: 431, 435, 439]

## 5\. Final Execution & Testing

[cite_start]**Goal:** Verify the full ecosystem is working[cite: 444].

1.  Start **Eureka Server**.
2.  Start **Service-Client** (Registers as `SERVICE-CLIENT`).
3.  Start **Service-Car** (Registers as `SERVICE-CAR`).
4.  Start **Gateway** Service.
5.  [cite_start]Check Eureka Dashboard (`http://localhost:8761`) to see all services registered[cite: 446].
6.  Test the Car Service via Gateway:
      * URL: `http://localhost:8888/SERVICE-CAR/api/car`
      * [cite_start]Expected Output: A JSON list of cars, where each car object contains a nested `client` object fetched from the Client Service[cite: 470, 475, 478].