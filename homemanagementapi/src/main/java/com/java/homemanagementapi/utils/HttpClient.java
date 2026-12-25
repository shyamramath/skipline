package com.java.homemanagementapi.utils;

import okhttp3.OkHttpClient;
import okhttp3.Request;
import okhttp3.Response;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

public class HttpClient {


    String apiEndpoint = "https://api.rentcast.io/v1/properties?address=";
    private final String apiKey;

    public HttpClient(String apiKey) {
        this.apiKey = apiKey;
    }

    /**
     *
     * @throws Exception
     */
    public Response fetchPropertyData(String address) throws Exception {
        String url = apiEndpoint + URLEncoder.encode(address, StandardCharsets.UTF_8);
        if(true) {
            OkHttpClient client = new OkHttpClient();
            Request request = new Request.Builder()
//                    .url("https://api.rentcast.io/v1/properties?address=5500%20Grand%20Lake%20Dr%2C%20San%20Antonio%2C%20TX%2C%2078244")
                    .url(url)
                    .get()
                    .addHeader("accept", "application/json")
                    .addHeader("X-Api-Key", apiKey)
                    .build();
            Response response = client.newCall(request).execute();
            return response;
        }
        return null;
    }
}
