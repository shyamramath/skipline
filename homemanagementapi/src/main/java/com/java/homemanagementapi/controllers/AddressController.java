package com.java.homemanagementapi.controllers;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import okhttp3.HttpUrl;
import okhttp3.OkHttpClient;
import okhttp3.Request;
import okhttp3.Response;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.io.IOException;

/** Address suggestions for the mobile app, so the Smarty key isn't shipped inside it. */
@RestController
@RequestMapping("/address")
public class AddressController {

    private static final Logger log = LoggerFactory.getLogger(AddressController.class);
    private static final ObjectMapper OBJECT_MAPPER = new ObjectMapper();
    private static final int MIN_LENGTH = 3;
    private static final int MAX_LENGTH = 100;

    private final OkHttpClient httpClient = new OkHttpClient();
    private final String smartyKey;
    private final String frontendUrl;

    public AddressController(@Value("${smarty.key}") String smartyKey,
                             @Value("${app.frontend.url}") String frontendUrl) {
        this.smartyKey = smartyKey;
        this.frontendUrl = frontendUrl;
    }

    @GetMapping("/suggestions")
    public ResponseEntity<String> suggestions(@RequestParam String search) {
        String text = search.trim();
        if (text.length() < MIN_LENGTH) return json(HttpStatus.OK, "[]");
        if (text.length() > MAX_LENGTH) return json(HttpStatus.BAD_REQUEST, "{\"error\":\"Address is too long\"}");

        HttpUrl url = HttpUrl.get("https://us-autocomplete-pro.api.smarty.com/lookup").newBuilder()
                .addQueryParameter("key", smartyKey)
                .addQueryParameter("search", text)
                .addQueryParameter("max_results", "10")
                .build();
        // This is the website's key, which Smarty only accepts from the website's address
        Request request = new Request.Builder().url(url).header("Referer", frontendUrl).build();

        try (Response response = httpClient.newCall(request).execute()) {
            if (response.isSuccessful()) {
                JsonNode suggestions = OBJECT_MAPPER.readTree(response.body().string()).path("suggestions");
                return json(HttpStatus.OK, suggestions.isArray() ? suggestions.toString() : "[]");
            }
            log.warn("Smarty address search failed with status {}", response.code());
        } catch (IOException e) {
            log.warn("Smarty address search failed: {}", e.getClass().getSimpleName());
        }
        return json(HttpStatus.BAD_GATEWAY, "{\"error\":\"Address search is unavailable\"}");
    }

    private static ResponseEntity<String> json(HttpStatus status, String body) {
        return ResponseEntity.status(status).contentType(MediaType.APPLICATION_JSON).body(body);
    }
}
