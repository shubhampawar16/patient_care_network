// ============================================
// ADVANCED CYPHER QUERIES
// ============================================
// These queries demonstrate complex patterns, algorithms, and analytics

// ============================================
// 1. SHORTEST PATH ALGORITHMS
// ============================================

// Find shortest path between patient and hospital
MATCH (p:Patient {id: 'P001'}), (h:Hospital {id: 'H001'})
MATCH path = shortestPath((p)-[*]-(h))
RETURN [node IN nodes(path) | labels(node)[0] + ': ' + 
        COALESCE(node.name, node.id)] AS PathNodes,
       length(path) AS PathLength;

// Find all paths from patient to their treatments
MATCH (p:Patient {id: 'P001'}), (m:Medication)
MATCH path = allShortestPaths((p)-[*..5]-(m))
RETURN [node IN nodes(path) | labels(node)[0]] AS PathTypes,
       [rel IN relationships(path) | type(rel)] AS RelationshipTypes,
       length(path) AS Steps
LIMIT 5;

// Find connection between two doctors through patients
MATCH (d1:Doctor {id: 'D001'}), (d2:Doctor {id: 'D005'})
MATCH path = shortestPath((d1)-[*]-(d2))
WHERE length(path) > 1
RETURN [node IN nodes(path) | labels(node)[0] + ': ' + node.name] AS ConnectionPath,
       length(path) AS Degrees
LIMIT 3;

// ============================================
// 2. PATTERN COMPREHENSION
// ============================================

// Complete patient care journey
MATCH (p:Patient {id: 'P001'})
RETURN p.name AS Patient,
       [(p)-[:DIAGNOSED_WITH]->(d:Disease) | d.name] AS Diagnoses,
       [(p)<-[:PRESCRIBED_TO]-(m:Medication) | m.name] AS Medications,
       [(p)-[:TREATED_BY]->(doc:Doctor) | doc.name + ' (' + doc.specialty + ')'] AS Doctors,
       [(p)-[:HAS_APPOINTMENT]->(a:Appointment) | 
        toString(a.date) + ': ' + a.type] AS Appointments,
       [(p)-[:UNDERWENT]->(l:LabTest) | 
        l.name + ' - ' + l.result] AS LabTests;

// Hospital comprehensive overview
MATCH (h:Hospital {id: 'H001'})
RETURN h.name AS Hospital,
       [(h)<-[:LOCATED_IN]-(dept:Department) | 
        dept.name + ' (Capacity: ' + toString(dept.capacity) + ')'] AS Departments,
       [(h)<-[:EMPLOYED_BY]-(doc:Doctor) | 
        doc.name + ' - ' + doc.specialty] AS Doctors,
       size([(h)<-[:EMPLOYED_BY]-(:Doctor)<-[:TREATED_BY]-(p:Patient) | p]) AS TotalPatients;

// ============================================
// 3. COMPLEX ANALYTICAL QUERIES
// ============================================

// Patient similarity analysis based on conditions
MATCH (p1:Patient)-[:DIAGNOSED_WITH]->(d:Disease)<-[:DIAGNOSED_WITH]-(p2:Patient)
WHERE p1.id < p2.id
WITH p1, p2, collect(DISTINCT d.name) AS sharedDiseases, count(DISTINCT d) AS similarity
WHERE similarity >= 2
MATCH (p1)-[:DIAGNOSED_WITH]->(d1:Disease)
WITH p1, p2, sharedDiseases, similarity, collect(DISTINCT d1.name) AS p1Diseases
MATCH (p2)-[:DIAGNOSED_WITH]->(d2:Disease)
WITH p1, p2, sharedDiseases, similarity, p1Diseases, collect(DISTINCT d2.name) AS p2Diseases
RETURN p1.name AS Patient1,
       p2.name AS Patient2,
       p1.age AS Age1,
       p2.age AS Age2,
       similarity AS SharedConditions,
       sharedDiseases AS CommonDiseases,
       [d IN p1Diseases WHERE NOT d IN sharedDiseases] AS P1Unique,
       [d IN p2Diseases WHERE NOT d IN sharedDiseases] AS P2Unique
ORDER BY similarity DESC;

// Treatment outcome analysis
MATCH (p:Patient)-[r:DIAGNOSED_WITH]->(d:Disease)
OPTIONAL MATCH (p)<-[:PRESCRIBED_TO]-(m:Medication)-[:TREATS]->(d)
OPTIONAL MATCH (p)-[:HAS_APPOINTMENT]->(a:Appointment)
WHERE a.status = 'Completed' AND a.type = 'Follow-up'
WITH d.name AS Disease,
     count(DISTINCT p) AS TotalPatients,
     count(DISTINCT m) AS UniquemedsTreating,
     count(DISTINCT a) AS FollowUpVisits,
     avg(duration.between(r.diagnosisDate, date()).months) AS AvgMonthsSinceDiagnosis
RETURN Disease,
       TotalPatients,
       UniquemedsTreating,
       FollowUpVisits,
       round(AvgMonthsSinceDiagnosis) AS AvgMonthsInTreatment,
       round(toFloat(FollowUpVisits) / TotalPatients, 2) AS FollowUpRatePerPatient
ORDER BY TotalPatients DESC;

// Doctor collaboration network
MATCH (d1:Doctor)<-[:TREATED_BY]-(p:Patient)-[:TREATED_BY]->(d2:Doctor)
WHERE d1.id < d2.id
WITH d1, d2, count(DISTINCT p) AS sharedPatients
WHERE sharedPatients >= 1
MATCH (d1)-[:WORKS_IN]->(dept1:Department)-[:LOCATED_IN]->(h1:Hospital)
MATCH (d2)-[:WORKS_IN]->(dept2:Department)-[:LOCATED_IN]->(h2:Hospital)
RETURN d1.name AS Doctor1,
       d1.specialty AS Specialty1,
       d2.name AS Doctor2,
       d2.specialty AS Specialty2,
       sharedPatients AS SharedPatients,
       h1.name = h2.name AS SameHospital
ORDER BY sharedPatients DESC;

// ============================================
// 4. RECURSIVE AND HIERARCHICAL QUERIES
// ============================================

// Find all downstream referrals from a doctor
MATCH path = (origin:Doctor {id: 'D007'})-[:REFERRED*1..3]->(target:Doctor)
RETURN origin.name AS ReferringDoctor,
       [doc IN nodes(path)[1..] | doc.name + ' (' + doc.specialty + ')'] AS ReferralChain,
       length(path) AS ReferralDepth,
       target.specialty AS FinalSpecialty
ORDER BY ReferralDepth;

// Trace patient journey through healthcare system
MATCH (p:Patient {id: 'P009'})
MATCH path = (p)-[:ADMITTED_TO|HAS_APPOINTMENT|TREATED_BY|DIAGNOSED_WITH*1..4]->()
WHERE length(path) > 0
WITH p, path, 
     [node IN nodes(path)[1..] | labels(node)[0]] AS nodeTypes,
     [rel IN relationships(path) | type(rel)] AS relTypes
RETURN p.name AS Patient,
       nodeTypes AS JourneySteps,
       relTypes AS Actions,
       length(path) AS StepCount
ORDER BY StepCount DESC
LIMIT 10;

// ============================================
// 5. TEMPORAL ANALYSIS
// ============================================

// Patient health timeline
MATCH (p:Patient {id: 'P002'})
OPTIONAL MATCH (p)-[r1:DIAGNOSED_WITH]->(d:Disease)
OPTIONAL MATCH (p)<-[:PRESCRIBED_TO]-(m:Medication)<-[r2:PRESCRIBED]-(doc:Doctor)
OPTIONAL MATCH (p)-[:HAS_APPOINTMENT]->(a:Appointment)
WITH p,
     collect(DISTINCT {date: r1.diagnosisDate, event: 'Diagnosed with ' + d.name, 
                       type: 'Diagnosis'}) AS diagnoses,
     collect(DISTINCT {date: r2.prescriptionDate, event: 'Prescribed ' + m.name, 
                       type: 'Prescription'}) AS prescriptions,
     collect(DISTINCT {date: date(a.date), event: a.type + ' appointment - ' + a.reason, 
                       type: 'Appointment'}) AS appointments
WITH p, diagnoses + prescriptions + appointments AS allEvents
UNWIND allEvents AS event
WITH p, event
WHERE event.date IS NOT NULL
RETURN p.name AS Patient,
       event.date AS Date,
       event.event AS Event,
       event.type AS EventType
ORDER BY Date;

// Disease progression tracking
MATCH (p:Patient)-[r:DIAGNOSED_WITH]->(d:Disease)
WHERE d.chronic = true
WITH p, d, r.diagnosisDate AS diagDate, r.severity AS initialSeverity
OPTIONAL MATCH (p)-[:UNDERWENT]->(l:LabTest)
WHERE l.date > diagDate
WITH p, d, diagDate, initialSeverity, l
ORDER BY l.date DESC
LIMIT 1
RETURN p.name AS Patient,
       d.name AS ChronicCondition,
       diagDate AS InitialDiagnosis,
       initialSeverity AS InitialSeverity,
       duration.between(diagDate, date()).years AS YearsWithCondition,
       l.name AS LatestTest,
       l.date AS LastTestDate,
       l.result AS LatestResult;

// Appointment adherence analysis
MATCH (p:Patient)-[:HAS_APPOINTMENT]->(a:Appointment)<-[:CONDUCTS]-(d:Doctor)
WITH p, d,
     count(CASE WHEN a.status = 'Completed' THEN 1 END) AS completed,
     count(CASE WHEN a.status = 'Scheduled' THEN 1 END) AS scheduled,
     count(CASE WHEN a.status = 'Cancelled' THEN 1 END) AS cancelled,
     count(a) AS total
WHERE total > 0
RETURN p.name AS Patient,
       d.name AS Doctor,
       completed AS CompletedAppointments,
       scheduled AS ScheduledAppointments,
       cancelled AS CancelledAppointments,
       round(100.0 * completed / total, 1) AS CompletionRate
ORDER BY CompletionRate DESC;

// ============================================
// 6. GRAPH METRICS AND CENTRALITY
// ============================================

// Find most connected patients (treated by multiple doctors)
MATCH (p:Patient)-[:TREATED_BY]->(d:Doctor)
WITH p, count(DISTINCT d) AS doctorCount, collect(d.specialty) AS specialties
ORDER BY doctorCount DESC
LIMIT 5
RETURN p.name AS Patient,
       p.age AS Age,
       doctorCount AS NumberOfDoctors,
       specialties AS SpecialtiesSeen;

// Hospital centrality - which hospital is most connected
MATCH (h:Hospital)<-[:LOCATED_IN]-(dept:Department)<-[:WORKS_IN]-(doc:Doctor)<-[:TREATED_BY]-(p:Patient)
WITH h,
     count(DISTINCT dept) AS departments,
     count(DISTINCT doc) AS doctors,
     count(DISTINCT p) AS patients
RETURN h.name AS Hospital,
       h.location AS Location,
       departments AS Departments,
       doctors AS Doctors,
       patients AS Patients,
       (departments + doctors + patients) AS TotalConnections
ORDER BY TotalConnections DESC;

// Doctor influence score (based on patient load and complexity)
MATCH (doc:Doctor)<-[:TREATED_BY]-(p:Patient)-[:DIAGNOSED_WITH]->(d:Disease)
WITH doc,
     count(DISTINCT p) AS patientCount,
     count(DISTINCT d) AS uniqueDiseases,
     count(CASE WHEN d.chronic = true THEN 1 END) AS chronicCases
RETURN doc.name AS Doctor,
       doc.specialty AS Specialty,
       patientCount AS Patients,
       uniqueDiseases AS DiseasesManaged,
       chronicCases AS ChronicPatients,
       (patientCount * 1.0 + chronicCases * 0.5 + uniqueDiseases * 0.3) AS InfluenceScore
ORDER BY InfluenceScore DESC;

// ============================================
// 7. PREDICTIVE PATTERNS
// ============================================

// Identify patients at risk (multiple chronic conditions + elderly)
MATCH (p:Patient)-[:DIAGNOSED_WITH]->(d:Disease)
WHERE d.chronic = true
WITH p, count(d) AS chronicCount
WHERE chronicCount >= 2 AND p.age >= 60
MATCH (p)-[:DIAGNOSED_WITH]->(d:Disease)
OPTIONAL MATCH (p)-[:HAS_APPOINTMENT]->(a:Appointment)
WHERE a.status = 'Scheduled' AND a.date >= datetime()
WITH p, chronicCount, collect(d.name) AS conditions, 
     min(a.date) AS nextAppt
RETURN p.name AS Patient,
       p.age AS Age,
       chronicCount AS ChronicConditionCount,
       conditions AS Conditions,
       nextAppt AS NextAppointment,
       CASE
         WHEN nextAppt IS NULL THEN 'HIGH RISK - No appointment scheduled'
         WHEN nextAppt > datetime() + duration({days: 90}) THEN 'MEDIUM RISK - Appointment far out'
         ELSE 'LOW RISK - Appointment scheduled soon'
       END AS RiskLevel
ORDER BY 
  CASE 
    WHEN nextAppt IS NULL THEN 1
    WHEN nextAppt > datetime() + duration({days: 90}) THEN 2
    ELSE 3
  END, chronicCount DESC;

// Medication adherence risk prediction
MATCH (p:Patient)<-[:PRESCRIBED_TO]-(m:Medication)<-[r:PRESCRIBED]-(doc:Doctor)
WHERE r.duration = 'Ongoing'
WITH p, count(m) AS ongoingMeds, collect(m.name) AS medications
WHERE ongoingMeds >= 3
OPTIONAL MATCH (p)-[:HAS_APPOINTMENT]->(a:Appointment)
WHERE a.type = 'Follow-up' AND a.status = 'Completed'
WITH p, ongoingMeds, medications, max(a.date) AS lastFollowUp
RETURN p.name AS Patient,
       p.age AS Age,
       ongoingMeds AS OngoingMedications,
       medications[0..5] AS SampleMedications,
       lastFollowUp AS LastFollowUp,
       CASE
         WHEN lastFollowUp IS NULL THEN 'HIGH RISK - No follow-up recorded'
         WHEN lastFollowUp < datetime() - duration({months: 6}) THEN 'MEDIUM RISK - Follow-up overdue'
         ELSE 'LOW RISK - Recent follow-up'
       END AS AdherenceRisk
ORDER BY ongoingMeds DESC;

// Readmission risk indicator
MATCH (p:Patient)-[:ADMITTED_TO]->(adm:Admission)
WITH p, count(adm) AS admissionCount, collect(adm.reason) AS reasons,
     max(adm.dischargeDate) AS lastDischarge
WHERE admissionCount > 1
MATCH (p)-[:DIAGNOSED_WITH]->(d:Disease)
WHERE d.chronic = true
WITH p, admissionCount, reasons, lastDischarge, collect(d.name) AS chronicConditions
RETURN p.name AS Patient,
       p.age AS Age,
       admissionCount AS PastAdmissions,
       reasons AS AdmissionReasons,
       chronicConditions AS ChronicConditions,
       lastDischarge AS LastDischarge,
       duration.between(lastDischarge, datetime()).days AS DaysSinceDischarge,
       CASE
         WHEN admissionCount >= 3 THEN 'HIGH RISK'
         WHEN admissionCount = 2 AND size(chronicConditions) >= 2 THEN 'MEDIUM RISK'
         ELSE 'LOW RISK'
       END AS ReadmissionRisk
ORDER BY admissionCount DESC;

// ============================================
// 8. DATA QUALITY AND VALIDATION
// ============================================

// Find patients missing critical information
MATCH (p:Patient)
OPTIONAL MATCH (p)-[:DIAGNOSED_WITH]->(d:Disease)
OPTIONAL MATCH (p)-[:TREATED_BY]->(doc:Doctor)
WITH p, count(d) AS diagnosisCount, count(doc) AS doctorCount
WHERE diagnosisCount = 0 OR doctorCount = 0
RETURN p.name AS Patient,
       p.age AS Age,
       CASE WHEN diagnosisCount = 0 THEN 'Missing diagnosis' ELSE null END AS Issue1,
       CASE WHEN doctorCount = 0 THEN 'No assigned doctor' ELSE null END AS Issue2,
       'Incomplete record' AS Status;

// Identify inconsistent medication-disease relationships
MATCH (p:Patient)-[:DIAGNOSED_WITH]->(d:Disease)
MATCH (p)<-[:PRESCRIBED_TO]-(m:Medication)
WHERE NOT (m)-[:TREATS]->(d)
RETURN p.name AS Patient,
       d.name AS Diagnosis,
       m.name AS Medication,
       'Medication may not match diagnosis' AS Flag;

// Find appointments without proper linkage
MATCH (a:Appointment)
WHERE NOT (a)<-[:HAS_APPOINTMENT]-(:Patient)
   OR NOT (a)<-[:CONDUCTS]-(:Doctor)
RETURN a.id AS AppointmentID,
       a.date AS Date,
       'Orphaned appointment' AS Issue;

// ============================================
// 9. BULK OPERATIONS AND UPDATES
// ============================================

// Update all scheduled appointments to include reminders
MATCH (a:Appointment)
WHERE a.status = 'Scheduled' AND a.date >= datetime()
SET a.reminderSent = false,
    a.reminderDate = a.date - duration({days: 1})
RETURN count(a) AS AppointmentsUpdated;

// Mark elderly patients for priority care
MATCH (p:Patient)
WHERE p.age >= 65
SET p.priorityCare = true,
    p.riskCategory = CASE
      WHEN p.age >= 80 THEN 'High'
      WHEN p.age >= 70 THEN 'Medium'
      ELSE 'Standard'
    END
RETURN count(p) AS PatientsMarked;

// ============================================
// 10. EXPORT AND REPORTING QUERIES
// ============================================

// Generate patient summary report
MATCH (p:Patient)
OPTIONAL MATCH (p)-[:DIAGNOSED_WITH]->(d:Disease)
OPTIONAL MATCH (p)<-[:PRESCRIBED_TO]-(m:Medication)
OPTIONAL MATCH (p)-[:TREATED_BY]->(doc:Doctor)
WITH p,
     collect(DISTINCT d.name) AS diagnoses,
     collect(DISTINCT m.name) AS medications,
     collect(DISTINCT doc.name) AS doctors
RETURN p.id AS PatientID,
       p.name AS PatientName,
       p.age AS Age,
       p.gender AS Gender,
       p.bloodType AS BloodType,
       size(diagnoses) AS TotalDiagnoses,
       size(medications) AS TotalMedications,
       size(doctors) AS TotalDoctors,
       diagnoses,
       medications,
       doctors
ORDER BY p.name;

// Hospital performance dashboard
MATCH (h:Hospital)
OPTIONAL MATCH (h)<-[:LOCATED_IN]-(dept:Department)<-[:WORKS_IN]-(doc:Doctor)
OPTIONAL MATCH (doc)<-[:TREATED_BY]-(p:Patient)
OPTIONAL MATCH (p)-[:ADMITTED_TO]->(adm:Admission)-[:AT_HOSPITAL]->(h)
WITH h,
     count(DISTINCT dept) AS departments,
     count(DISTINCT doc) AS doctors,
     count(DISTINCT p) AS patients,
     count(DISTINCT adm) AS admissions
RETURN h.name AS Hospital,
       h.location AS Location,
       h.totalBeds AS TotalBeds,
       departments AS ActiveDepartments,
       doctors AS TotalDoctors,
       patients AS TotalPatients,
       admissions AS TotalAdmissions,
       round(toFloat(patients) / CASE WHEN doctors = 0 THEN 1 ELSE doctors END, 1) AS PatientsPerDoctor,
       round(toFloat(admissions) / h.totalBeds * 100, 1) AS BedUtilizationRate
ORDER BY TotalPatients DESC;

// ============================================
// PRACTICE EXERCISES (ADVANCED)
// ============================================

// EXERCISE 1: Create a disease progression tracker that shows how patient conditions change over time
// Hint: Use temporal queries with lab tests and diagnoses

// EXERCISE 2: Build a doctor recommendation system that suggests doctors based on patient conditions
// Hint: Find doctors who successfully treat similar conditions

// EXERCISE 3: Identify medication interaction risks for patients on multiple drugs
// Hint: Find patients with multiple medications and flag potential interactions

// EXERCISE 4: Create a hospital resource allocation model
// Hint: Analyze department capacity vs. patient load

// EXERCISE 5: Build a patient cohort for clinical trial matching
// Hint: Use complex WHERE clauses with age, condition, and medication filters
