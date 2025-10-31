// ============================================
// CREATE INDEXES FOR PERFORMANCE
// ============================================
// Run this after creating the schema
// Indexes improve query performance on frequently searched properties

// Patient Indexes
CREATE INDEX patient_id_index IF NOT EXISTS FOR (p:Patient) ON (p.id);
CREATE INDEX patient_name_index IF NOT EXISTS FOR (p:Patient) ON (p.name);
CREATE INDEX patient_dob_index IF NOT EXISTS FOR (p:Patient) ON (p.dob);
CREATE INDEX patient_insurance_index IF NOT EXISTS FOR (p:Patient) ON (p.insuranceId);

// Doctor Indexes
CREATE INDEX doctor_id_index IF NOT EXISTS FOR (d:Doctor) ON (d.id);
CREATE INDEX doctor_specialty_index IF NOT EXISTS FOR (d:Doctor) ON (d.specialty);
CREATE INDEX doctor_name_index IF NOT EXISTS FOR (d:Doctor) ON (d.name);

// Hospital Indexes
CREATE INDEX hospital_id_index IF NOT EXISTS FOR (h:Hospital) ON (h.id);
CREATE INDEX hospital_name_index IF NOT EXISTS FOR (h:Hospital) ON (h.name);

// Department Indexes
CREATE INDEX department_id_index IF NOT EXISTS FOR (d:Department) ON (d.id);
CREATE INDEX department_name_index IF NOT EXISTS FOR (d:Department) ON (d.name);

// Disease Indexes
CREATE INDEX disease_id_index IF NOT EXISTS FOR (d:Disease) ON (d.id);
CREATE INDEX disease_icd10_index IF NOT EXISTS FOR (d:Disease) ON (d.icd10);
CREATE INDEX disease_category_index IF NOT EXISTS FOR (d:Disease) ON (d.category);

// Medication Indexes
CREATE INDEX medication_id_index IF NOT EXISTS FOR (m:Medication) ON (m.id);
CREATE INDEX medication_name_index IF NOT EXISTS FOR (m:Medication) ON (m.name);
CREATE INDEX medication_generic_index IF NOT EXISTS FOR (m:Medication) ON (m.genericName);

// Appointment Indexes
CREATE INDEX appointment_id_index IF NOT EXISTS FOR (a:Appointment) ON (a.id);
CREATE INDEX appointment_date_index IF NOT EXISTS FOR (a:Appointment) ON (a.date);
CREATE INDEX appointment_status_index IF NOT EXISTS FOR (a:Appointment) ON (a.status);

// Lab Test Indexes
CREATE INDEX labtest_id_index IF NOT EXISTS FOR (l:LabTest) ON (l.id);
CREATE INDEX labtest_code_index IF NOT EXISTS FOR (l:LabTest) ON (l.code);
CREATE INDEX labtest_date_index IF NOT EXISTS FOR (l:LabTest) ON (l.date);

// Admission Indexes
CREATE INDEX admission_id_index IF NOT EXISTS FOR (a:Admission) ON (a.id);
CREATE INDEX admission_date_index IF NOT EXISTS FOR (a:Admission) ON (a.admissionDate);

// Full-text indexes for searching by name/description
CREATE FULLTEXT INDEX patient_fulltext IF NOT EXISTS 
FOR (p:Patient) ON EACH [p.name, p.address];

CREATE FULLTEXT INDEX doctor_fulltext IF NOT EXISTS 
FOR (d:Doctor) ON EACH [d.name, d.specialty, d.education];

CREATE FULLTEXT INDEX disease_fulltext IF NOT EXISTS 
FOR (d:Disease) ON EACH [d.name, d.description];

CREATE FULLTEXT INDEX medication_fulltext IF NOT EXISTS 
FOR (m:Medication) ON EACH [m.name, m.genericName, m.brandName];

// Verify indexes
SHOW INDEXES;
