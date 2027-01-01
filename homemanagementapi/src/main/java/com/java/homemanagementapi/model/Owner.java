package com.java.homemanagementapi.model;

import com.fasterxml.jackson.annotation.JsonProperty;
import jakarta.persistence.AttributeConverter;
import jakarta.persistence.AttributeOverride;
import jakarta.persistence.Column;
import jakarta.persistence.Convert;
import jakarta.persistence.Converter;
import jakarta.persistence.Embeddable;
import jakarta.persistence.Embedded;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

@Embeddable
@Data
@NoArgsConstructor
public class Owner {

    @Column(name = "owner_name")
    private String ownerName;

    @Column(name = "owner_names", length = 1000)
    @Convert(converter = NamesConverter.class)
    @JsonProperty("names")
    private List<String> names;

    @Embedded
    @AttributeOverride(name = "id", column = @Column(name = "owner_mailing_id"))
    @AttributeOverride(name = "formattedAddress", column = @Column(name = "owner_mailing_formatted_address"))
    @AttributeOverride(name = "addressLine1", column = @Column(name = "owner_mailing_address_line1"))
    @AttributeOverride(name = "addressLine2", column = @Column(name = "owner_mailing_address_line2"))
    @AttributeOverride(name = "city", column = @Column(name = "owner_mailing_city"))
    @AttributeOverride(name = "state", column = @Column(name = "owner_mailing_state"))
    @AttributeOverride(name = "stateFips", column = @Column(name = "owner_mailing_state_fips"))
    @AttributeOverride(name = "zipCode", column = @Column(name = "owner_mailing_zip_code"))
    @JsonProperty("mailingAddress")
    private MailingAddress mailingAddress;

    /** Homes saved before all the names were stored have only the first one. */
    public List<String> getNames() {
        return names == null && ownerName != null ? List.of(ownerName) : names;
    }

    /** Stores the names in one column, one per line. */
    @Converter
    public static class NamesConverter implements AttributeConverter<List<String>, String> {

        @Override
        public String convertToDatabaseColumn(List<String> names) {
            return names == null || names.isEmpty() ? null : String.join("\n", names);
        }

        @Override
        public List<String> convertToEntityAttribute(String column) {
            return column == null ? null : List.of(column.split("\n"));
        }
    }
}
