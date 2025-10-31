# Exercise 2: Intermediate Queries and Analytics

## Objective
Practice complex pattern matching, aggregations, and analytical queries.

## Prerequisites
- Completed Exercise 1
- Comfortable with basic Cypher syntax
- Understanding of graph patterns

## Part 1: Complex Pattern Matching (10 queries)

### 1.1 Patient care chain
**Task:** Find the complete care chain: patient → doctor → department → hospital for all patients with cardiovascular diseases.

**Hint:** Use multiple MATCH patterns or a path pattern.

**Your Answer:**
```cypher
// Write your query here
```

---

### 1.2 Medication effectiveness
**Task:** For each disease, find how many different medications are used to treat it and how many patients have been prescribed those medications.

**Your Answer:**
```cypher
// Write your query here
```

---

### 1.3 Shared patients
**Task:** Find pairs of doctors who share at least 2 patients.

**Your Answer:**
```cypher
// Write your query here
```

---

### 1.4 Multi-specialist patients
**Task:** Find patients who are being treated by doctors from different specialties.

**Your Answer:**
```cypher
// Write your query here
```

---

### 1.5 Chronic condition management
**Task:** Find patients with chronic conditions and check if they have appointments scheduled.

**Your Answer:**
```cypher
// Write your query here
```

---

## Part 2: Advanced Aggregations (8 queries)

### 2.1 Hospital metrics
**Task:** For each hospital, calculate: number of departments, number of doctors, number of patients, and patients-per-doctor ratio.

**Your Answer:**
```cypher
// Write your query here
```

---

### 2.2 Disease comorbidity
**Task:** Find which pairs of diseases most commonly occur together in patients.

**Your Answer:**
```cypher
// Write your query here
```

---

### 2.3 Age-based disease analysis
**Task:** Group patients by age categories (0-17, 18-64, 65+) and show the most common disease in each group.

**Your Answer:**
```cypher
// Write your query here
```

---

### 2.4 Doctor specialization analysis
**Task:** For each doctor, calculate how many unique diseases they treat and how many of those are chronic.

**Your Answer:**
```cypher
// Write your query here
```

---

### 2.5 Medication polypharmacy
**Task:** Identify patients taking 3 or more medications and calculate the average age of these patients.

**Your Answer:**
```cypher
// Write your query here
```

---

## Part 3: Temporal Queries (7 queries)

### 3.1 Recent diagnoses
**Task:** Find all diagnoses made in the last 6 months.

**Your Answer:**
```cypher
// Write your query here
```

---

### 3.2 Appointment patterns
**Task:** Analyze appointment scheduling by day of the week.

**Your Answer:**
```cypher
// Write your query here
```

---

### 3.3 Treatment duration
**Task:** Calculate how long each patient has been in treatment with their doctor (months).

**Your Answer:**
```cypher
// Write your query here
```

---

### 3.4 Disease progression
**Task:** For patients with chronic diseases, show diagnosis date and calculate days since diagnosis.

**Your Answer:**
```cypher
// Write your query here
```

---

### 3.5 Upcoming appointments
**Task:** Find all appointments in the next 30 days and group by doctor.

**Your Answer:**
```cypher
// Write your query here
```

---

## Part 4: Conditional Logic and CASE (5 queries)

### 4.1 Risk categorization
**Task:** Categorize patients as "High Risk" (65+ with 2+ chronic conditions), "Medium Risk" (65+ OR 2+ chronic conditions), or "Low Risk".

**Your Answer:**
```cypher
// Write your query here
```

---

### 4.2 Doctor workload classification
**Task:** Classify doctors as "Overloaded" (>5 patients), "Balanced" (3-5 patients), or "Light" (<3 patients).

**Your Answer:**
```cypher
// Write your query here
```

---

### 4.3 Disease severity impact
**Task:** For cardiovascular patients, categorize severity and count patients in each category.

**Your Answer:**
```cypher
// Write your query here
```

---

### 4.4 Appointment compliance
**Task:** Calculate appointment completion rate for each patient (completed vs total appointments).

**Your Answer:**
```cypher
// Write your query here
```

---

### 4.5 Medication adherence indicator
**Task:** Flag patients on ongoing medications who haven't had a follow-up in 6+ months.

**Your Answer:**
```cypher
// Write your query here
```

---

## Part 5: Path Queries and Graph Algorithms (5 queries)

### 5.1 Shortest path
**Task:** Find the shortest path from patient P001 to any hospital.

**Your Answer:**
```cypher
// Write your query here
```

---

### 5.2 Referral chains
**Task:** Find all referral paths between doctors (doctor → doctor relationships).

**Your Answer:**
```cypher
// Write your query here
```

---

### 5.3 Connected patients
**Task:** Find patients who share both a doctor and at least one disease.

**Your Answer:**
```cypher
// Write your query here
```

---

### 5.4 Treatment network
**Task:** Show the network: Disease → Medication → Patients for Hypertension.

**Your Answer:**
```cypher
// Write your query here
```

---

### 5.5 Hospital connectivity
**Task:** Rank hospitals by their network connectivity (departments × doctors × patients).

**Your Answer:**
```cypher
// Write your query here
```

---

## Solutions

<details>
<summary>Click to reveal solutions</summary>

### 1.1 Solution
```cypher
MATCH (p:Patient)-[:DIAGNOSED_WITH]->(dis:Disease)
WHERE dis.category = 'Cardiovascular'
MATCH (p)-[:TREATED_BY]->(d:Doctor)-[:WORKS_IN]->(dept:Department)-[:LOCATED_IN]->(h:Hospital)
RETURN p.name AS Patient, 
       dis.name AS Disease,
       d.name AS Doctor, 
       dept.name AS Department, 
       h.name AS Hospital;
```

### 1.2 Solution
```cypher
MATCH (dis:Disease)<-[:TREATS]-(m:Medication)
OPTIONAL MATCH (m)-[:PRESCRIBED_TO]->(p:Patient)
RETURN dis.name AS Disease,
       count(DISTINCT m) AS UniqueMedications,
       count(DISTINCT p) AS PatientsPrescribed
ORDER BY PatientsPrescribed DESC;
```

### 1.3 Solution
```cypher
MATCH (d1:Doctor)<-[:TREATED_BY]-(p:Patient)-[:TREATED_BY]->(d2:Doctor)
WHERE d1.id < d2.id
WITH d1, d2, count(DISTINCT p) AS sharedPatients
WHERE sharedPatients >= 2
RETURN d1.name AS Doctor1, 
       d2.name AS Doctor2, 
       sharedPatients AS SharedPatientCount
ORDER BY sharedPatients DESC;
```

### 1.4 Solution
```cypher
MATCH (p:Patient)-[:TREATED_BY]->(d:Doctor)
WITH p, collect(DISTINCT d.specialty) AS specialties
WHERE size(specialties) > 1
RETURN p.name AS Patient, 
       p.age AS Age,
       specialties AS SpecialtiesSeen
ORDER BY size(specialties) DESC;
```

### 1.5 Solution
```cypher
MATCH (p:Patient)-[:DIAGNOSED_WITH]->(d:Disease)
WHERE d.chronic = true
OPTIONAL MATCH (p)-[:HAS_APPOINTMENT]->(a:Appointment)
WHERE a.status = 'Scheduled' AND a.date >= datetime()
RETURN p.name AS Patient,
       collect(DISTINCT d.name) AS ChronicConditions,
       count(a) AS ScheduledAppointments,
       CASE WHEN count(a) = 0 THEN 'NO APPOINTMENT' ELSE 'Has appointment' END AS Status;
```

### 2.1 Solution
```cypher
MATCH (h:Hospital)
OPTIONAL MATCH (h)<-[:LOCATED_IN]-(dept:Department)<-[:WORKS_IN]-(doc:Doctor)
OPTIONAL MATCH (doc)<-[:TREATED_BY]-(p:Patient)
RETURN h.name AS Hospital,
       count(DISTINCT dept) AS Departments,
       count(DISTINCT doc) AS Doctors,
       count(DISTINCT p) AS Patients,
       CASE WHEN count(DISTINCT doc) > 0 
            THEN round(toFloat(count(DISTINCT p)) / count(DISTINCT doc), 2)
            ELSE 0 
       END AS PatientsPerDoctor
ORDER BY Patients DESC;
```

### 2.2 Solution
```cypher
MATCH (p:Patient)-[:DIAGNOSED_WITH]->(d1:Disease)
MATCH (p)-[:DIAGNOSED_WITH]->(d2:Disease)
WHERE d1.id < d2.id
WITH d1.name AS Disease1, d2.name AS Disease2, count(p) AS ComorbidityCount
WHERE ComorbidityCount >= 1
RETURN Disease1, Disease2, ComorbidityCount
ORDER BY ComorbidityCount DESC
LIMIT 10;
```

### 2.3 Solution
```cypher
MATCH (p:Patient)-[:DIAGNOSED_WITH]->(d:Disease)
WITH CASE
       WHEN p.age < 18 THEN '0-17 Pediatric'
       WHEN p.age < 65 THEN '18-64 Adult'
       ELSE '65+ Senior'
     END AS AgeGroup,
     d.name AS Disease,
     count(p) AS PatientCount
RETURN AgeGroup, Disease, PatientCount
ORDER BY AgeGroup, PatientCount DESC;
```

### 2.4 Solution
```cypher
MATCH (doc:Doctor)<-[:TREATED_BY]-(p:Patient)-[:DIAGNOSED_WITH]->(d:Disease)
WITH doc, 
     count(DISTINCT d) AS uniqueDiseases,
     count(DISTINCT CASE WHEN d.chronic = true THEN d END) AS chronicDiseases
RETURN doc.name AS Doctor,
       doc.specialty AS Specialty,
       uniqueDiseases AS UniqueDiseasesTreated,
       chronicDiseases AS ChronicDiseasesManaged
ORDER BY uniqueDiseases DESC;
```

### 2.5 Solution
```cypher
MATCH (p:Patient)<-[:PRESCRIBED_TO]-(m:Medication)
WITH p, count(m) AS medCount
WHERE medCount >= 3
RETURN count(p) AS PatientsOnMultipleMeds,
       round(avg(p.age)) AS AverageAge,
       min(p.age) AS YoungestAge,
       max(p.age) AS OldestAge;
```

### 3.1 Solution
```cypher
MATCH (p:Patient)-[r:DIAGNOSED_WITH]->(d:Disease)
WHERE r.diagnosisDate >= date() - duration({months: 6})
RETURN p.name AS Patient,
       d.name AS Disease,
       r.diagnosisDate AS DiagnosedOn,
       r.severity AS Severity
ORDER BY r.diagnosisDate DESC;
```

### 3.2 Solution
```cypher
MATCH (a:Appointment)
WITH a, date(a.date).dayOfWeek AS dayOfWeek
RETURN CASE dayOfWeek
         WHEN 1 THEN 'Monday'
         WHEN 2 THEN 'Tuesday'
         WHEN 3 THEN 'Wednesday'
         WHEN 4 THEN 'Thursday'
         WHEN 5 THEN 'Friday'
         WHEN 6 THEN 'Saturday'
         ELSE 'Sunday'
       END AS Day,
       count(a) AS AppointmentCount
ORDER BY dayOfWeek;
```

### 3.3 Solution
```cypher
MATCH (p:Patient)-[r:TREATED_BY]->(d:Doctor)
WHERE r.since IS NOT NULL
RETURN p.name AS Patient,
       d.name AS Doctor,
       r.since AS TreatmentStart,
       duration.between(r.since, date()).months AS MonthsInTreatment
ORDER BY MonthsInTreatment DESC;
```

### 3.4 Solution
```cypher
MATCH (p:Patient)-[r:DIAGNOSED_WITH]->(d:Disease)
WHERE d.chronic = true
RETURN p.name AS Patient,
       d.name AS ChronicCondition,
       r.diagnosisDate AS DiagnosedOn,
       duration.between(r.diagnosisDate, date()).days AS DaysSinceDiagnosis
ORDER BY DaysSinceDiagnosis DESC;
```

### 3.5 Solution
```cypher
MATCH (d:Doctor)<-[:CONDUCTS]-(a:Appointment)
WHERE a.date >= datetime() AND a.date <= datetime() + duration({days: 30})
  AND a.status = 'Scheduled'
RETURN d.name AS Doctor,
       d.specialty AS Specialty,
       count(a) AS UpcomingAppointments,
       collect(date(a.date)) AS AppointmentDates
ORDER BY UpcomingAppointments DESC;
```

</details>

## Real-World Scenarios

### Scenario 1: Quality Improvement
You're asked to identify patients who might need intervention. Write queries to find:
1. Elderly patients with multiple chronic conditions and no scheduled appointments
2. Patients on 5+ medications who haven't had a medication review in 6 months
3. Patients with cardiovascular disease not on standard medications

### Scenario 2: Resource Planning
The hospital needs capacity planning data. Provide:
1. Doctor utilization rates by specialty
2. Peak appointment times and days
3. Patient distribution across departments
4. Identify understaffed specialties

### Scenario 3: Clinical Research
Build a patient cohort for a diabetes study. Find patients who:
1. Are diagnosed with Type 2 Diabetes
2. Are between 40-70 years old
3. Are currently on Metformin
4. Have had regular follow-ups (2+ in last year)

## Challenge Projects

1. **Create a dashboard query** that returns a comprehensive hospital overview
2. **Build a patient similarity algorithm** based on conditions, age, and medications
3. **Design a referral recommendation system** based on historical patterns
4. **Develop an appointment reminder system** query

## Tips for Advanced Queries

- Use `WITH` clause to chain query logic
- Break complex queries into smaller parts
- Use `OPTIONAL MATCH` when relationships might not exist
- Profile your queries with `PROFILE` to optimize performance
- Use variables effectively to avoid redundant matches

## Next Steps

1. Complete all exercises without looking at solutions
2. Try the real-world scenarios
3. Experiment with your own analytical questions
4. Move on to advanced_queries.cypher for expert-level patterns
5. Consider building a simple application using the Python scripts

Good luck with your intermediate Neo4j journey! 🚀
