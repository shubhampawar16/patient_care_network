// ============================================
// INTERMEDIATE CYPHER QUERIES
// ============================================
// These queries demonstrate more complex patterns and operations

// ============================================
// 1. MULTI-HOP RELATIONSHIPS
// ============================================

// Find patient → diagnosis → medication chain
MATCH (p:Patient)-[:DIAGNOSED_WITH]->(d:Disease)<-[:TREATS]-(m:Medication)
RETURN p.name AS Patient, d.name AS Disease, collect(m.name) AS PossibleMedications;

// Find patient → doctor → hospital → department chain
MATCH (p:Patient)-[:TREATED_BY]->(doc:Doctor)-[:WORKS_IN]->(dept:Department)-[:LOCATED_IN]->(h:Hospital)
RETURN p.name AS Patient, doc.name AS Doctor, dept.name AS Department, h.name AS Hospital
LIMIT 10;

// Find patients sharing the same doctor
MATCH (p1:Patient)-[:TREATED_BY]->(d:Doctor)<-[:TREATED_BY]-(p2:Patient)
WHERE p1.id < p2.id
RETURN d.name AS Doctor, collect(p1.name + ', ' + p2.name) AS PatientPairs
LIMIT 5;

// ============================================
// 2. COMPLEX FILTERING AND CONDITIONS
// ============================================

// Find patients with multiple chronic conditions
MATCH (p:Patient)-[:DIAGNOSED_WITH]->(d:Disease)
WHERE d.chronic = true
WITH p, count(d) AS conditionCount
WHERE conditionCount >= 2
MATCH (p)-[:DIAGNOSED_WITH]->(d:Disease)
RETURN p.name AS Patient, p.age, collect(d.name) AS ChronicConditions, conditionCount
ORDER BY conditionCount DESC;

// Find doctors treating patients with specific conditions
MATCH (doc:Doctor)<-[:TREATED_BY]-(p:Patient)-[:DIAGNOSED_WITH]->(d:Disease)
WHERE d.category IN ['Cardiovascular', 'Endocrine']
RETURN doc.name AS Doctor, doc.specialty, 
       count(DISTINCT p) AS PatientCount,
       collect(DISTINCT d.name) AS DiseasesManaged
ORDER BY PatientCount DESC;

// Find patients on multiple medications
MATCH (p:Patient)<-[:PRESCRIBED_TO]-(m:Medication)
WITH p, count(m) AS medicationCount
WHERE medicationCount >= 2
MATCH (p)<-[:PRESCRIBED_TO]-(m:Medication)
RETURN p.name AS Patient, medicationCount, collect(m.name) AS Medications;

// Find elderly patients (65+) with cardiovascular issues
MATCH (p:Patient)-[:DIAGNOSED_WITH]->(d:Disease)
WHERE p.age >= 65 AND d.category = 'Cardiovascular'
RETURN p.name AS Patient, p.age, d.name AS Condition, d.icd10;

// ============================================
// 3. AGGREGATIONS AND STATISTICS
// ============================================

// Average patient age by disease
MATCH (p:Patient)-[:DIAGNOSED_WITH]->(d:Disease)
RETURN d.name AS Disease, 
       count(p) AS PatientCount,
       round(avg(p.age)) AS AverageAge,
       min(p.age) AS YoungestPatient,
       max(p.age) AS OldestPatient
ORDER BY PatientCount DESC;

// Doctor workload analysis
MATCH (d:Doctor)<-[:TREATED_BY]-(p:Patient)
WITH d, count(p) AS patientCount
MATCH (d)-[:WORKS_IN]->(dept:Department)-[:LOCATED_IN]->(h:Hospital)
RETURN h.name AS Hospital, 
       dept.name AS Department,
       d.name AS Doctor,
       d.specialty AS Specialty,
       patientCount AS TotalPatients
ORDER BY patientCount DESC;

// Disease prevalence by category
MATCH (p:Patient)-[:DIAGNOSED_WITH]->(d:Disease)
WITH d.category AS Category, count(DISTINCT p) AS PatientCount
RETURN Category, PatientCount,
       round(100.0 * PatientCount / 10) AS PercentageOfPatients
ORDER BY PatientCount DESC;

// Medication usage statistics
MATCH (m:Medication)<-[:PRESCRIBED_TO]-(p:Patient)
RETURN m.name AS Medication,
       m.type AS Type,
       count(p) AS PrescribedToPatients
ORDER BY PrescribedToPatients DESC;

// ============================================
// 4. PATTERN MATCHING WITH VARIABLE LENGTH
// ============================================

// Find all paths from patient to hospital (up to 3 hops)
MATCH path = (p:Patient)-[*1..3]-(h:Hospital)
WHERE p.id = 'P001'
RETURN [node IN nodes(path) | labels(node)[0] + ':' + 
        COALESCE(node.name, node.id, '')] AS PathNodes,
       length(path) AS PathLength
LIMIT 5;

// Find referral chains
MATCH path = (d1:Doctor)-[:REFERRED*1..2]->(d2:Doctor)
RETURN [doc IN nodes(path) | doc.name + ' (' + doc.specialty + ')'] AS ReferralChain,
       length(path) AS ChainLength;

// ============================================
// 5. CONDITIONAL LOGIC AND CASE STATEMENTS
// ============================================

// Categorize patients by age group
MATCH (p:Patient)
RETURN p.name,
       p.age,
       CASE
         WHEN p.age < 18 THEN 'Pediatric'
         WHEN p.age < 65 THEN 'Adult'
         ELSE 'Senior'
       END AS AgeGroup
ORDER BY p.age;

// Risk categorization for cardiovascular patients
MATCH (p:Patient)-[r:DIAGNOSED_WITH]->(d:Disease)
WHERE d.category = 'Cardiovascular'
RETURN p.name AS Patient,
       p.age,
       d.name AS Condition,
       CASE r.severity
         WHEN 'Mild' THEN 'Low Risk'
         WHEN 'Moderate' THEN 'Medium Risk'
         WHEN 'Severe' THEN 'High Risk'
         ELSE 'Unknown Risk'
       END AS RiskLevel
ORDER BY RiskLevel DESC, p.age DESC;

// Medication compliance indicator
MATCH (p:Patient)<-[:PRESCRIBED_TO]-(m:Medication)<-[r:PRESCRIBED]-(d:Doctor)
RETURN p.name AS Patient,
       m.name AS Medication,
       r.duration AS Duration,
       CASE
         WHEN r.duration = 'Ongoing' THEN 'Chronic Treatment'
         WHEN r.duration CONTAINS 'days' THEN 'Short-term'
         ELSE 'Review Required'
       END AS TreatmentType;

// ============================================
// 6. COLLECTING AND PROCESSING LISTS
// ============================================

// Get complete patient medical profile
MATCH (p:Patient {id: 'P001'})
OPTIONAL MATCH (p)-[:DIAGNOSED_WITH]->(d:Disease)
OPTIONAL MATCH (p)<-[:PRESCRIBED_TO]-(m:Medication)
OPTIONAL MATCH (p)-[:TREATED_BY]->(doc:Doctor)
RETURN p.name AS Patient,
       p.age,
       p.bloodType,
       collect(DISTINCT d.name) AS Diagnoses,
       collect(DISTINCT m.name) AS Medications,
       collect(DISTINCT doc.name + ' (' + doc.specialty + ')') AS Doctors;

// Hospital department summary
MATCH (h:Hospital)<-[:LOCATED_IN]-(dept:Department)<-[:WORKS_IN]-(doc:Doctor)
OPTIONAL MATCH (doc)<-[:TREATED_BY]-(p:Patient)
RETURN h.name AS Hospital,
       dept.name AS Department,
       count(DISTINCT doc) AS DoctorCount,
       count(DISTINCT p) AS PatientCount,
       collect(DISTINCT doc.name) AS Doctors
ORDER BY PatientCount DESC;

// Disease comorbidity analysis
MATCH (p:Patient)-[:DIAGNOSED_WITH]->(d1:Disease)
MATCH (p)-[:DIAGNOSED_WITH]->(d2:Disease)
WHERE d1.id < d2.id
RETURN d1.name AS Disease1, 
       d2.name AS Disease2,
       count(p) AS PatientsWithBoth
ORDER BY PatientsWithBoth DESC
LIMIT 10;

// ============================================
// 7. DATE AND TIME OPERATIONS
// ============================================

// Find appointment scheduling patterns
MATCH (a:Appointment)
RETURN date(a.date).dayOfWeek AS DayOfWeek,
       count(a) AS AppointmentCount
ORDER BY DayOfWeek;

// Calculate days since diagnosis
MATCH (p:Patient)-[r:DIAGNOSED_WITH]->(d:Disease)
RETURN p.name AS Patient,
       d.name AS Disease,
       r.diagnosisDate AS DiagnosedOn,
       duration.between(r.diagnosisDate, date()).days AS DaysSinceDiagnosis
ORDER BY DaysSinceDiagnosis DESC;

// Find upcoming appointments in next 30 days
MATCH (p:Patient)-[:HAS_APPOINTMENT]->(a:Appointment)<-[:CONDUCTS]-(doc:Doctor)
WHERE a.date >= datetime() AND a.date <= datetime() + duration({days: 30})
RETURN p.name AS Patient,
       doc.name AS Doctor,
       a.date AS AppointmentTime,
       a.type AS Type,
       a.reason AS Reason
ORDER BY a.date;

// Calculate treatment duration
MATCH (p:Patient)-[r:TREATED_BY]->(d:Doctor)
WHERE r.since IS NOT NULL
RETURN p.name AS Patient,
       d.name AS Doctor,
       r.since AS TreatmentStart,
       duration.between(r.since, date()).months AS MonthsInTreatment
ORDER BY MonthsInTreatment DESC;

// ============================================
// 8. SUBQUERIES AND WITH CLAUSE
// ============================================

// Find doctors with above-average patient load
MATCH (d:Doctor)<-[:TREATED_BY]-(p:Patient)
WITH d, count(p) AS patientCount
WITH avg(patientCount) AS avgPatients
MATCH (d:Doctor)<-[:TREATED_BY]-(p:Patient)
WITH d, count(p) AS patientCount, avgPatients
WHERE patientCount > avgPatients
RETURN d.name AS Doctor,
       d.specialty AS Specialty,
       patientCount AS Patients,
       round(avgPatients) AS AveragePatients
ORDER BY patientCount DESC;

// Identify patients needing follow-up
MATCH (p:Patient)-[r:DIAGNOSED_WITH]->(d:Disease)
WHERE d.chronic = true
WITH p, collect(d.name) AS conditions
MATCH (p)-[:HAS_APPOINTMENT]->(a:Appointment)
WHERE a.status = 'Scheduled'
WITH p, conditions, max(a.date) AS nextAppt
RETURN p.name AS Patient,
       conditions AS ChronicConditions,
       nextAppt AS NextScheduledAppointment,
       CASE
         WHEN nextAppt IS NULL THEN 'No appointment scheduled'
         WHEN nextAppt < datetime() + duration({days: 30}) THEN 'Upcoming soon'
         ELSE 'Scheduled'
       END AS AppointmentStatus;

// Find most common medication combinations
MATCH (p:Patient)<-[:PRESCRIBED_TO]-(m1:Medication)
MATCH (p)<-[:PRESCRIBED_TO]-(m2:Medication)
WHERE m1.id < m2.id
WITH m1.name AS Med1, m2.name AS Med2, count(p) AS ComboCount
WHERE ComboCount > 1
RETURN Med1, Med2, ComboCount
ORDER BY ComboCount DESC;

// ============================================
// 9. UNION QUERIES
// ============================================

// Find all healthcare providers (doctors and hospitals)
MATCH (d:Doctor)
RETURN d.name AS Name, 'Doctor' AS Type, d.specialty AS Detail
UNION
MATCH (h:Hospital)
RETURN h.name AS Name, 'Hospital' AS Type, h.location AS Detail
ORDER BY Type, Name;

// All cardiovascular-related entities
MATCH (p:Patient)-[:DIAGNOSED_WITH]->(d:Disease {category: 'Cardiovascular'})
RETURN p.name AS Name, 'Patient' AS Role, d.name AS Condition
UNION
MATCH (doc:Doctor {specialty: 'Cardiology'})
RETURN doc.name AS Name, 'Doctor' AS Role, doc.specialty AS Condition
ORDER BY Role, Name;

// ============================================
// 10. PERFORMANCE OPTIMIZATION EXAMPLES
// ============================================

// Using PROFILE to analyze query performance
PROFILE
MATCH (p:Patient)-[:DIAGNOSED_WITH]->(d:Disease)
WHERE d.category = 'Cardiovascular'
RETURN p.name, d.name
LIMIT 10;

// Using indexes efficiently
MATCH (p:Patient)
WHERE p.id = 'P001'  // Uses index on Patient.id
RETURN p;

// Limiting early in the query
MATCH (p:Patient)
WITH p
LIMIT 100
MATCH (p)-[:DIAGNOSED_WITH]->(d:Disease)
RETURN p.name, collect(d.name);

// ============================================
// 11. PRACTICAL EXERCISES
// ============================================

// EXERCISE 1: Find patients who see multiple specialists
// Your code here:

// EXERCISE 2: Calculate the average number of medications per patient by age group
// Your code here:

// EXERCISE 3: Find all patients diagnosed in the last 6 months
// Your code here:

// EXERCISE 4: Identify potential drug interaction risks (patients on 3+ medications)
// Your code here:

// EXERCISE 5: Find the busiest department (most patients treated)
// Your code here:

// ============================================
// SOLUTIONS
// ============================================

// SOLUTION 1:
// MATCH (p:Patient)-[:TREATED_BY]->(d:Doctor)
// WITH p, collect(DISTINCT d.specialty) AS specialties
// WHERE size(specialties) > 1
// RETURN p.name AS Patient, specialties AS SeesSpecialists
// ORDER BY size(specialties) DESC;

// SOLUTION 2:
// MATCH (p:Patient)
// OPTIONAL MATCH (p)<-[:PRESCRIBED_TO]-(m:Medication)
// WITH p,
//      CASE
//        WHEN p.age < 18 THEN 'Pediatric'
//        WHEN p.age < 65 THEN 'Adult'
//        ELSE 'Senior'
//      END AS AgeGroup,
//      count(m) AS MedicationCount
// RETURN AgeGroup, 
//        round(avg(MedicationCount), 2) AS AvgMedications,
//        count(p) AS PatientCount
// ORDER BY AgeGroup;

// SOLUTION 3:
// MATCH (p:Patient)-[r:DIAGNOSED_WITH]->(d:Disease)
// WHERE r.diagnosisDate >= date() - duration({months: 6})
// RETURN p.name AS Patient, 
//        d.name AS Disease, 
//        r.diagnosisDate AS DiagnosedOn
// ORDER BY r.diagnosisDate DESC;

// SOLUTION 4:
// MATCH (p:Patient)<-[:PRESCRIBED_TO]-(m:Medication)
// WITH p, count(m) AS medCount, collect(m.name) AS medications
// WHERE medCount >= 3
// RETURN p.name AS Patient, 
//        medCount AS MedicationCount, 
//        medications AS Medications
// ORDER BY medCount DESC;

// SOLUTION 5:
// MATCH (dept:Department)<-[:WORKS_IN]-(doc:Doctor)<-[:TREATED_BY]-(p:Patient)
// RETURN dept.name AS Department,
//        count(DISTINCT p) AS PatientCount,
//        count(DISTINCT doc) AS DoctorCount
// ORDER BY PatientCount DESC
// LIMIT 1;
