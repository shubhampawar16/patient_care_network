// ============================================
// BASIC CYPHER QUERIES
// ============================================
// These queries demonstrate fundamental Cypher operations

// ============================================
// 1. SIMPLE RETRIEVAL QUERIES
// ============================================

// Get all patients
MATCH (p:Patient)
RETURN p.name, p.age, p.gender
LIMIT 10;

// Get all doctors
MATCH (d:Doctor)
RETURN d.name, d.specialty, d.yearsExperience
ORDER BY d.yearsExperience DESC;

// Get all hospitals
MATCH (h:Hospital)
RETURN h.name, h.location, h.totalBeds;

// Get all diseases
MATCH (d:Disease)
RETURN d.name, d.icd10, d.category
ORDER BY d.category, d.name;

// ============================================
// 2. FILTERING WITH WHERE
// ============================================

// Find patients older than 50
MATCH (p:Patient)
WHERE p.age > 50
RETURN p.name, p.age, p.dob
ORDER BY p.age DESC;

// Find female patients
MATCH (p:Patient)
WHERE p.gender = 'F'
RETURN p.name, p.age, p.bloodType;

// Find doctors with more than 15 years experience
MATCH (d:Doctor)
WHERE d.yearsExperience > 15
RETURN d.name, d.specialty, d.yearsExperience
ORDER BY d.yearsExperience DESC;

// Find chronic diseases
MATCH (d:Disease)
WHERE d.chronic = true
RETURN d.name, d.category, d.icd10;

// Find patients with specific blood type
MATCH (p:Patient)
WHERE p.bloodType = 'A+'
RETURN p.name, p.age, p.bloodType;

// ============================================
// 3. SIMPLE RELATIONSHIP QUERIES
// ============================================

// Find which doctor treats which patient
MATCH (p:Patient)-[:TREATED_BY]->(d:Doctor)
RETURN p.name AS Patient, d.name AS Doctor, d.specialty AS Specialty
LIMIT 10;

// Find patients diagnosed with specific disease
MATCH (p:Patient)-[:DIAGNOSED_WITH]->(dis:Disease {name: 'Hypertension'})
RETURN p.name, p.age;

// Find medications prescribed to a specific patient
MATCH (p:Patient {name: 'John Smith'})<-[:PRESCRIBED_TO]-(m:Medication)
RETURN m.name, m.genericName, m.dosageForm;

// Find where doctors work
MATCH (d:Doctor)-[:WORKS_IN]->(dept:Department)-[:LOCATED_IN]->(h:Hospital)
RETURN d.name AS Doctor, dept.name AS Department, h.name AS Hospital;

// ============================================
// 4. COUNTING AND AGGREGATION
// ============================================

// Count total patients
MATCH (p:Patient)
RETURN count(p) AS TotalPatients;

// Count patients by gender
MATCH (p:Patient)
RETURN p.gender, count(p) AS Count
ORDER BY Count DESC;

// Count patients by blood type
MATCH (p:Patient)
RETURN p.bloodType, count(p) AS Count
ORDER BY Count DESC;

// Count doctors by specialty
MATCH (d:Doctor)
RETURN d.specialty, count(d) AS NumberOfDoctors
ORDER BY NumberOfDoctors DESC;

// Count how many patients each doctor treats
MATCH (d:Doctor)<-[:TREATED_BY]-(p:Patient)
RETURN d.name AS Doctor, count(p) AS NumberOfPatients
ORDER BY NumberOfPatients DESC;

// Count diseases by category
MATCH (d:Disease)
RETURN d.category, count(d) AS NumberOfDiseases
ORDER BY NumberOfDiseases DESC;

// ============================================
// 5. PROPERTY ACCESS AND DISPLAY
// ============================================

// Get specific patient details
MATCH (p:Patient {id: 'P001'})
RETURN p.name, p.age, p.bloodType, p.phone, p.email, p.address;

// Get doctor with contact information
MATCH (d:Doctor {id: 'D001'})
RETURN d.name, d.specialty, d.phone, d.email, d.education;

// Get disease with full details
MATCH (d:Disease {icd10: 'I10'})
RETURN d.name, d.icd10, d.category, d.chronic, d.description;

// ============================================
// 6. FINDING SPECIFIC PATTERNS
// ============================================

// Find all cardiologists
MATCH (d:Doctor)
WHERE d.specialty = 'Cardiology'
RETURN d.name, d.yearsExperience, d.phone;

// Find patients treated by cardiologists
MATCH (p:Patient)-[:TREATED_BY]->(d:Doctor)
WHERE d.specialty = 'Cardiology'
RETURN p.name AS Patient, d.name AS Cardiologist;

// Find patients with cardiovascular diseases
MATCH (p:Patient)-[:DIAGNOSED_WITH]->(d:Disease)
WHERE d.category = 'Cardiovascular'
RETURN p.name AS Patient, d.name AS Disease;

// Find medications that are tablets
MATCH (m:Medication)
WHERE m.dosageForm = 'Tablet'
RETURN m.name, m.genericName, m.strength;

// ============================================
// 7. RELATIONSHIP PROPERTIES
// ============================================

// Find when patients were diagnosed
MATCH (p:Patient)-[r:DIAGNOSED_WITH]->(d:Disease)
RETURN p.name AS Patient, d.name AS Disease, 
       r.diagnosisDate AS DiagnosedOn, r.severity AS Severity;

// Find prescription details
MATCH (doc:Doctor)-[r:PRESCRIBED]->(m:Medication)-[:PRESCRIBED_TO]->(p:Patient)
RETURN p.name AS Patient, m.name AS Medication, 
       r.dosage AS Dosage, r.instructions AS Instructions
LIMIT 10;

// Find patient-doctor relationship history
MATCH (p:Patient)-[r:TREATED_BY]->(d:Doctor)
RETURN p.name AS Patient, d.name AS Doctor, 
       r.since AS Since, r.primaryCare AS PrimaryCare
ORDER BY r.since;

// ============================================
// 8. OPTIONAL MATCHES
// ============================================

// Find patients and their diagnoses (including those without diagnoses)
MATCH (p:Patient)
OPTIONAL MATCH (p)-[:DIAGNOSED_WITH]->(d:Disease)
RETURN p.name AS Patient, collect(d.name) AS Diseases
LIMIT 10;

// ============================================
// 9. DATE QUERIES
// ============================================

// Find recent appointments
MATCH (a:Appointment)
WHERE a.date >= datetime('2024-11-01')
RETURN a.id, a.date, a.type, a.reason, a.status
ORDER BY a.date;

// Find completed appointments
MATCH (a:Appointment)
WHERE a.status = 'Completed'
RETURN a.id, a.date, a.type, a.reason
ORDER BY a.date DESC
LIMIT 5;

// Find patients diagnosed this year
MATCH (p:Patient)-[r:DIAGNOSED_WITH]->(d:Disease)
WHERE date(r.diagnosisDate).year = 2024
RETURN p.name AS Patient, d.name AS Disease, r.diagnosisDate AS Date
ORDER BY r.diagnosisDate DESC;

// ============================================
// 10. STRING MATCHING
// ============================================

// Find patients whose name starts with 'J'
MATCH (p:Patient)
WHERE p.name STARTS WITH 'J'
RETURN p.name, p.age;

// Find patients whose name contains 'son'
MATCH (p:Patient)
WHERE p.name CONTAINS 'son'
RETURN p.name, p.age;

// Find diseases containing 'diabetes'
MATCH (d:Disease)
WHERE toLower(d.name) CONTAINS 'diabetes'
RETURN d.name, d.icd10, d.category;

// ============================================
// 11. PRACTICE EXERCISES
// ============================================

// EXERCISE 1: Find all male patients over 40
// Your code here:

// EXERCISE 2: Count how many patients have each disease
// Your code here:

// EXERCISE 3: Find all appointments scheduled for November 2024
// Your code here:

// EXERCISE 4: List all medications prescribed by Dr. Emily Chen
// Your code here:

// EXERCISE 5: Find patients who have never been diagnosed with any disease
// Your code here:

// ============================================
// SOLUTIONS (scroll down to see)
// ============================================

// SOLUTION 1:
// MATCH (p:Patient)
// WHERE p.gender = 'M' AND p.age > 40
// RETURN p.name, p.age
// ORDER BY p.age DESC;

// SOLUTION 2:
// MATCH (p:Patient)-[:DIAGNOSED_WITH]->(d:Disease)
// RETURN d.name AS Disease, count(p) AS PatientCount
// ORDER BY PatientCount DESC;

// SOLUTION 3:
// MATCH (a:Appointment)
// WHERE a.date >= datetime('2024-11-01') AND a.date < datetime('2024-12-01')
// RETURN a.id, a.date, a.type, a.status
// ORDER BY a.date;

// SOLUTION 4:
// MATCH (d:Doctor {name: 'Dr. Emily Chen'})-[:PRESCRIBED]->(m:Medication)
// RETURN DISTINCT m.name, m.genericName, m.type;

// SOLUTION 5:
// MATCH (p:Patient)
// WHERE NOT (p)-[:DIAGNOSED_WITH]->()
// RETURN p.name, p.age;
