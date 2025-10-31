# Getting Started with Neo4j - Patient Care Network Project

## Welcome! 🎉

Congratulations on starting your Neo4j learning journey! This guide will walk you through everything you need to know to get started with graph databases using a practical healthcare example.

## What You'll Learn

- **Graph Database Basics**: Nodes, relationships, and properties
- **Cypher Query Language**: Neo4j's powerful query language
- **Real-World Application**: Healthcare data modeling
- **Python Integration**: Query Neo4j programmatically
- **Best Practices**: Indexing, constraints, and optimization

## Installation Guide

### Step 1: Install Neo4j

Choose one of these options:

#### Option A: Neo4j Desktop (Recommended for Beginners)

1. Go to https://neo4j.com/download/
2. Download Neo4j Desktop for your OS
3. Install and launch Neo4j Desktop
4. Click "New" → "Create Project"
5. Click "Add" → "Local DBMS"
6. Name it "PatientCareNetwork"
7. Set password (remember this!)
8. Click "Create"
9. Click "Start" to launch the database
10. Click "Open" to access Neo4j Browser

#### Option B: Neo4j Aura (Cloud, Free Tier)

1. Go to https://neo4j.com/cloud/aura/
2. Sign up for free account
3. Create new free instance
4. Save connection credentials (you'll need these!)
5. Wait for instance to be ready
6. Click "Open" to access Neo4j Browser

#### Option C: Docker (For Advanced Users)

```bash
docker run \
    --name neo4j-patient-care \
    -p 7474:7474 -p 7687:7687 \
    -e NEO4J_AUTH=neo4j/password123 \
    neo4j:latest
```

Access at http://localhost:7474

### Step 2: Install Python and Dependencies

1. **Install Python 3.8+**: Download from https://python.org

2. **Navigate to project directory**:
```bash
cd patient_care_network
```

3. **Install required packages**:
```bash
pip install -r requirements.txt
```

Or install individually:
```bash
pip install neo4j pandas faker python-dotenv
```

### Step 3: Configure Connection

Edit `python/config.py` with your Neo4j credentials:

```python
NEO4J_URI = "bolt://localhost:7687"  # Your Neo4j URI
NEO4J_USER = "neo4j"                  # Username
NEO4J_PASSWORD = "your-password"      # Your password
```

For Aura users:
```python
NEO4J_URI = "neo4j+s://xxxxx.databases.neo4j.io"
```

### Step 4: Verify Installation

Run the test script:
```bash
python python/database.py
```

You should see: ✅ Connection successful!

## Loading the Database

### Method 1: Using Neo4j Browser (Recommended for First Time)

1. Open Neo4j Browser (http://localhost:7474)
2. Copy the entire content of `schema/01_create_schema.cypher`
3. Paste into Neo4j Browser query window
4. Click the "Run" button (or press Ctrl/Cmd + Enter)
5. Wait for completion (~30 seconds)
6. Repeat for `schema/02_create_indexes.cypher`
7. Repeat for `schema/03_create_constraints.cypher`

### Method 2: Using Python

```bash
python setup.py
```

Follow the setup wizard prompts.

### Method 3: Using Cypher Shell

```bash
cat schema/01_create_schema.cypher | cypher-shell -u neo4j -p your-password
```

## Verifying Your Setup

### In Neo4j Browser:

Run this query to see what you have:
```cypher
MATCH (n)
RETURN labels(n)[0] as Type, count(n) as Count
ORDER BY Count DESC
```

You should see:
- Patients: 10
- Doctors: 8
- Diseases: 10
- Medications: 8
- Hospitals: 3
- Departments: 8
- Appointments: 5
- Lab Tests: 4
- Admissions: 2

### Using Python:

```bash
python python/query_examples.py
```

This launches an interactive query tool.

## Your First Queries

Open Neo4j Browser and try these:

### 1. See All Patients
```cypher
MATCH (p:Patient)
RETURN p.name, p.age
LIMIT 5
```

### 2. Find a Specific Patient
```cypher
MATCH (p:Patient {id: 'P001'})
RETURN p
```

### 3. See Patient-Doctor Relationships
```cypher
MATCH (p:Patient)-[:TREATED_BY]->(d:Doctor)
RETURN p.name AS Patient, d.name AS Doctor
LIMIT 10
```

### 4. Visualize a Patient's Network
```cypher
MATCH path = (p:Patient {id: 'P001'})-[*1..2]-()
RETURN path
```

Click the "Graph" view to see the visualization!

## Learning Path

### Week 1: Basics
- ✅ Complete installation
- ✅ Load sample data
- ✅ Run first queries
- 📚 Read: `queries/basic_queries.cypher`
- 🎯 Complete: `exercises/exercise_01.md`

### Week 2: Intermediate
- 📚 Study: `queries/intermediate_queries.cypher`
- 🎯 Complete: `exercises/exercise_02.md`
- 💻 Run: `python/query_examples.py`
- 🔨 Practice: Modify existing queries

### Week 3: Advanced
- 📚 Explore: `queries/advanced_queries.cypher`
- 💻 Generate more data: `python/generate_data.py`
- 🔨 Build: Your own analytical queries
- 🎓 Project: Create a simple dashboard

## Common Issues & Solutions

### Issue: Can't connect to Neo4j
**Solution:**
1. Verify Neo4j is running (green play button in Desktop)
2. Check URI in config.py matches your setup
3. Verify password is correct
4. Check ports 7474 and 7687 are not blocked

### Issue: "Permission denied" error
**Solution:**
```bash
# On Mac/Linux
chmod +x setup.py

# Or run with python explicitly
python setup.py
```

### Issue: Module not found
**Solution:**
```bash
pip install --upgrade neo4j pandas faker
```

### Issue: Database is empty after loading schema
**Solution:**
- Make sure you ran the entire script (scroll to the end)
- Check for error messages in Neo4j Browser
- Try running `schema/01_create_schema.cypher` again

### Issue: Queries returning no results
**Solution:**
- Verify data is loaded: `MATCH (n) RETURN count(n)`
- Check node labels: `CALL db.labels()`
- Review relationship types: `CALL db.relationshipTypes()`

## Tips for Success

### Neo4j Browser Tips:
- **Ctrl/Cmd + Enter**: Run query
- **Ctrl/Cmd + U**: Toggle to full screen
- **Click nodes**: See properties
- **Double-click nodes**: Expand relationships
- **Favorites**: Star queries you use often

### Cypher Query Tips:
- Start simple, add complexity gradually
- Use `LIMIT` when exploring large datasets
- Comment your queries with `//`
- Use meaningful variable names
- Format queries for readability

### Learning Tips:
- Practice every day (even 15 minutes helps!)
- Type queries yourself (don't just copy-paste)
- Experiment with modifications
- Read error messages carefully
- Join Neo4j Community forum for help

## Resources

### Official Documentation
- Neo4j Docs: https://neo4j.com/docs/
- Cypher Manual: https://neo4j.com/docs/cypher-manual/current/
- Python Driver: https://neo4j.com/docs/python-manual/current/

### Learning Resources
- GraphAcademy (Free Courses): https://graphacademy.neo4j.com/
- Neo4j YouTube Channel: https://youtube.com/neo4j
- Community Forum: https://community.neo4j.com/

### Project Resources
- README.md - Project overview
- queries/ - Example queries by difficulty
- exercises/ - Practice exercises with solutions
- python/ - Python integration examples

## Next Steps

1. **Complete Exercise 1**: Start with `exercises/exercise_01.md`
2. **Explore the Data**: Open Neo4j Browser and click around
3. **Try Python Examples**: Run `python/query_examples.py`
4. **Generate More Data**: Use `python/generate_data.py` to add patients
5. **Join the Community**: Share your progress!

## Getting Help

If you're stuck:

1. **Check the docs**: Most answers are in the Cypher manual
2. **Review examples**: Look at similar queries in the queries/ folder
3. **Read error messages**: They usually tell you what's wrong
4. **Ask for help**: 
   - Neo4j Community: https://community.neo4j.com/
   - Stack Overflow: Tag `neo4j` and `cypher`
   - Discord: Neo4j Discord server

## Project Goals

By completing this project, you will:
- ✅ Understand graph database concepts
- ✅ Write proficient Cypher queries
- ✅ Model real-world data as graphs
- ✅ Integrate Neo4j with Python
- ✅ Perform graph analytics
- ✅ Build practical healthcare applications

## Your Journey Starts Now! 🚀

Remember: Every expert was once a beginner. Take it one step at a time, practice regularly, and don't be afraid to experiment!

**Pro tip**: Keep a "learning journal" where you write down:
- Queries that worked well
- Problems you solved
- Interesting patterns you discovered
- Questions you have

Good luck with your Neo4j journey! 🎓

---

**Need help?** Open an issue or reach out to the Neo4j community!

**Found a bug?** Please report it so we can fix it!

**Have suggestions?** We'd love to hear them!
