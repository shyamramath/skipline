package com.java.homemanagementapi.model;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.persistence.AttributeConverter;
import jakarta.persistence.Converter;

import java.util.Map;

/** Stores tax records, keyed by year, as JSON in one column: they are only ever shown, never searched. */
public abstract class YearlyJsonConverter<T> implements AttributeConverter<Map<String, T>, String> {

    private static final ObjectMapper MAPPER = new ObjectMapper();

    private final TypeReference<Map<String, T>> type;

    protected YearlyJsonConverter(TypeReference<Map<String, T>> type) {
        this.type = type;
    }

    @Override
    public String convertToDatabaseColumn(Map<String, T> records) {
        try {
            return records == null ? null : MAPPER.writeValueAsString(records);
        } catch (JsonProcessingException e) {
            throw new IllegalArgumentException("Could not store the tax records", e);
        }
    }

    @Override
    public Map<String, T> convertToEntityAttribute(String column) {
        try {
            return column == null ? null : MAPPER.readValue(column, type);
        } catch (JsonProcessingException e) {
            throw new IllegalArgumentException("Could not read the stored tax records", e);
        }
    }

    @Converter
    public static class TaxAssessmentsConverter extends YearlyJsonConverter<TaxAssessment> {
        public TaxAssessmentsConverter() {
            super(new TypeReference<>() { });
        }
    }

    @Converter
    public static class PropertyTaxesConverter extends YearlyJsonConverter<PropertyTax> {
        public PropertyTaxesConverter() {
            super(new TypeReference<>() { });
        }
    }
}
