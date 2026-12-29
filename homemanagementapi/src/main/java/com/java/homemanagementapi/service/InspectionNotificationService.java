package com.java.homemanagementapi.service;

import com.java.homemanagementapi.model.Inspection;
import com.java.homemanagementapi.model.User;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Service;
import org.springframework.web.util.HtmlUtils;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.Arrays;
import java.util.List;
import java.util.Locale;
import java.util.stream.Collectors;

/** Tells the customer and the admin about scheduled inspections, and the admin about deleted accounts. */
@Service
public class InspectionNotificationService {

    private static final Logger log = LoggerFactory.getLogger(InspectionNotificationService.class);
    private static final DateTimeFormatter DATE_FORMAT =
            DateTimeFormatter.ofPattern("EEE, MMM d, yyyy", Locale.US);

    private final EmailService emailService;
    private final VonageService vonageService;
    private final String adminEmail;
    private final String adminPhone;

    public InspectionNotificationService(EmailService emailService, VonageService vonageService,
                                         @Value("${app.mail.admin-email:}") String adminEmail,
                                         @Value("${app.sms.admin-phone:}") String adminPhone) {
        this.emailService = emailService;
        this.vonageService = vonageService;
        this.adminEmail = adminEmail;
        this.adminPhone = adminPhone;
    }

    /** Runs in the background, so a slow or failed message never affects the booking. */
    @Async
    public void sendScheduled(Inspection inspection, User user) {
        String date = formatDate(inspection.getScheduledDate());
        // A plain hyphen keeps the text in the standard SMS alphabet, which costs fewer segments
        String time = text(inspection.getTimeSlot()).replace('–', '-');
        String address = text(inspection.getPropertyAddress());

        sendEmail(user.getEmail(), "Your inspection is scheduled - " + date,
                emailBody("Your inspection is scheduled", "Thank you for booking with HandyNeighbour.",
                        inspection, date, null));
        sendEmail(adminEmail, "New inspection scheduled - " + date,
                emailBody("New inspection scheduled", "A customer has booked an inspection.",
                        inspection, date, user));

        sendSms(user.getPhoneNumber(), String.format(
                "HandyNeighbour: Your inspection is scheduled for %s, %s at %s.", date, time, address));
        sendSms(adminPhone, String.format(
                "HandyNeighbour: New inspection booked by %s for %s, %s at %s.",
                text(user.getName()), date, time, address));
    }

    /** Lists the visits to call off, but not who the customer was, as they asked to be forgotten. */
    @Async
    public void sendAccountDeleted(List<Inspection> cancelled) {
        StringBuilder visits = new StringBuilder();
        for (Inspection inspection : cancelled) {
            StringBuilder rows = new StringBuilder();
            row(rows, "Property", inspection.getPropertyAddress());
            row(rows, "Date", formatDate(inspection.getScheduledDate()));
            row(rows, "Time", inspection.getTimeSlot());
            row(rows, "Inspection", formatTypes(inspection.getInspectionTypes()));
            visits.append("<table style=\"border-collapse: collapse; width: 100%; max-width: 500px; ")
                    .append("margin-bottom: 16px;\">").append(rows).append("</table>");
        }
        String summary = cancelled.isEmpty()
                ? "They had no upcoming inspections, so there is nothing to do."
                : "These upcoming inspections were cancelled. Please don't send anyone:";
        sendEmail(adminEmail, "Account deleted - inspections cancelled: " + cancelled.size(), """
                <html>
                <body style="font-family: Arial, sans-serif;">
                    <h2 style="color: #2c3e50;">A customer deleted their account</h2>
                    <p>%s</p>
                    %s
                </body>
                </html>
                """.formatted(summary, visits));
    }

    private void sendEmail(String to, String subject, String body) {
        if (to == null || to.isBlank()) return;
        try {
            emailService.sendHtmlEmail(to, subject, body);
            log.info("Inspection email sent");
        } catch (Exception e) {
            log.error("Failed to send inspection email: {}", e.getMessage());
        }
    }

    private void sendSms(String phone, String message) {
        String to = toInternational(phone);
        if (to == null) {
            log.warn("Inspection text skipped: phone number missing or invalid");
            return;
        }
        try {
            vonageService.sendSms(to, message);
        } catch (Exception e) {
            log.error("Failed to send inspection text: {}", e.getMessage());
        }
    }

    /** Customers type numbers freely, e.g. "(512) 555-0100". Ten digits are treated as a US number. */
    static String toInternational(String phone) {
        if (phone == null) return null;
        String digits = phone.replaceAll("\\D", "");
        if (phone.trim().startsWith("+")) {
            return digits.length() >= 8 && digits.length() <= 15 ? digits : null;
        }
        if (digits.length() == 10) return "1" + digits;
        return digits.length() == 11 && digits.startsWith("1") ? digits : null;
    }

    private static String formatDate(String date) {
        try {
            return LocalDate.parse(text(date)).format(DATE_FORMAT);
        } catch (DateTimeParseException e) {
            return text(date);
        }
    }

    /** "pest-control,hvac" becomes "Pest Control, HVAC". */
    private static String formatTypes(String types) {
        return Arrays.stream(text(types).split(","))
                .filter(type -> !type.isBlank())
                .map(type -> type.equals("hvac") ? "HVAC" : Arrays.stream(type.split("-"))
                        .filter(word -> !word.isEmpty())
                        .map(word -> Character.toUpperCase(word.charAt(0)) + word.substring(1))
                        .collect(Collectors.joining(" ")))
                .collect(Collectors.joining(", "));
    }

    private static String emailBody(String heading, String intro, Inspection inspection, String date, User customer) {
        StringBuilder rows = new StringBuilder();
        if (customer != null) {
            row(rows, "Customer", customer.getName());
            row(rows, "Email", customer.getEmail());
            row(rows, "Phone", customer.getPhoneNumber());
        }
        row(rows, "Property", inspection.getPropertyAddress());
        row(rows, "Date", date);
        row(rows, "Time", inspection.getTimeSlot());
        row(rows, "Inspection", formatTypes(inspection.getInspectionTypes()));
        row(rows, "Notes", inspection.getNotes());

        return """
                <html>
                <body style="font-family: Arial, sans-serif;">
                    <h2 style="color: #2c3e50;">%s</h2>
                    <p>%s</p>
                    <table style="border-collapse: collapse; width: 100%%; max-width: 500px;">%s</table>
                    <p style="margin-top: 20px;">Questions or changes? Contact us at
                        <a href="mailto:aneighbouratx@gmail.com">aneighbouratx@gmail.com</a>.</p>
                    <p style="margin-top: 20px; color: #7f8c8d; font-size: 12px;">
                        This is an automated message from HandyNeighbour Home Management.</p>
                </body>
                </html>
                """.formatted(heading, intro, rows);
    }

    private static void row(StringBuilder rows, String label, String value) {
        if (value == null || value.isBlank()) return;
        rows.append("<tr><td style=\"padding: 8px; border: 1px solid #ddd; font-weight: bold;\">")
                .append(label)
                .append("</td><td style=\"padding: 8px; border: 1px solid #ddd;\">")
                .append(HtmlUtils.htmlEscape(value, "UTF-8"))
                .append("</td></tr>");
    }

    private static String text(String value) {
        return value == null ? "" : value;
    }
}
