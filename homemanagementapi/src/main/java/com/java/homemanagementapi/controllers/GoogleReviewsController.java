package com.java.homemanagementapi.controllers;

import okhttp3.OkHttpClient;
import okhttp3.Request;
import okhttp3.Response;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/reviews")
public class GoogleReviewsController {

    @Value("${google.places.api.key}")
    private String apiKey;

    @Value("${google.places.place-id}")
    private String placeId;

    private final OkHttpClient httpClient = new OkHttpClient();

    @GetMapping("/google")
    public ResponseEntity<String> getGoogleReviews() {
        String url = "https://maps.googleapis.com/maps/api/place/details/json"
                + "?place_id=" + placeId
                + "&fields=rating,user_ratings_total,reviews"
                + "&reviews_sort=newest"
                + "&key=" + apiKey;

        try {
            Request request = new Request.Builder().url(url).get().build();
            try (Response response = httpClient.newCall(request).execute()) {
                if (!response.isSuccessful() || response.body() == null) {
                    return ResponseEntity.status(502).body("{\"error\":\"Failed to fetch reviews\"}");
                }
                return ResponseEntity.ok()
                        .header("Content-Type", "application/json")
                        .body(response.body().string());
            }
        } catch (Exception e) {
            return ResponseEntity.status(500).body("{\"error\":\"" + e.getMessage() + "\"}");
        }
    }
}
