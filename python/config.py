"""
Configuration file for Neo4j connection
Update these values with your Neo4j instance details
"""

# Neo4j Connection Settings
NEO4J_URI = "bolt://localhost:7687"  # or "neo4j://localhost:7687" for newer versions
NEO4J_USER = "neo4j"
NEO4J_PASSWORD = "Shubham@1997"  # Change this to your password
NEO4J_DATABASE = "PatientCareNetwork"  # Default database name

# For Neo4j Aura (cloud):
# NEO4J_URI = "neo4j+s://xxxxx.databases.neo4j.io"
# NEO4J_USER = "neo4j"
# NEO4J_PASSWORD = "your-aura-password"

# Connection timeout settings
CONNECTION_TIMEOUT = 30
MAX_CONNECTION_LIFETIME = 3600

# Query settings
MAX_RETRY_ATTEMPTS = 3
QUERY_TIMEOUT = 30

def get_config():
    """Returns configuration as a dictionary"""
    return {
        "uri": NEO4J_URI,
        "user": NEO4J_USER,
        "password": NEO4J_PASSWORD,
        "database": NEO4J_DATABASE,
        "connection_timeout": CONNECTION_TIMEOUT,
        "max_connection_lifetime": MAX_CONNECTION_LIFETIME
    }


