package org.billingmanagementsystem;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication
@EnableScheduling
public class BillingManagementSystemApplication {

    public static void main(String[] args) {
        SpringApplication.run(BillingManagementSystemApplication.class, args);
    }

}
