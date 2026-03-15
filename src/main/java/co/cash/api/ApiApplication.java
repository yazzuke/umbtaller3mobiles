package co.cash.api;

import java.util.TimeZone;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import jakarta.annotation.PostConstruct;

@SpringBootApplication
public class ApiApplication {
    @PostConstruct
    public void init() {
        // Configura zona horaria de Colombia como predeterminada
        TimeZone.setDefault(TimeZone.getTimeZone("America/Bogota"));
    }

    public static void main(String[] args) {
        SpringApplication.run(ApiApplication.class, args);
    }

}
