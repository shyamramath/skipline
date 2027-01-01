package com.java.homemanagementapi;

import com.fasterxml.jackson.annotation.JsonIgnore;
import com.fasterxml.jackson.annotation.JsonProperty;
import com.java.homemanagementapi.model.Features;
import com.java.homemanagementapi.model.Owner;
import com.java.homemanagementapi.model.PropertyTax;
import com.java.homemanagementapi.model.TaxAssessment;
import com.java.homemanagementapi.model.User;
import com.java.homemanagementapi.model.YearlyJsonConverter;
import jakarta.persistence.*;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.sql.Types;
import java.util.Map;

@Entity
@Table(name = "homes")
@Data
@NoArgsConstructor
public class Home {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @JsonProperty(access = JsonProperty.Access.READ_ONLY) // a caller could otherwise overwrite any home
    private Long dbId;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_email", referencedColumnName = "email")
    @JsonIgnore // personal details, and never to be set by the caller
    private User user;

    @JsonProperty("id")
    private String id;

    @JsonProperty("formattedAddress")
    private String formattedAddress;

    @JsonProperty("addressLine1")
    private String addressLine1;

    @JsonProperty("addressLine2")
    private String addressLine2;

    @JsonProperty("city")
    private String city;

    @JsonProperty("state")
    private String state;

    @JsonProperty("stateFips")
    private String stateFips;

    @JsonProperty("zipCode")
    private String zipCode;

    @JsonProperty("county")
    private String county;

    @JsonProperty("countyFips")
    private String countyFips;

    @JsonProperty("latitude")
    private Double latitude;

    @JsonProperty("longitude")
    private Double longitude;

    @JsonProperty("propertyType")
    private String propertyType;

    @JsonProperty("bedrooms")
    private Integer bedrooms;

    @JsonProperty("bathrooms")
    private Double bathrooms;

    @JsonProperty("squareFootage")
    private Integer squareFootage;

    @JsonProperty("lotSize")
    private Integer lotSize;

    @JsonProperty("yearBuilt")
    private Integer yearBuilt;

    @JsonProperty("assessorID")
    private String assessorID;

    @Column(length = 1000)
    @JsonProperty("legalDescription")
    private String legalDescription;

    @JsonProperty("subdivision")
    private String subdivision;

    @JsonProperty("lastSaleDate")
    private String lastSaleDate;

    @Embedded
    @JsonProperty("features")
    private Features features;

    @Column(name = "tax_assessments", columnDefinition = "text")
    @Convert(converter = YearlyJsonConverter.TaxAssessmentsConverter.class)
    @JsonProperty("taxAssessments")
    private Map<String, TaxAssessment> taxAssessments;

    @Column(name = "property_taxes", columnDefinition = "text")
    @Convert(converter = YearlyJsonConverter.PropertyTaxesConverter.class)
    @JsonProperty("propertyTaxes")
    private Map<String, PropertyTax> propertyTaxes;

    @Embedded
    @JsonProperty("owner")
    private Owner owner;

    @JsonProperty("ownerOccupied")
    private Boolean ownerOccupied;

    // Without a length, Hibernate tries to shrink the column to 255 bytes at every startup
    @Column(name = "barcode", length = 65535)
    @org.hibernate.annotations.JdbcTypeCode(Types.BLOB)
    private byte[] barcode;
}
