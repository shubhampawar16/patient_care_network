// ============================================
// FIX FOR INDEX CONFLICT
// ============================================
// Run this FIRST to drop existing indexes that conflict with constraints
// Then create constraints, then create remaining indexes

// Drop indexes that conflict with constraints
DROP INDEX patient_id_index IF EXISTS;
DROP INDEX patient_insurance_index IF EXISTS;
DROP INDEX doctor_id_index IF EXISTS;
DROP INDEX hospital_id_index IF EXISTS;
DROP INDEX department_id_index IF EXISTS;
DROP INDEX disease_id_index IF EXISTS;
DROP INDEX disease_icd10_index IF EXISTS;
DROP INDEX medication_id_index IF EXISTS;
DROP INDEX appointment_id_index IF EXISTS;
DROP INDEX labtest_id_index IF EXISTS;
DROP INDEX admission_id_index IF EXISTS;

// ============================================
// CREATE CONSTRAINTS FOR DATA INTEGRITY
// ============================================
// Note: Creating unique constraints automatically creates indexes

// Patient constraints
CREATE CONSTRAINT patient_id_unique IF NOT EXISTS
FOR (p:Patient) REQUIRE p.id IS UNIQUE;

CREATE CONSTRAINT patient_insurance_unique IF NOT EXISTS
FOR (p:Patient) REQUIRE p.insuranceId IS UNIQUE;

// Doctor constraints
CREATE CONSTRAINT doctor_id_unique IF NOT EXISTS
FOR (d:Doctor) REQUIRE d.id IS UNIQUE;

CREATE CONSTRAINT doctor_license_unique IF NOT EXISTS
FOR (d:Doctor) REQUIRE d.licenseNumber IS UNIQUE;

// Hospital constraints
CREATE CONSTRAINT hospital_id_unique IF NOT EXISTS
FOR (h:Hospital) REQUIRE h.id IS UNIQUE;

// Department constraints
CREATE CONSTRAINT department_id_unique IF NOT EXISTS
FOR (d:Department) REQUIRE d.id IS UNIQUE;

// Disease constraints
CREATE CONSTRAINT disease_id_unique IF NOT EXISTS
FOR (d:Disease) REQUIRE d.id IS UNIQUE;

CREATE CONSTRAINT disease_icd10_unique IF NOT EXISTS
FOR (d:Disease) REQUIRE d.icd10 IS UNIQUE;

// Medication constraints
CREATE CONSTRAINT medication_id_unique IF NOT EXISTS
FOR (m:Medication) REQUIRE m.id IS UNIQUE;

// Appointment constraints
CREATE CONSTRAINT appointment_id_unique IF NOT EXISTS
FOR (a:Appointment) REQUIRE a.id IS UNIQUE;

// Lab Test constraints
CREATE CONSTRAINT labtest_id_unique IF NOT EXISTS
FOR (l:LabTest) REQUIRE l.id IS UNIQUE;

// Admission constraints
CREATE CONSTRAINT admission_id_unique IF NOT EXISTS
FOR (a:Admission) REQUIRE a.id IS UNIQUE;

// Verify constraints were created
SHOW CONSTRAINTS;
