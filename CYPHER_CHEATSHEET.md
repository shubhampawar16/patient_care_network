# Neo4j Cypher Cheat Sheet

## Basic Syntax

### Nodes
```cypher
// Create node
CREATE (p:Patient {name: "John", age: 45})

// Match node
MATCH (p:Patient) RETURN p

// Match by property
MATCH (p:Patient {name: "John"}) RETURN p

// Match with WHERE
MATCH (p:Patient) WHERE p.age > 40 RETURN p
```

### Relationships
```cypher
// Create relationship
CREATE (p)-[:TREATED_BY]->(d)

// Match relationship
MATCH (p:Patient)-[:TREATED_BY]->(d:Doctor) RETURN p, d

// Relationship with properties
CREATE (p)-[:DIAGNOSED_WITH {date: date('2024-01-01'), severity: 'Moderate'}]->(d)

// Bidirectional
MATCH (a)--(b) RETURN a, b

// Any direction
MATCH (a)-[r]-(b) RETURN a, r, b
```

### Properties
```cypher
// Set property
SET p.lastVisit = date()

// Update property
MATCH (p:Patient {id: 'P001'})
SET p.age = 46

// Remove property
REMOVE p.temporary

// Add multiple properties
SET p += {phone: '555-1234', email: 'john@email.com'}
```

## CRUD Operations

### Create
```cypher
// Create single node
CREATE (p:Patient {name: "Jane", age: 30})

// Create multiple nodes
CREATE (p1:Patient {name: "Jane"}),
       (p2:Patient {name: "Bob"})

// Create with relationship
CREATE (p:Patient {name: "Jane"})-[:TREATED_BY]->(d:Doctor {name: "Smith"})
```

### Read (Query)
```cypher
// Return all
MATCH (p:Patient) RETURN p

// Return specific properties
MATCH (p:Patient) RETURN p.name, p.age

// Limit results
MATCH (p:Patient) RETURN p LIMIT 10

// Order results
MATCH (p:Patient) RETURN p.name ORDER BY p.age DESC

// Distinct values
MATCH (p:Patient) RETURN DISTINCT p.bloodType
```

### Update
```cypher
// Update property
MATCH (p:Patient {id: 'P001'})
SET p.age = 50

// Add label
MATCH (p:Patient)
SET p:PriorityPatient

// Update with WHERE
MATCH (p:Patient)
WHERE p.age >= 65
SET p.seniorCitizen = true
```

### Delete
```cypher
// Delete node (must have no relationships)
MATCH (p:Patient {id: 'P001'})
DELETE p

// Delete with relationships
MATCH (p:Patient {id: 'P001'})
DETACH DELETE p

// Delete all (DANGEROUS!)
MATCH (n) DETACH DELETE n

// Delete relationship only
MATCH (p:Patient)-[r:TREATED_BY]->(d:Doctor)
DELETE r
```

## Filtering (WHERE)

```cypher
// Simple condition
MATCH (p:Patient) WHERE p.age > 40 RETURN p

// Multiple conditions (AND)
MATCH (p:Patient)
WHERE p.age > 40 AND p.gender = 'M'
RETURN p

// OR condition
WHERE p.age < 18 OR p.age > 65

// IN operator
WHERE p.bloodType IN ['A+', 'O+']

// NOT
WHERE NOT p.age > 65

// Range
WHERE p.age >= 30 AND p.age <= 50

// NULL checks
WHERE p.email IS NOT NULL

// String matching
WHERE p.name STARTS WITH 'J'
WHERE p.name ENDS WITH 'son'
WHERE p.name CONTAINS 'oh'

// Regular expression
WHERE p.email =~ '.*@gmail.com'

// Property exists
WHERE exists(p.email)

// Relationship exists
WHERE (p)-[:DIAGNOSED_WITH]->()
```

## Aggregations

```cypher
// Count
MATCH (p:Patient) RETURN count(p)

// Count with condition
MATCH (p:Patient) WHERE p.age > 40 RETURN count(p)

// Average
MATCH (p:Patient) RETURN avg(p.age)

// Sum
MATCH (p:Patient) RETURN sum(p.age)

// Min/Max
MATCH (p:Patient) RETURN min(p.age), max(p.age)

// Group by
MATCH (p:Patient)
RETURN p.gender, count(p) AS count

// Multiple aggregations
MATCH (p:Patient)
RETURN p.gender,
       count(p) AS total,
       avg(p.age) AS avgAge,
       min(p.age) AS youngest
```

## Collections

```cypher
// Collect values
MATCH (p:Patient)-[:DIAGNOSED_WITH]->(d:Disease)
RETURN p.name, collect(d.name) AS diseases

// List comprehension
RETURN [x IN range(1,10) WHERE x % 2 = 0 | x^2]

// Unwind (expand list)
UNWIND ['A+', 'O+', 'B+'] AS bloodType
MATCH (p:Patient {bloodType: bloodType})
RETURN bloodType, count(p)

// List functions
RETURN size([1,2,3,4]) // 4
RETURN head([1,2,3]) // 1
RETURN last([1,2,3]) // 3
RETURN tail([1,2,3]) // [2,3]
```

## Pattern Matching

```cypher
// Simple path
MATCH (p:Patient)-[:TREATED_BY]->(d:Doctor)
RETURN p, d

// Multi-hop
MATCH (p:Patient)-[:TREATED_BY]->(d)-[:WORKS_IN]->(dept)
RETURN p, d, dept

// Variable length
MATCH (p:Patient)-[:TREATED_BY*1..3]->(d)
RETURN p, d

// Optional match (LEFT JOIN equivalent)
MATCH (p:Patient)
OPTIONAL MATCH (p)-[:DIAGNOSED_WITH]->(d)
RETURN p.name, d.name

// Multiple patterns
MATCH (p:Patient)-[:TREATED_BY]->(d:Doctor),
      (p)-[:DIAGNOSED_WITH]->(dis:Disease)
RETURN p, d, dis

// Pattern in WHERE
MATCH (p:Patient)
WHERE (p)-[:DIAGNOSED_WITH]->(:Disease {name: 'Diabetes'})
RETURN p
```

## WITH Clause

```cypher
// Pipe results
MATCH (p:Patient)
WITH p, p.age AS age
WHERE age > 40
RETURN p.name, age

// Aggregate then filter
MATCH (d:Doctor)<-[:TREATED_BY]-(p:Patient)
WITH d, count(p) AS patientCount
WHERE patientCount > 5
RETURN d.name, patientCount

// Chaining operations
MATCH (p:Patient)
WITH p
ORDER BY p.age DESC
LIMIT 10
WITH collect(p) AS topPatients
RETURN topPatients
```

## CASE Statements

```cypher
// Simple CASE
MATCH (p:Patient)
RETURN p.name,
       CASE
         WHEN p.age < 18 THEN 'Child'
         WHEN p.age < 65 THEN 'Adult'
         ELSE 'Senior'
       END AS ageGroup

// CASE with expression
MATCH (p:Patient)
RETURN p.name,
       CASE p.gender
         WHEN 'M' THEN 'Male'
         WHEN 'F' THEN 'Female'
         ELSE 'Other'
       END AS gender
```

## Functions

### String Functions
```cypher
// toLower, toUpper
RETURN toLower('HELLO') // 'hello'

// substring
RETURN substring('Hello World', 0, 5) // 'Hello'

// replace
RETURN replace('Hello World', 'World', 'Neo4j')

// split
RETURN split('a,b,c', ',') // ['a', 'b', 'c']

// trim
RETURN trim('  hello  ') // 'hello'
```

### Math Functions
```cypher
RETURN abs(-5) // 5
RETURN ceil(4.3) // 5
RETURN floor(4.7) // 4
RETURN round(4.5) // 5
RETURN sqrt(16) // 4
RETURN rand() // Random between 0 and 1
```

### Date Functions
```cypher
// Current date/time
RETURN date() // Current date
RETURN datetime() // Current datetime
RETURN time() // Current time

// Create specific date
RETURN date('2024-01-15')

// Extract parts
RETURN date().year, date().month, date().day

// Duration
RETURN duration.between(date('2024-01-01'), date())
```

### List Functions
```cypher
RETURN size([1,2,3]) // 3
RETURN head([1,2,3]) // 1
RETURN tail([1,2,3]) // [2,3]
RETURN last([1,2,3]) // 3
RETURN reverse([1,2,3]) // [3,2,1]
```

## Paths

```cypher
// Shortest path
MATCH p = shortestPath((p1:Patient)-[*]-(p2:Patient))
WHERE p1.id = 'P001' AND p2.id = 'P002'
RETURN p

// All shortest paths
MATCH p = allShortestPaths((p1)-[*]-(p2))
WHERE p1.id = 'P001' AND p2.id = 'P002'
RETURN p

// Path length
MATCH p = (a)-[*]-(b)
RETURN length(p)

// Nodes and relationships in path
MATCH p = (a)-[*1..3]-(b)
RETURN nodes(p), relationships(p)
```

## UNION

```cypher
// Combine results
MATCH (p:Patient) RETURN p.name AS name
UNION
MATCH (d:Doctor) RETURN d.name AS name

// UNION ALL (includes duplicates)
MATCH (p:Patient) RETURN p.name
UNION ALL
MATCH (d:Doctor) RETURN d.name
```

## Subqueries

```cypher
// EXISTS (Neo4j 4.1+)
MATCH (p:Patient)
WHERE EXISTS {
  MATCH (p)-[:DIAGNOSED_WITH]->(:Disease {chronic: true})
}
RETURN p

// COUNT (Neo4j 4.1+)
MATCH (p:Patient)
RETURN p.name, COUNT {
  (p)-[:DIAGNOSED_WITH]->()
} AS diagnosisCount
```

## Indexes and Constraints

```cypher
// Create index
CREATE INDEX patient_id_index FOR (p:Patient) ON (p.id)

// Create unique constraint
CREATE CONSTRAINT patient_id_unique FOR (p:Patient) REQUIRE p.id IS UNIQUE

// Show indexes
SHOW INDEXES

// Show constraints
SHOW CONSTRAINTS

// Drop index
DROP INDEX patient_id_index

// Drop constraint
DROP CONSTRAINT patient_id_unique
```

## Performance

```cypher
// Explain query plan
EXPLAIN
MATCH (p:Patient) WHERE p.age > 40 RETURN p

// Profile with execution stats
PROFILE
MATCH (p:Patient) WHERE p.age > 40 RETURN p

// Use parameters (better performance)
MATCH (p:Patient {id: $patientId}) RETURN p
```

## Common Patterns

### Find duplicate values
```cypher
MATCH (p:Patient)
WITH p.email AS email, collect(p) AS patients
WHERE size(patients) > 1
RETURN email, patients
```

### Pagination
```cypher
MATCH (p:Patient)
RETURN p
ORDER BY p.name
SKIP 20
LIMIT 10
```

### Conditional create (MERGE)
```cypher
MERGE (p:Patient {id: 'P001'})
ON CREATE SET p.created = datetime()
ON MATCH SET p.updated = datetime()
RETURN p
```

### Delete specific relationships
```cypher
MATCH (p:Patient {id: 'P001'})-[r:TREATED_BY]->()
DELETE r
```

### Find nodes with no relationships
```cypher
MATCH (p:Patient)
WHERE NOT (p)--()
RETURN p
```

## Tips & Best Practices

1. **Use parameters** for better performance and security
2. **Create indexes** on frequently queried properties
3. **Use PROFILE** to optimize slow queries
4. **Limit results** during development with LIMIT
5. **Use EXPLAIN** to understand query plans
6. **Be specific** with labels and relationship types
7. **Use MERGE** for upsert operations
8. **Batch large operations** to avoid memory issues
9. **Use WITH** to break complex queries into steps
10. **Comment your queries** with // for documentation

## Quick Reference Card

| Operation | Command |
|-----------|---------|
| Create node | `CREATE (n:Label {prop: value})` |
| Match node | `MATCH (n:Label) RETURN n` |
| Create relationship | `CREATE (a)-[:TYPE]->(b)` |
| Delete | `DETACH DELETE n` |
| Update | `SET n.prop = value` |
| Filter | `WHERE n.prop > value` |
| Count | `count(n)` |
| Order | `ORDER BY n.prop DESC` |
| Limit | `LIMIT 10` |
| Skip | `SKIP 20` |

---

**Print this cheat sheet and keep it handy while learning!** 📄
