#!/usr/bin/env python3
"""
Quick Setup Script for Patient Care Network Project
Helps users set up and verify their environment
"""

import os
import sys
from pathlib import Path

def print_header(text):
    """Print formatted header"""
    print("\n" + "="*60)
    print(text.center(60))
    print("="*60 + "\n")

def print_step(step_num, text):
    """Print step number with text"""
    print(f"\n📋 Step {step_num}: {text}")
    print("-" * 60)

def check_python_version():
    """Check if Python version is adequate"""
    if sys.version_info < (3, 8):
        print("❌ Python 3.8 or higher is required")
        print(f"   Current version: {sys.version}")
        return False
    print(f"✅ Python version: {sys.version.split()[0]}")
    return True

def check_neo4j_packages():
    """Check if required packages are installed"""
    required_packages = ['neo4j', 'pandas', 'faker']
    missing = []
    
    for package in required_packages:
        try:
            __import__(package)
            print(f"✅ {package} is installed")
        except ImportError:
            print(f"❌ {package} is NOT installed")
            missing.append(package)
    
    if missing:
        print(f"\n⚠️  Missing packages: {', '.join(missing)}")
        print("\nTo install, run:")
        print(f"   pip install {' '.join(missing)}")
        return False
    return True

def test_neo4j_connection():
    """Test connection to Neo4j"""
    try:
        from python.database import test_connection
        print("\n🔌 Testing Neo4j connection...")
        return test_connection()
    except Exception as e:
        print(f"❌ Connection test failed: {e}")
        return False

def check_file_structure():
    """Verify project structure"""
    required_dirs = [
        'schema',
        'data',
        'queries',
        'python',
        'exercises'
    ]
    
    required_files = [
        'README.md',
        'requirements.txt',
        'schema/01_create_schema.cypher',
        'python/config.py',
        'python/database.py'
    ]
    
    all_good = True
    
    print("\n📁 Checking project structure...")
    for dir_name in required_dirs:
        if os.path.isdir(dir_name):
            print(f"✅ Directory: {dir_name}/")
        else:
            print(f"❌ Missing directory: {dir_name}/")
            all_good = False
    
    for file_path in required_files:
        if os.path.isfile(file_path):
            print(f"✅ File: {file_path}")
        else:
            print(f"❌ Missing file: {file_path}")
            all_good = False
    
    return all_good

def setup_wizard():
    """Interactive setup wizard"""
    print_header("PATIENT CARE NETWORK - SETUP WIZARD")
    
    print("This wizard will help you set up your Neo4j learning project.")
    
    # Step 1: Check Python
    print_step(1, "Checking Python Environment")
    if not check_python_version():
        print("\n❌ Please install Python 3.8 or higher and try again.")
        return False
    
    # Step 2: Check project structure
    print_step(2, "Verifying Project Structure")
    if not check_file_structure():
        print("\n⚠️  Some files are missing. Please ensure you have all project files.")
    
    # Step 3: Check packages
    print_step(3, "Checking Required Python Packages")
    if not check_neo4j_packages():
        print("\n⚠️  Please install missing packages using:")
        print("   pip install -r requirements.txt")
        install = input("\nWould you like to try installing now? (y/n): ").lower()
        if install == 'y':
            os.system("pip install -r requirements.txt")
            print("\n✅ Packages installed. Please re-run this setup script.")
            return False
    
    # Step 4: Configure Neo4j connection
    print_step(4, "Neo4j Connection Configuration")
    print("\nCurrent configuration (python/config.py):")
    print("  URI: Check python/config.py")
    print("  User: neo4j (default)")
    print("  Password: Check python/config.py")
    
    modify = input("\nWould you like to modify the connection settings? (y/n): ").lower()
    if modify == 'y':
        print("\nPlease edit python/config.py manually with your Neo4j credentials.")
        print("Default values:")
        print("  URI: bolt://localhost:7687")
        print("  User: neo4j")
        print("  Password: password123 (change this!)")
        input("\nPress Enter when done...")
    
    # Step 5: Test connection
    print_step(5, "Testing Neo4j Connection")
    if not test_neo4j_connection():
        print("\n❌ Cannot connect to Neo4j. Please check:")
        print("   1. Neo4j is running")
        print("   2. Connection settings in python/config.py are correct")
        print("   3. Credentials are correct")
        return False
    
    # Step 6: Load schema
    print_step(6, "Database Setup")
    load_schema = input("\nWould you like to load the schema now? (y/n): ").lower()
    if load_schema == 'y':
        try:
            from python.database import run_cypher_file
            print("\n📊 Loading schema...")
            run_cypher_file('schema/01_create_schema.cypher')
            print("\n📊 Creating indexes...")
            run_cypher_file('schema/02_create_indexes.cypher')
            print("\n📊 Creating constraints...")
            run_cypher_file('schema/03_create_constraints.cypher')
            print("\n✅ Database schema loaded successfully!")
        except Exception as e:
            print(f"\n❌ Error loading schema: {e}")
            print("   You can load it manually through Neo4j Browser")
    
    # Step 7: Generate additional data
    print_step(7, "Sample Data Generation")
    generate = input("\nWould you like to generate additional sample data? (y/n): ").lower()
    if generate == 'y':
        try:
            num = input("How many patients to generate? (default 20): ").strip() or "20"
            os.system(f"python python/generate_data.py")
        except Exception as e:
            print(f"\n⚠️  Error: {e}")
    
    # Final summary
    print_header("SETUP COMPLETE!")
    print("✅ Your Patient Care Network project is ready!")
    print("\n📚 Next Steps:")
    print("   1. Open Neo4j Browser: http://localhost:7474")
    print("   2. Run queries from queries/ folder")
    print("   3. Complete exercises in exercises/ folder")
    print("   4. Try Python examples: python python/query_examples.py")
    print("\n📖 Documentation: See README.md for detailed instructions")
    print("\n🎓 Happy Learning!")
    
    return True

def quick_start_menu():
    """Show quick start menu"""
    while True:
        print_header("PATIENT CARE NETWORK - QUICK START")
        print("1. Run Setup Wizard")
        print("2. Test Database Connection")
        print("3. Load Schema and Sample Data")
        print("4. Generate Additional Data")
        print("5. Run Query Examples")
        print("6. View Project Structure")
        print("0. Exit")
        print("\n" + "="*60)
        
        choice = input("\nEnter your choice (0-6): ").strip()
        
        if choice == '0':
            print("\n👋 Goodbye!")
            break
        
        elif choice == '1':
            setup_wizard()
            input("\nPress Enter to continue...")
        
        elif choice == '2':
            test_neo4j_connection()
            input("\nPress Enter to continue...")
        
        elif choice == '3':
            try:
                from python.database import run_cypher_file
                print("\n📊 Loading schema and data...")
                run_cypher_file('schema/01_create_schema.cypher')
                run_cypher_file('schema/02_create_indexes.cypher')
                run_cypher_file('schema/03_create_constraints.cypher')
                print("\n✅ Done!")
            except Exception as e:
                print(f"\n❌ Error: {e}")
            input("\nPress Enter to continue...")
        
        elif choice == '4':
            os.system("python python/generate_data.py")
            input("\nPress Enter to continue...")
        
        elif choice == '5':
            os.system("python python/query_examples.py")
            input("\nPress Enter to continue...")
        
        elif choice == '6':
            os.system("tree -L 2" if os.name != 'nt' else "dir /s")
            input("\nPress Enter to continue...")
        
        else:
            print("\n❌ Invalid choice. Please try again.")
            input("\nPress Enter to continue...")

if __name__ == "__main__":
    try:
        quick_start_menu()
    except KeyboardInterrupt:
        print("\n\n👋 Setup interrupted. Goodbye!")
    except Exception as e:
        print(f"\n❌ Unexpected error: {e}")
