package com.example.azure;

import java.time.Instant;
import java.util.Map;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class AgentController {
    @Value("${ENVIRONMENT:local}")
    private String environment;

    @GetMapping("/")
    public Map<String, String> home() {
        return Map.of(
                "message", "Spring Boot is running on Azure App Service",
                "environment", environment);
    }

    @GetMapping("/health")
    public Map<String, String> health() {
        return Map.of(
                "status", "healthy",
                "timestamp", Instant.now().toString());
    }

    @GetMapping("/api/agent")
    public Map<String, String> agent(@RequestParam String question) {
        return Map.of(
                "question", question,
                "answer", "Starter endpoint: connect your LangGraph agent here.");
    }
}
