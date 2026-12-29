package com.java.homemanagementapi.service;

import com.java.homemanagementapi.model.Inspection;
import com.java.homemanagementapi.model.User;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

class InspectionNotificationServiceTest {

    private final EmailService email = mock(EmailService.class);
    private final VonageService sms = mock(VonageService.class);
    private final InspectionNotificationService service =
            new InspectionNotificationService(email, sms, "admin@example.com", "+15125550199");
    private final User user = new User();
    private final Inspection inspection = new Inspection();

    @BeforeEach
    void setUp() {
        user.setName("Pat Doe");
        user.setEmail("pat@example.com");
        user.setPhoneNumber("(512) 555-0100");
        inspection.setPropertyAddress("1 Main St, Austin, TX 78701");
        inspection.setScheduledDate("2027-01-05");
        inspection.setTimeSlot("9:00 AM – 12:00 PM");
        inspection.setInspectionTypes("pest-control,hvac");
        inspection.setNotes("<b>Gate code</b>");
    }

    @Test
    void notifiesCustomerAndAdmin() throws Exception {
        service.sendScheduled(inspection, user);

        ArgumentCaptor<String> body = ArgumentCaptor.forClass(String.class);
        verify(email).sendHtmlEmail(eq("pat@example.com"), contains("Tue, Jan 5, 2027"), body.capture());
        assertTrue(body.getValue().contains("Pest Control, HVAC"));
        assertTrue(body.getValue().contains("&lt;b&gt;Gate code&lt;/b&gt;"));
        verify(email).sendHtmlEmail(eq("admin@example.com"), anyString(), contains("Pat Doe"));
        verify(sms).sendSms("15125550100",
                "HandyNeighbour: Your inspection is scheduled for Tue, Jan 5, 2027, 9:00 AM - 12:00 PM at 1 Main St, Austin, TX 78701.");
        verify(sms).sendSms(eq("15125550199"), contains("Pat Doe"));
    }

    @Test
    void oneFailureDoesNotStopTheOthers() throws Exception {
        doThrow(new RuntimeException("mail down")).when(email).sendHtmlEmail(anyString(), anyString(), anyString());
        when(sms.sendSms(anyString(), anyString())).thenThrow(new RuntimeException("sms down"));

        assertDoesNotThrow(() -> service.sendScheduled(inspection, user));
        verify(email, times(2)).sendHtmlEmail(anyString(), anyString(), anyString());
        verify(sms, times(2)).sendSms(anyString(), anyString());
    }

    @Test
    void convertsPhoneNumbers() {
        assertEquals("15125550100", InspectionNotificationService.toInternational("512-555-0100"));
        assertEquals("15125550100", InspectionNotificationService.toInternational("1 512 555 0100"));
        assertEquals("447700900123", InspectionNotificationService.toInternational("+44 7700 900123"));
        assertNull(InspectionNotificationService.toInternational("555-0100"));
        assertNull(InspectionNotificationService.toInternational(null));
    }
}
