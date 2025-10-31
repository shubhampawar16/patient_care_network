"""
Neo4j Database Connection Handler
Provides methods for connecting to Neo4j and executing queries
"""

from neo4j import GraphDatabase
from neo4j.exceptions import ServiceUnavailable, AuthError
import logging
from typing import List, Dict, Any, Optional
import config

# Setup logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)


class Neo4jConnection:
    """
    Manages Neo4j database connections and query execution
    """
    
    def __init__(self, uri: str = None, user: str = None, password: str = None, database: str = None):
        """
        Initialize Neo4j connection
        
        Args:
            uri: Neo4j connection URI
            user: Database username
            password: Database password
            database: Database name
        """
        # Use provided values or fall back to config
        self.uri = uri or config.NEO4J_URI
        self.user = user or config.NEO4J_USER
        self.password = password or config.NEO4J_PASSWORD
        self.database = database or config.NEO4J_DATABASE
        
        self.driver = None
        self._connect()
    
    def _connect(self):
        """Establish connection to Neo4j database"""
        try:
            self.driver = GraphDatabase.driver(
                self.uri,
                auth=(self.user, self.password),
                connection_timeout=config.CONNECTION_TIMEOUT,
                max_connection_lifetime=config.MAX_CONNECTION_LIFETIME
            )
            # Verify connectivity
            self.driver.verify_connectivity()
            logger.info(f"Successfully connected to Neo4j at {self.uri}")
        except AuthError as e:
            logger.error(f"Authentication failed: {e}")
            raise
        except ServiceUnavailable as e:
            logger.error(f"Could not connect to Neo4j: {e}")
            raise
        except Exception as e:
            logger.error(f"Unexpected error during connection: {e}")
            raise
    
    def close(self):
        """Close the database connection"""
        if self.driver:
            self.driver.close()
            logger.info("Database connection closed")
    
    def execute_query(self, query: str, parameters: Dict = None) -> List[Dict[str, Any]]:
        """
        Execute a Cypher query and return results
        
        Args:
            query: Cypher query string
            parameters: Query parameters dictionary
            
        Returns:
            List of result records as dictionaries
        """
        if parameters is None:
            parameters = {}
        
        try:
            with self.driver.session(database=self.database) as session:
                result = session.run(query, parameters)
                records = [dict(record) for record in result]
                logger.info(f"Query executed successfully, returned {len(records)} records")
                return records
        except Exception as e:
            logger.error(f"Query execution failed: {e}")
            logger.error(f"Query: {query}")
            raise
    
    def execute_write(self, query: str, parameters: Dict = None) -> Dict[str, Any]:
        """
        Execute a write transaction (CREATE, UPDATE, DELETE)
        
        Args:
            query: Cypher query string
            parameters: Query parameters dictionary
            
        Returns:
            Transaction summary
        """
        if parameters is None:
            parameters = {}
        
        try:
            with self.driver.session(database=self.database) as session:
                result = session.write_transaction(lambda tx: tx.run(query, parameters))
                summary = {
                    "nodes_created": result.summary().counters.nodes_created,
                    "nodes_deleted": result.summary().counters.nodes_deleted,
                    "relationships_created": result.summary().counters.relationships_created,
                    "relationships_deleted": result.summary().counters.relationships_deleted,
                    "properties_set": result.summary().counters.properties_set
                }
                logger.info(f"Write transaction completed: {summary}")
                return summary
        except Exception as e:
            logger.error(f"Write transaction failed: {e}")
            logger.error(f"Query: {query}")
            raise
    
    def execute_batch(self, queries: List[tuple]) -> List[Dict[str, Any]]:
        """
        Execute multiple queries in a single transaction
        
        Args:
            queries: List of (query, parameters) tuples
            
        Returns:
            List of results for each query
        """
        results = []
        
        def batch_transaction(tx):
            for query, params in queries:
                result = tx.run(query, params or {})
                results.append([dict(record) for record in result])
        
        try:
            with self.driver.session(database=self.database) as session:
                session.write_transaction(batch_transaction)
                logger.info(f"Batch transaction completed with {len(queries)} queries")
                return results
        except Exception as e:
            logger.error(f"Batch transaction failed: {e}")
            raise
    
    def verify_connection(self) -> bool:
        """
        Verify database connection is active
        
        Returns:
            True if connection is valid
        """
        try:
            self.driver.verify_connectivity()
            logger.info("Connection verified successfully")
            return True
        except Exception as e:
            logger.error(f"Connection verification failed: {e}")
            return False
    
    def get_database_info(self) -> Dict[str, Any]:
        """
        Get information about the database
        
        Returns:
            Dictionary with database statistics
        """
        query = """
        MATCH (n)
        WITH labels(n)[0] as label, count(n) as count
        RETURN label, count
        ORDER BY count DESC
        """
        
        try:
            results = self.execute_query(query)
            
            # Get total relationship count
            rel_query = "MATCH ()-[r]->() RETURN count(r) as relationshipCount"
            rel_count = self.execute_query(rel_query)[0]['relationshipCount']
            
            return {
                "node_counts": results,
                "total_relationships": rel_count
            }
        except Exception as e:
            logger.error(f"Failed to get database info: {e}")
            return {}
    
    def clear_database(self, confirm: bool = False) -> Dict[str, Any]:
        """
        Clear all data from the database (DANGEROUS!)
        
        Args:
            confirm: Must be True to execute
            
        Returns:
            Summary of deletion
        """
        if not confirm:
            logger.warning("Database clear requires confirmation. Set confirm=True")
            return {"error": "Confirmation required"}
        
        query = "MATCH (n) DETACH DELETE n"
        logger.warning("Clearing entire database!")
        return self.execute_write(query)
    
    def __enter__(self):
        """Context manager entry"""
        return self
    
    def __exit__(self, exc_type, exc_val, exc_tb):
        """Context manager exit"""
        self.close()


# Utility functions

def test_connection():
    """Test database connection"""
    try:
        with Neo4jConnection() as db:
            if db.verify_connection():
                print("✅ Connection successful!")
                info = db.get_database_info()
                print("\n📊 Database Statistics:")
                print(f"Total Relationships: {info.get('total_relationships', 0)}")
                print("\nNode Counts:")
                for item in info.get('node_counts', []):
                    print(f"  {item['label']}: {item['count']}")
                return True
            else:
                print("❌ Connection failed!")
                return False
    except Exception as e:
        print(f"❌ Error: {e}")
        return False


def run_cypher_file(filepath: str) -> bool:
    """
    Run a Cypher script file
    
    Args:
        filepath: Path to .cypher file
        
    Returns:
        True if successful
    """
    try:
        with open(filepath, 'r') as f:
            queries = f.read()
        
        # Split by semicolon and filter empty queries
        query_list = [q.strip() for q in queries.split(';') if q.strip() and not q.strip().startswith('//')]
        
        with Neo4jConnection() as db:
            for i, query in enumerate(query_list, 1):
                try:
                    db.execute_write(query)
                    print(f"✅ Executed query {i}/{len(query_list)}")
                except Exception as e:
                    print(f"❌ Error in query {i}: {e}")
                    continue
        
        print(f"\n✅ Successfully processed {filepath}")
        return True
    except Exception as e:
        print(f"❌ Failed to process file: {e}")
        return False


if __name__ == "__main__":
    # Test the connection when run directly
    print("Testing Neo4j Connection...")
    print("=" * 50)
    test_connection()
