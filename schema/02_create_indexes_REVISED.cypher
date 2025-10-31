// ============================================
// CREATE INDEXES FOR PERFORMANCE (REVISED)
// ============================================
// Run this AFTER creating constraints
// Only creates indexes for properties that DON'T have unique constraints
// (Unique constraints automatically create indexes)

// Patient Indexes (skip id and insuranceId - covered by constraints)
CREATE INDEX patient_name_index IF NOT EXISTS FOR (p:Patient) ON (p.name);
CREATE INDEX patient_dob_index IF NOT EXISTS FOR (p:Patient) ON (p.dob);
CREATE INDEX patient_age_index IF NOT EXISTS FOR (p:Patient) ON (p.age);
CREATE INDEX patient_gender_index IF NOT EXISTS FOR (p:Patient) ON (p.gender);
CREATE INDEX patient_bloodtype_index IF NOT EXISTS FOR (p:Patient) ON (p.bloodType);

// Doctor Indexes (skip id and licenseNumber - covered by constraints)
CREATE INDEX doctor_specialty_index IF NOT EXISTS FOR (d:Doctor) ON (d.specialty);
CREATE INDEX doctor_name_index IF NOT EXISTS FOR (d:Doctor) ON (d.name);

// Hospital Indexes (skip id - covered by constraint)
CREATE INDEX hospital_name_index IF NOT EXISTS FOR (h:Hospital) ON (h.name);
CREATE INDEX hospital_location_index IF NOT EXISTS FOR (h:Hospital) ON (h.location);

// Department Indexes (skip id - covered by constraint)
CREATE INDEX department_name_index IF NOT EXISTS FOR (d:Department) ON (d.name);

// Disease Indexes (skip id and icd10 - covered by constraints)
CREATE INDEX disease_name_index IF NOT EXISTS FOR (d:Disease) ON (d.name);
CREATE INDEX disease_category_index IF NOT EXISTS FOR (d:Disease) ON (d.category);
CREATE INDEX disease_chronic_index IF NOT EXISTS FOR (d:Disease) ON (d.chronic);

// Medication Indexes (skip id - covered by constraint)
CREATE INDEX medication_name_index IF NOT EXISTS FOR (m:Medication) ON (m.name);
CREATE INDEX medication_generic_index IF NOT EXISTS FOR (m:Medication) ON (m.genericName);
CREATE INDEX medication_type_index IF NOT EXISTS FOR (m:Medication) ON (m.type);

// Appointment Indexes (skip id - covered by constraint)
CREATE INDEX appointment_date_index IF NOT EXISTS FOR (a:Appointment) ON (a.date);
CREATE INDEX appointment_status_index IF NOT EXISTS FOR (a:Appointment) ON (a.status);

// Lab Test Indexes (skip id - covered by constraint)
CREATE INDEX labtest_code_index IF NOT EXISTS FOR (l:LabTest) ON (l.code);
CREATE INDEX labtest_date_index IF NOT EXISTS FOR (l:LabTest) ON (l.date);
CREATE INDEX labtest_status_index IF NOT EXISTS FOR (l:LabTest) ON (l.status);

// Admission Indexes (skip id - covered by constraint)
CREATE INDEX admission_date_index IF NOT EXISTS FOR (a:Admission) ON (a.admissionDate);
CREATE INDEX admission_status_index IF NOT EXISTS FOR (a:Admission) ON (a.status);

// Full-text indexes for searching by name/description
CREATE FULLTEXT INDEX patient_fulltext IF NOT EXISTS 
FOR (p:Patient) ON EACH [p.name, p.address];

CREATE FULLTEXT INDEX doctor_fulltext IF NOT EXISTS 
FOR (d:Doctor) ON EACH [d.name, d.specialty, d.education];

CREATE FULLTEXT INDEX disease_fulltext IF NOT EXISTS 
FOR (d:Disease) ON EACH [d.name, d.description];

CREATE FULLTEXT INDEX medication_fulltext IF NOT EXISTS 
FOR (m:Medication) ON EACH [m.name, m.genericName, m.brandName];

// Verify all indexes
SHOW INDEXES;
