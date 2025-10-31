# Exercise 1: Basic Queries and Graph Exploration

## Objective
Practice fundamental Cypher queries and understand the graph structure.

## Prerequisites
- Neo4j database is running
- Schema and sample data are loaded
- Neo4j Browser is open

## Part 1: Simple Retrieval (10 queries)

### 1.1 Find all patients
**Task:** Write a query to retrieve all patients and display their name and age.

**Your Answer:**
```cypher
// Write your query here
```

**Expected Output:** List of all patients with names and ages

---

### 1.2 Count total doctors
**Task:** How many doctors are in the database?

**Your Answer:**
```cypher
// Write your query here
```

---

### 1.3 Find cardiologists
**Task:** Find all doctors who specialize in Cardiology.

**Your Answer:**
```cypher
// Write your query here
```

---

### 1.4 Filter by age
**Task:** Find all patients who are older than 60 years.

**Your Answer:**
```cypher
// Write your query here
```

---

### 1.5 Blood type query
**Task:** How many patients have blood type O+?

**Your Answer:**
```cypher
// Write your query here
```

---

## Part 2: Relationship Queries (8 queries)

### 2.1 Patient-Doctor relationship
**Task:** Find which doctor treats patient P001.

**Your Answer:**
```cypher
// Write your query here
```

---

### 2.2 Doctor's patients
**Task:** Find all patients treated by Dr. Emily Chen.

**Your Answer:**
```cypher
// Write your query here
```

---

### 2.3 Disease diagnosis
**Task:** Find all patients diagnosed with Hypertension.

**Your Answer:**
```cypher
// Write your query here
```

---

### 2.4 Medication prescriptions
**Task:** Find all medications prescribed to patient P002.

**Your Answer:**
```cypher
// Write your query here
```

---

### 2.5 Hospital departments
**Task:** List all departments in "City General Hospital".

**Your Answer:**
```cypher
// Write your query here
```

---

## Part 3: Aggregation (7 queries)

### 3.1 Patient count by gender
**Task:** Count how many male and female patients are in the database.

**Your Answer:**
```cypher
// Write your query here
```

---

### 3.2 Average patient age
**Task:** What is the average age of all patients?

**Your Answer:**
```cypher
// Write your query here
```

---

### 3.3 Doctors per specialty
**Task:** Count how many doctors there are for each specialty.

**Your Answer:**
```cypher
// Write your query here
```

---

### 3.4 Patients per doctor
**Task:** For each doctor, count how many patients they treat.

**Your Answer:**
```cypher
// Write your query here
```

---

### 3.5 Disease prevalence
**Task:** Which disease has the most patients diagnosed with it?

**Your Answer:**
```cypher
// Write your query here
```

---

## Part 4: Pattern Matching (5 queries)

### 4.1 Patient journey
**Task:** Find the complete path from patient P001 to their hospital through their doctor.

**Your Answer:**
```cypher
// Write your query here
```

---

### 4.2 Medication for disease
**Task:** Find which medications treat Hypertension.

**Your Answer:**
```cypher
// Write your query here
```

---

### 4.3 Multiple conditions
**Task:** Find patients who have more than one diagnosed disease.

**Your Answer:**
```cypher
// Write your query here
```

---

### 4.4 Doctor's department and hospital
**Task:** For Dr. Emily Chen, find which department and hospital she works in.

**Your Answer:**
```cypher
// Write your query here
```

---

### 4.5 Complete patient profile
**Task:** For patient P003, return their name, all diagnoses, all medications, and all doctors.

**Your Answer:**
```cypher
// Write your query here
```

---

## Solutions

<details>
<summary>Click to reveal solutions (try solving first!)</summary>

### 1.1 Solution
```cypher
MATCH (p:Patient)
RETURN p.name AS Name, p.age AS Age
ORDER BY p.age DESC;
```

### 1.2 Solution
```cypher
MATCH (d:Doctor)
RETURN count(d) AS TotalDoctors;
```

### 1.3 Solution
```cypher
MATCH (d:Doctor)
WHERE d.specialty = 'Cardiology'
RETURN d.name, d.yearsExperience
ORDER BY d.yearsExperience DESC;
```

### 1.4 Solution
```cypher
MATCH (p:Patient)
WHERE p.age > 60
RETURN p.name, p.age
ORDER BY p.age DESC;
```

### 1.5 Solution
```cypher
MATCH (p:Patient)
WHERE p.bloodType = 'O+'
RETURN count(p) AS OPositiveCount;
```

### 2.1 Solution
```cypher
MATCH (p:Patient {id: 'P001'})-[:TREATED_BY]->(d:Doctor)
RETURN d.name AS Doctor, d.specialty AS Specialty;
```

### 2.2 Solution
```cypher
MATCH (p:Patient)-[:TREATED_BY]->(d:Doctor {name: 'Dr. Emily Chen'})
RETURN p.name AS Patient, p.age AS Age;
```

### 2.3 Solution
```cypher
MATCH (p:Patient)-[:DIAGNOSED_WITH]->(dis:Disease {name: 'Hypertension'})
RETURN p.name AS Patient, p.age AS Age;
```

### 2.4 Solution
```cypher
MATCH (p:Patient {id: 'P002'})<-[:PRESCRIBED_TO]-(m:Medication)
RETURN m.name AS Medication, m.dosageForm AS Form;
```

### 2.5 Solution
```cypher
MATCH (dept:Department)-[:LOCATED_IN]->(h:Hospital {name: 'City General Hospital'})
RETURN dept.name AS Department, dept.floor AS Floor;
```

### 3.1 Solution
```cypher
MATCH (p:Patient)
RETURN p.gender AS Gender, count(p) AS Count
ORDER BY Count DESC;
```

### 3.2 Solution
```cypher
MATCH (p:Patient)
RETURN round(avg(p.age)) AS AverageAge;
```

### 3.3 Solution
```cypher
MATCH (d:Doctor)
RETURN d.specialty AS Specialty, count(d) AS DoctorCount
ORDER BY DoctorCount DESC;
```

### 3.4 Solution
```cypher
MATCH (d:Doctor)<-[:TREATED_BY]-(p:Patient)
RETURN d.name AS Doctor, count(p) AS PatientCount
ORDER BY PatientCount DESC;
```

### 3.5 Solution
```cypher
MATCH (p:Patient)-[:DIAGNOSED_WITH]->(d:Disease)
RETURN d.name AS Disease, count(p) AS PatientCount
ORDER BY PatientCount DESC
LIMIT 1;
```

### 4.1 Solution
```cypher
MATCH path = (p:Patient {id: 'P001'})-[:TREATED_BY]->(d:Doctor)-[:WORKS_IN]->
              (dept:Department)-[:LOCATED_IN]->(h:Hospital)
RETURN p.name AS Patient, d.name AS Doctor, dept.name AS Department, h.name AS Hospital;
```

### 4.2 Solution
```cypher
MATCH (m:Medication)-[:TREATS]->(d:Disease {name: 'Hypertension'})
RETURN m.name AS Medication, m.type AS Type;
```

### 4.3 Solution
```cypher
MATCH (p:Patient)-[:DIAGNOSED_WITH]->(d:Disease)
WITH p, count(d) AS diseaseCount
WHERE diseaseCount > 1
RETURN p.name AS Patient, diseaseCount AS NumberOfConditions
ORDER BY diseaseCount DESC;
```

### 4.4 Solution
```cypher
MATCH (d:Doctor {name: 'Dr. Emily Chen'})-[:WORKS_IN]->(dept:Department)-[:LOCATED_IN]->(h:Hospital)
RETURN d.name AS Doctor, dept.name AS Department, h.name AS Hospital;
```

### 4.5 Solution
```cypher
MATCH (p:Patient {id: 'P003'})
OPTIONAL MATCH (p)-[:DIAGNOSED_WITH]->(disease:Disease)
OPTIONAL MATCH (p)<-[:PRESCRIBED_TO]-(med:Medication)
OPTIONAL MATCH (p)-[:TREATED_BY]->(doc:Doctor)
RETURN p.name AS Patient,
       collect(DISTINCT disease.name) AS Diagnoses,
       collect(DISTINCT med.name) AS Medications,
       collect(DISTINCT doc.name) AS Doctors;
```

</details>

## Bonus Challenges

1. Find the oldest patient in the database
2. Find which hospital has the most departments
3. Find patients who have never had an appointment
4. Calculate the average years of experience for doctors in each specialty
5. Find all patients born in the 1960s

## Next Steps
Once you complete this exercise:
1. Check your answers against the solutions
2. Try modifying the queries to explore different data
3. Move on to Exercise 2 for intermediate challenges
4. Practice writing queries without looking at the solutions

## Tips for Success
- Use RETURN to see what data you have
- Start simple and add complexity gradually
- Use LIMIT when exploring large result sets
- Read error messages carefully - they usually tell you what's wrong
- The Neo4j Browser has auto-complete - use it!

Good luck! 🚀
