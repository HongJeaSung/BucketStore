package com.assignment.bucketstore;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class BucketStoreApplication {

  public static void main(String[] args) {
    SpringApplication.run(BucketStoreApplication.class, args);
    System.out.println("Bucket Store application started successfully.");
  }

}
