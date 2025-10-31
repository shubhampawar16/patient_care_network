// ============================================
// CREATE CONSTRAINTS FOR DATA INTEGRITY
// ============================================
// Run this after creating indexes
// Constraints ensure data uniqueness and integrity

// Unique constraints ensure no duplicate IDs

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

// Node existence constraints (ensure critical properties exist)
// Note: These require Neo4j Enterprise Edition
// Uncomment if you have Enterprise Edition

// CREATE CONSTRAINT patient_name_exists IF NOT EXISTS
// FOR (p:Patient) REQUIRE p.name IS NOT NULL;

// CREATE CONSTRAINT patient_dob_exists IF NOT EXISTS
// FOR (p:Patient) REQUIRE p.dob IS NOT NULL;

// CREATE CONSTRAINT doctor_name_exists IF NOT EXISTS
// FOR (d:Doctor) REQUIRE d.name IS NOT NULL;

// CREATE CONSTRAINT doctor_specialty_exists IF NOT EXISTS
// FOR (d:Doctor) REQUIRE d.specialty IS NOT NULL;

// Verify constraints
SHOW CONSTRAINTS;
