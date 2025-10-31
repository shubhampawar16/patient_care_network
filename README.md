# Patient Care Network - Neo4j Starter Project

## Project Overview
This project models a healthcare patient care network using Neo4j graph database. It tracks patients, doctors, hospitals, diseases, treatments, medications, and their relationships.

## Prerequisites
- Neo4j Desktop (4.x or 5.x) OR Neo4j Aura account
- Python 3.8+
- Basic understanding of graph databases

## Installation Steps

### Option 1: Neo4j Desktop (Recommended for Beginners)
1. Download Neo4j Desktop from https://neo4j.com/download/
2. Install and create a new project
3. Create a new database (DBMS)
   - Name: PatientCareNetwork
   - Password: Set a password (e.g., "password123")
   - Version: 5.x (latest)
4. Start the database
5. Open Neo4j Browser (automatically opens or click "Open")

### Option 2: Neo4j Aura (Cloud-based)
1. Sign up at https://neo4j.com/cloud/aura/
2. Create a free instance
3. Save the connection credentials

### Option 3: Docker
```bash
docker run \
    --name neo4j-patient-care \
    -p7474:7474 -p7687:7687 \
    -e NEO4J_AUTH=neo4j/password123 \
    neo4j:latest
```

## Python Environment Setup

```bash
# Create virtual environment
python -m venv venv

# Activate virtual environment
# On Windows:
venv\Scripts\activate
# On Mac/Linux:
source venv/bin/activate

# Install required packages
pip install neo4j pandas faker
```

## Project Structure
```
patient_care_network/
├── README.md
├── requirements.txt
├── schema/
│   ├── 01_create_schema.cypher
│   ├── 02_create_indexes.cypher
│   └── 03_create_constraints.cypher
├── data/
│   ├── sample_data.cypher
│   └── generate_data.py
├── queries/
│   ├── basic_queries.cypher
│   ├── intermediate_queries.cypher
│   └── advanced_queries.cypher
├── python/
│   ├── config.py
│   ├── database.py
│   ├── insert_data.py
│   ├── query_examples.py
│   └── analytics.py
├── exercises/
│   ├── exercise_01.md
│   ├── exercise_02.md
│   └── solutions/
└── visualizations/
    └── sample_queries.md
```

## Quick Start Guide

### Step 1: Create Database Schema
Open Neo4j Browser and run scripts in order:
1. `schema/01_create_schema.cypher`
2. `schema/03_create_constraints_FIXED.cypher`
3. `schema/02_create_indexes_REVISED.cypher`

### Step 2: Load Sample Data
Run in Neo4j Browser:
```cypher
// Copy and paste content from data/sample_data.cypher
```

OR use Python script:
```bash
python python/generate_data.py
```

### Step 3: Run Sample Queries
Explore the database:
```bash
python python/query_examples.py
```

## Data Model

### Nodes
- **Patient**: Stores patient demographic and contact information
- **Doctor**: Healthcare providers with specializations
- **Hospital**: Healthcare facilities
- **Department**: Hospital departments (Cardiology, Neurology, etc.)
- **Disease**: Medical conditions with ICD-10 codes
- **Medication**: Drugs and prescriptions
- **Treatment**: Treatment procedures and therapies
- **Appointment**: Scheduled visits
- **LabTest**: Laboratory tests and results

### Relationships
- **TREATED_BY**: Patient → Doctor
- **DIAGNOSED_WITH**: Patient → Disease
- **PRESCRIBED**: Doctor → Medication → Patient
- **ADMITTED_TO**: Patient → Hospital
- **WORKS_AT**: Doctor → Hospital/Department
- **HAS_APPOINTMENT**: Patient → Appointment → Doctor
- **UNDERWENT**: Patient → Treatment
- **PERFORMED**: Doctor → Treatment → Patient
- **ORDERED**: Doctor → LabTest → Patient
- **REFERRED_TO**: Doctor → Doctor

## Learning Path

### Week 1: Basics
- Understand nodes and relationships
- Create simple queries (MATCH, CREATE, RETURN)
- Practice CRUD operations
- Complete Exercise 01

### Week 2: Intermediate
- Work with patterns and path queries
- Use WHERE clauses and filtering
- Aggregations and grouping
- Complete Exercise 02

### Week 3: Advanced
- Complex pattern matching
- Graph algorithms (shortest path, etc.)
- Performance optimization
- Build custom analytics

## Key Cypher Patterns

### Creating Data
```cypher
CREATE (p:Patient {name: "John Doe", age: 45})
```

### Finding Data
```cypher
MATCH (p:Patient) WHERE p.age > 40 RETURN p
```

### Creating Relationships
```cypher
MATCH (p:Patient), (d:Doctor)
WHERE p.id = "P001" AND d.id = "D001"
CREATE (p)-[:TREATED_BY]->(d)
```

### Pattern Matching
```cypher
MATCH (p:Patient)-[:DIAGNOSED_WITH]->(disease:Disease)
RETURN p.name, disease.name
```

## Resources
- Neo4j Documentation: https://neo4j.com/docs/
- Cypher Manual: https://neo4j.com/docs/cypher-manual/current/
- Neo4j GraphAcademy: https://graphacademy.neo4j.com/
- Community Forum: https://community.neo4j.com/

## Next Steps
1. Complete all exercises in the `exercises/` folder
2. Modify the schema to add new node types (Insurance, Pharmacy, etc.)
3. Implement additional analytics queries
4. Build a simple web interface using Flask/FastAPI
5. Explore Neo4j Graph Data Science library

## Troubleshooting

### Can't connect to database?
- Verify database is running
- Check connection credentials
- Ensure ports 7474 (HTTP) and 7687 (Bolt) are open

### Queries running slow?
- Create indexes on frequently queried properties
- Use PROFILE to analyze query performance
- Consider using parameters in queries

### Out of memory?
- Adjust heap size in neo4j.conf
- Use LIMIT clause in queries during development
- Consider pagination for large result sets

## Support
For questions or issues, refer to Neo4j documentation or community forums.

Happy Learning! 🚀
