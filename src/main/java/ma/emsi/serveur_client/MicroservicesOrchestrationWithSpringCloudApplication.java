package ma.emsi.serveur_client;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.netflix.eureka.server.EnableEurekaServer;

@EnableEurekaServer
@SpringBootApplication
public class MicroservicesOrchestrationWithSpringCloudApplication {

	public static void main(String[] args) {
		SpringApplication.run(MicroservicesOrchestrationWithSpringCloudApplication.class, args);
	}

}
