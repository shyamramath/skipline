package com.java.homemanagementapi;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.java.homemanagementapi.model.Inspection;
import com.java.homemanagementapi.model.MobileSession;
import com.java.homemanagementapi.model.Owner;
import com.java.homemanagementapi.model.User;
import com.java.homemanagementapi.repository.HomeRepository;
import com.java.homemanagementapi.repository.InspectionRepository;
import com.java.homemanagementapi.repository.MobileSessionRepository;
import com.java.homemanagementapi.repository.UserRepository;
import com.java.homemanagementapi.service.EmailService;
import com.java.homemanagementapi.service.VonageService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.security.oauth2.jwt.BadJwtException;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.util.ReflectionTestUtils;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.context.WebApplicationContext;

import jakarta.servlet.Filter;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

/** Runs the whole login against an in-memory database, with only Google's signature check replaced. */
@SpringBootTest(properties = {
        "spring.datasource.url=jdbc:h2:mem:mobileauth;MODE=MySQL;NON_KEYWORDS=USER,YEAR,VALUE",
        "spring.datasource.driver-class-name=org.h2.Driver",
        "spring.datasource.username=sa",
        "spring.datasource.password=",
        "spring.jpa.hibernate.ddl-auto=create-drop",
        "spring.jpa.properties.hibernate.dialect=org.hibernate.dialect.H2Dialect",
        "google.sign-in.client-ids=web-client,ios-client"
})
class MobileAuthTest {

    @Autowired WebApplicationContext context;
    @Autowired @Qualifier("springSecurityFilterChain") Filter security;
    @Autowired MobileSessionRepository sessions;
    @Autowired UserRepository users;
    @Autowired HomeRepository homes;
    @Autowired InspectionRepository inspections;
    @MockitoBean JwtDecoder googleTokenDecoder;
    @MockitoBean EmailService emailService; // saving a home must not send real messages
    @MockitoBean VonageService vonageService;

    MockMvc mvc;

    @BeforeEach
    void setUp() {
        sessions.deleteAll();
        inspections.deleteAll();
        homes.deleteAll();
        users.deleteAll();
        mvc = MockMvcBuilders.webAppContextSetup(context).addFilters(security).build();
    }

    private void googleReturns(String issuer, String audience, boolean verified) {
        when(googleTokenDecoder.decode("google-token")).thenReturn(Jwt.withTokenValue("google-token")
                .header("alg", "RS256").subject("google-1").audience(List.of(audience))
                .claim("iss", issuer).claim("email", "pat@example.com").claim("name", "Pat Doe")
                .claim("email_verified", verified).build());
    }

    private ResultActions signIn() throws Exception {
        return mvc.perform(post("/auth/mobile/google").contentType(MediaType.APPLICATION_JSON)
                .content("{\"idToken\":\"google-token\"}"));
    }

    private ResultActions myHomes(String token) throws Exception {
        return mvc.perform(get("/home/myhomes").accept(MediaType.APPLICATION_JSON)
                .header("Authorization", "Bearer " + token));
    }

    private String signInForToken() throws Exception {
        googleReturns("https://accounts.google.com", "ios-client", true);
        String body = signIn().andExpect(status().isOk())
                .andExpect(jsonPath("$.email").value("pat@example.com"))
                .andReturn().getResponse().getContentAsString();
        return new ObjectMapper().readTree(body).get("token").asText();
    }

    @Test
    void signsInUsesTheApiAndSignsOut() throws Exception {
        String token = signInForToken();
        myHomes(token).andExpect(status().isOk()).andExpect(content().json("[]"));
        assertNotEquals(token, sessions.findAll().get(0).getTokenHash());

        mvc.perform(post("/auth/mobile/logout").header("Authorization", "Bearer " + token))
                .andExpect(status().isNoContent());
        myHomes(token).andExpect(status().isUnauthorized());
    }

    @Test
    void signingInTwiceKeepsOneUser() throws Exception {
        assertNotEquals(signInForToken(), signInForToken());
        assertEquals(1, users.count());
        assertEquals(2, sessions.count());
    }

    @Test
    void rejectsTokensNotMeantForUs() throws Exception {
        googleReturns("https://accounts.google.com", "another-app", true);
        signIn().andExpect(status().isUnauthorized());
        googleReturns("https://evil.example.com", "ios-client", true);
        signIn().andExpect(status().isUnauthorized());
        googleReturns("https://accounts.google.com", "ios-client", false);
        signIn().andExpect(status().isUnauthorized());
        when(googleTokenDecoder.decode("google-token")).thenThrow(new BadJwtException("bad signature"));
        signIn().andExpect(status().isUnauthorized());
        assertEquals(0, users.count());
    }

    private ResultActions details(String assessorId, String token) throws Exception {
        return mvc.perform(get("/home/details/" + assessorId).accept(MediaType.APPLICATION_JSON)
                .header("Authorization", "Bearer " + token));
    }

    private void saveHome(String assessorId, User owner) {
        Home home = new Home();
        home.setAssessorID(assessorId);
        home.setUser(owner);
        homes.save(home);
    }

    @Test
    void homesAreOnlyShownToTheirOwner() throws Exception {
        String token = signInForToken();
        User other = new User();
        other.setEmail("other@example.com");
        other.setGoogleId("google-2");
        saveHome("MINE", users.findByEmail("pat@example.com").orElseThrow());
        saveHome("THEIRS", users.save(other));

        details("MINE", token).andExpect(status().isOk())
                .andExpect(jsonPath("$.assessorID").value("MINE"))
                .andExpect(jsonPath("$.user").doesNotExist());
        details("THEIRS", token).andExpect(status().isNotFound());
        details("MINE", "made-up").andExpect(status().isUnauthorized());
        mvc.perform(get("/home/fetchall").accept(MediaType.APPLICATION_JSON)).andExpect(status().isUnauthorized());
        myHomes(token).andExpect(jsonPath("$.length()").value(1)).andExpect(jsonPath("$[0].user").doesNotExist());
    }

    @Test
    void savingCannotOverwriteAnotherHome() throws Exception {
        String token = signInForToken();
        User other = new User();
        other.setEmail("other@example.com");
        other.setGoogleId("google-2");
        saveHome("THEIRS", users.save(other));
        Long theirId = homes.findByAssessorID("THEIRS").orElseThrow().getDbId();

        mvc.perform(post("/home/save").contentType(MediaType.APPLICATION_JSON)
                .header("Authorization", "Bearer " + token)
                .content("{\"dbId\":" + theirId + ",\"assessorID\":\"NEW\"}")).andExpect(status().isOk());

        assertEquals("THEIRS", homes.findById(theirId).orElseThrow().getAssessorID());
        assertEquals(1, homes.findByUserEmail("other@example.com").size());
        assertEquals(1, homes.findByUserEmail("pat@example.com").size());
    }

    @Test
    void savingAHomeWithoutAnAssessorIdIsRejected() throws Exception {
        String token = signInForToken();

        for (String body : List.of("{}", "{\"assessorID\":null}", "{\"assessorID\":\"  \"}")) {
            mvc.perform(post("/home/save").contentType(MediaType.APPLICATION_JSON)
                            .header("Authorization", "Bearer " + token)
                            .content(body))
                    .andExpect(status().isBadRequest())
                    .andExpect(content().string("This home can't be saved because its property record has no assessor ID."));
        }

        assertEquals(0, homes.count());
    }

    @Test
    void savedHomesKeepTheirOwnerDetails() throws Exception {
        String token = signInForToken();

        mvc.perform(post("/home/save").contentType(MediaType.APPLICATION_JSON)
                .header("Authorization", "Bearer " + token)
                .content("""
                        {"assessorID":"NEW","city":"Austin","owner":{"names":["Pat Doe","Sam Doe"],
                         "mailingAddress":{"formattedAddress":"1 Main St, Dallas, TX 75001","city":"Dallas"}}}
                        """)).andExpect(status().isOk());

        details("NEW", token).andExpect(status().isOk())
                .andExpect(jsonPath("$.city").value("Austin"))
                .andExpect(jsonPath("$.owner.names[0]").value("Pat Doe"))
                .andExpect(jsonPath("$.owner.names[1]").value("Sam Doe"))
                .andExpect(jsonPath("$.owner.mailingAddress.city").value("Dallas"))
                .andExpect(jsonPath("$.owner.mailingAddress.formattedAddress").value("1 Main St, Dallas, TX 75001"));
    }

    @Test
    void homesSavedWithOnlyTheFirstOwnerNameStillShowIt() throws Exception {
        String token = signInForToken();
        Home home = new Home();
        home.setAssessorID("OLD");
        home.setUser(users.findByEmail("pat@example.com").orElseThrow());
        Owner owner = new Owner();
        owner.setOwnerName("Pat Doe");
        home.setOwner(owner);
        homes.save(home);

        details("OLD", token).andExpect(jsonPath("$.owner.names[0]").value("Pat Doe"));
    }

    @Test
    void savedHomesKeepTheirTaxHistory() throws Exception {
        String token = signInForToken();

        mvc.perform(post("/home/save").contentType(MediaType.APPLICATION_JSON)
                .header("Authorization", "Bearer " + token)
                .content("""
                        {"assessorID":"NEW",
                         "taxAssessments":{"2022":{"year":2022,"value":500,"land":100,"improvements":400},
                                           "2023":{"year":2023,"value":600,"land":150,"improvements":450}},
                         "propertyTaxes":{"2023":{"year":2023,"total":8471}}}
                        """)).andExpect(status().isOk());

        details("NEW", token).andExpect(status().isOk())
                .andExpect(jsonPath("$.taxAssessments['2022'].value").value(500))
                .andExpect(jsonPath("$.taxAssessments['2023'].land").value(150))
                .andExpect(jsonPath("$.taxAssessments['2023'].improvements").value(450))
                .andExpect(jsonPath("$.propertyTaxes['2023'].total").value(8471));
    }

    private ResultActions book(String assessorId, String token) throws Exception {
        return mvc.perform(post("/inspection/schedule").contentType(MediaType.APPLICATION_JSON)
                .header("Authorization", "Bearer " + token)
                .content("{\"assessorId\":\"" + assessorId + "\"}"));
    }

    @Test
    void inspectionsCanOnlyBeBookedForOwnHomes() throws Exception {
        String token = signInForToken();
        User other = new User();
        other.setEmail("other@example.com");
        other.setGoogleId("google-2");
        saveHome("MINE", users.findByEmail("pat@example.com").orElseThrow());
        saveHome("THEIRS", users.save(other));

        book("THEIRS", token).andExpect(status().isBadRequest());
        assertEquals(0, inspections.count());
        book("MINE", token).andExpect(status().isOk());
        assertEquals(1, inspections.count());
    }

    private Long saveInspection(User user, Home home, LocalDate date, String status) {
        Inspection inspection = new Inspection();
        inspection.setUser(user);
        inspection.setHome(home);
        inspection.setPropertyAddress("1 Main St");
        inspection.setScheduledDate(date.toString());
        inspection.setStatus(status);
        inspection.setNotes("Call Pat on 512 555 0100");
        return inspections.save(inspection).getId();
    }

    private ResultActions deleteAccount(String token) throws Exception {
        return mvc.perform(delete("/user").accept(MediaType.APPLICATION_JSON)
                .header("Authorization", "Bearer " + token));
    }

    @Test
    void deletingAnAccountKeepsOnlyAnonymousInspections() throws Exception {
        String token = signInForToken();
        String otherPhone = signInForToken();
        User pat = users.findByEmail("pat@example.com").orElseThrow();
        User other = new User();
        other.setEmail("other@example.com");
        other.setGoogleId("google-2");
        other = users.save(other);
        saveHome("MINE", pat);
        saveHome("THEIRS", other);
        Home mine = homes.findByAssessorID("MINE").orElseThrow();
        Home theirs = homes.findByAssessorID("THEIRS").orElseThrow();
        LocalDate soon = LocalDate.now().plusDays(7);
        Long upcoming = saveInspection(pat, mine, soon, "SCHEDULED");
        Long past = saveInspection(pat, mine, soon.minusDays(30), "COMPLETED");
        Long missed = saveInspection(pat, mine, soon.minusDays(30), "SCHEDULED");
        Long theirVisit = saveInspection(other, theirs, soon, "SCHEDULED");
        Long theirVisitToMine = saveInspection(other, mine, soon, "SCHEDULED");

        deleteAccount("made-up").andExpect(status().isUnauthorized());
        assertEquals(2, users.count());
        deleteAccount(token).andExpect(status().isNoContent());

        assertTrue(users.findByEmail("pat@example.com").isEmpty());
        assertEquals(List.of("THEIRS"), homes.findAll().stream().map(Home::getAssessorID).toList());
        assertEquals(0, sessions.count());
        myHomes(otherPhone).andExpect(status().isUnauthorized());

        assertEquals("CANCELLED", inspections.findById(upcoming).orElseThrow().getStatus());
        assertEquals("COMPLETED", inspections.findById(past).orElseThrow().getStatus());
        assertEquals("SCHEDULED", inspections.findById(missed).orElseThrow().getStatus());
        for (Long id : List.of(upcoming, past, missed)) {
            Inspection kept = inspections.findById(id).orElseThrow();
            assertNull(kept.getUser());
            assertNull(kept.getHome());
            assertNull(kept.getNotes());
            assertEquals("1 Main St", kept.getPropertyAddress());
        }

        // Nobody else's visits change, except that a deleted home is unlinked
        assertEquals(2, inspections.findByUserEmailOrderByCreatedAtDesc("other@example.com").size());
        assertNotNull(inspections.findById(theirVisit).orElseThrow().getHome());
        assertNull(inspections.findById(theirVisitToMine).orElseThrow().getHome());
        assertEquals("SCHEDULED", inspections.findById(theirVisitToMine).orElseThrow().getStatus());

        verify(emailService, timeout(5000)).sendHtmlEmail(anyString(), contains("cancelled: 1"),
                argThat((String body) -> body.contains("1 Main St") && !body.contains("Pat")));
    }

    @Test
    void canSignUpAgainAfterDeleting() throws Exception {
        deleteAccount(signInForToken()).andExpect(status().isNoContent());
        myHomes(signInForToken()).andExpect(status().isOk()).andExpect(content().json("[]"));
        assertEquals(1, users.count());
    }

    @Test
    void rejectsUnknownAndExpiredTokens() throws Exception {
        myHomes("made-up").andExpect(status().isUnauthorized());

        String token = signInForToken();
        MobileSession session = sessions.findAll().get(0);
        ReflectionTestUtils.setField(session, "expiresAt", Instant.now().minusSeconds(1));
        sessions.save(session);
        myHomes(token).andExpect(status().isUnauthorized());
    }
}
