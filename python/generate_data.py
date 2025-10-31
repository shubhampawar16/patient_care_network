"""
Generate additional sample data for the Patient Care Network
Uses Faker library to create realistic patient and healthcare data
"""

from faker import Faker
import random
from datetime import datetime, timedelta
from typing import List
from database import Neo4jConnection
import logging

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

fake = Faker()

# Constants
BLOOD_TYPES = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-']
INSURANCE_PROVIDERS = ['BlueCross', 'Aetna', 'UnitedHealth', 'Cigna', 'Medicare', 'Medicaid']
APPOINTMENT_TYPES = ['Follow-up', 'Initial Consultation', 'Emergency', 'Routine Checkup', 'Procedure']
APPOINTMENT_STATUSES = ['Scheduled', 'Completed', 'Cancelled', 'No-show']


class DataGenerator:
    """Generate sample healthcare data"""
    
    def __init__(self, db_connection: Neo4jConnection):
        self.db = db_connection
        self.patient_ids = []
        self.doctor_ids = []
        self.disease_ids = []
        self.medication_ids = []
        
    def load_existing_ids(self):
        """Load existing IDs from database"""
        # Get existing patients
        query = "MATCH (p:Patient) RETURN p.id AS id"
        results = self.db.execute_query(query)
        self.patient_ids = [r['id'] for r in results]
        
        # Get existing doctors
        query = "MATCH (d:Doctor) RETURN d.id AS id"
        results = self.db.execute_query(query)
        self.doctor_ids = [r['id'] for r in results]
        
        # Get existing diseases
        query = "MATCH (d:Disease) RETURN d.id AS id"
        results = self.db.execute_query(query)
        self.disease_ids = [r['id'] for r in results]
        
        # Get existing medications
        query = "MATCH (m:Medication) RETURN m.id AS id"
        results = self.db.execute_query(query)
        self.medication_ids = [r['id'] for r in results]
        
        logger.info(f"Loaded {len(self.patient_ids)} patients, {len(self.doctor_ids)} doctors")
    
    def generate_patients(self, count: int = 20) -> List[str]:
        """
        Generate random patients
        
        Args:
            count: Number of patients to generate
            
        Returns:
            List of generated patient IDs
        """
        new_patient_ids = []
        
        for i in range(count):
            patient_id = f"P{len(self.patient_ids) + i + 1:03d}"
            
            gender = random.choice(['M', 'F'])
            if gender == 'M':
                name = fake.name_male()
            else:
                name = fake.name_female()
            
            # Generate age between 1 and 90
            age = random.randint(1, 90)
            dob = datetime.now() - timedelta(days=age*365 + random.randint(0, 365))
            
            query = """
            CREATE (p:Patient {
                id: $id,
                name: $name,
                dob: date($dob),
                age: $age,
                gender: $gender,
                bloodType: $bloodType,
                phone: $phone,
                email: $email,
                address: $address,
                emergencyContact: $emergencyContact,
                emergencyPhone: $emergencyPhone,
                insuranceProvider: $insuranceProvider,
                insuranceId: $insuranceId
            })
            RETURN p.id AS id
            """
            
            params = {
                'id': patient_id,
                'name': name,
                'dob': dob.strftime('%Y-%m-%d'),
                'age': age,
                'gender': gender,
                'bloodType': random.choice(BLOOD_TYPES),
                'phone': fake.phone_number(),
                'email': fake.email(),
                'address': fake.address().replace('\n', ', '),
                'emergencyContact': fake.name(),
                'emergencyPhone': fake.phone_number(),
                'insuranceProvider': random.choice(INSURANCE_PROVIDERS),
                'insuranceId': fake.bothify(text='??######')
            }
            
            try:
                result = self.db.execute_query(query, params)
                new_patient_ids.append(patient_id)
                self.patient_ids.append(patient_id)
                logger.info(f"Created patient: {patient_id} - {name}")
            except Exception as e:
                logger.error(f"Failed to create patient {patient_id}: {e}")
        
        logger.info(f"Generated {len(new_patient_ids)} new patients")
        return new_patient_ids
    
    def assign_doctors_to_patients(self, patient_ids: List[str] = None):
        """Assign doctors to patients"""
        if patient_ids is None:
            patient_ids = self.patient_ids
        
        for patient_id in patient_ids:
            # Assign 1-2 doctors per patient
            num_doctors = random.randint(1, 2)
            selected_doctors = random.sample(self.doctor_ids, min(num_doctors, len(self.doctor_ids)))
            
            for i, doctor_id in enumerate(selected_doctors):
                query = """
                MATCH (p:Patient {id: $patient_id}), (d:Doctor {id: $doctor_id})
                CREATE (p)-[:TREATED_BY {
                    since: date($since),
                    primaryCare: $primaryCare,
                    status: 'Active'
                }]->(d)
                """
                
                params = {
                    'patient_id': patient_id,
                    'doctor_id': doctor_id,
                    'since': (datetime.now() - timedelta(days=random.randint(30, 1825))).strftime('%Y-%m-%d'),
                    'primaryCare': i == 0  # First doctor is primary
                }
                
                try:
                    self.db.execute_write(query, params)
                except Exception as e:
                    logger.error(f"Failed to assign doctor {doctor_id} to patient {patient_id}: {e}")
        
        logger.info(f"Assigned doctors to {len(patient_ids)} patients")
    
    def assign_diagnoses(self, patient_ids: List[str] = None):
        """Assign diseases to patients"""
        if patient_ids is None:
            patient_ids = self.patient_ids
        
        for patient_id in patient_ids:
            # Assign 0-3 diseases per patient
            num_diseases = random.randint(0, 3)
            if num_diseases > 0:
                selected_diseases = random.sample(self.disease_ids, min(num_diseases, len(self.disease_ids)))
                
                for disease_id in selected_diseases:
                    query = """
                    MATCH (p:Patient {id: $patient_id}), (d:Disease {id: $disease_id})
                    CREATE (p)-[:DIAGNOSED_WITH {
                        diagnosisDate: date($diagnosisDate),
                        severity: $severity,
                        status: $status
                    }]->(d)
                    """
                    
                    params = {
                        'patient_id': patient_id,
                        'disease_id': disease_id,
                        'diagnosisDate': (datetime.now() - timedelta(days=random.randint(30, 1825))).strftime('%Y-%m-%d'),
                        'severity': random.choice(['Mild', 'Moderate', 'Severe']),
                        'status': random.choice(['Active', 'Managed', 'In Treatment', 'Resolved'])
                    }
                    
                    try:
                        self.db.execute_write(query, params)
                    except Exception as e:
                        logger.error(f"Failed to assign disease {disease_id} to patient {patient_id}: {e}")
        
        logger.info(f"Assigned diagnoses to {len(patient_ids)} patients")
    
    def create_prescriptions(self, patient_ids: List[str] = None):
        """Create medication prescriptions for patients"""
        if patient_ids is None:
            patient_ids = self.patient_ids
        
        for patient_id in patient_ids:
            # Get patient's doctors and diseases
            query = """
            MATCH (p:Patient {id: $patient_id})-[:TREATED_BY]->(doc:Doctor)
            OPTIONAL MATCH (p)-[:DIAGNOSED_WITH]->(d:Disease)
            RETURN doc.id AS doctor_id, collect(d.id) AS disease_ids
            LIMIT 1
            """
            
            result = self.db.execute_query(query, {'patient_id': patient_id})
            if not result:
                continue
            
            doctor_id = result[0]['doctor_id']
            disease_ids = result[0]['disease_ids']
            
            # Prescribe 0-3 medications
            num_meds = random.randint(0, 3)
            if num_meds > 0:
                selected_meds = random.sample(self.medication_ids, min(num_meds, len(self.medication_ids)))
                
                for med_id in selected_meds:
                    query = """
                    MATCH (p:Patient {id: $patient_id}), (doc:Doctor {id: $doctor_id}), (m:Medication {id: $med_id})
                    CREATE (doc)-[:PRESCRIBED {
                        prescriptionDate: date($prescriptionDate),
                        dosage: $dosage,
                        duration: $duration,
                        refills: $refills,
                        instructions: $instructions
                    }]->(m)-[:PRESCRIBED_TO]->(p)
                    """
                    
                    params = {
                        'patient_id': patient_id,
                        'doctor_id': doctor_id,
                        'med_id': med_id,
                        'prescriptionDate': (datetime.now() - timedelta(days=random.randint(1, 365))).strftime('%Y-%m-%d'),
                        'dosage': random.choice(['Once daily', 'Twice daily', 'Three times daily', 'As needed']),
                        'duration': random.choice(['Ongoing', '30 days', '60 days', '90 days']),
                        'refills': random.randint(0, 12),
                        'instructions': 'Take with food' if random.random() > 0.5 else 'Take on empty stomach'
                    }
                    
                    try:
                        self.db.execute_write(query, params)
                    except Exception as e:
                        logger.error(f"Failed to create prescription: {e}")
        
        logger.info(f"Created prescriptions for {len(patient_ids)} patients")
    
    def create_appointments(self, patient_ids: List[str] = None, count_per_patient: int = 2):
        """Create appointments for patients"""
        if patient_ids is None:
            patient_ids = self.patient_ids
        
        appointment_counter = 0
        
        for patient_id in patient_ids:
            # Get patient's doctor
            query = "MATCH (p:Patient {id: $patient_id})-[:TREATED_BY {primaryCare: true}]->(d:Doctor) RETURN d.id AS doctor_id LIMIT 1"
            result = self.db.execute_query(query, {'patient_id': patient_id})
            
            if not result:
                continue
            
            doctor_id = result[0]['doctor_id']
            
            for _ in range(count_per_patient):
                appointment_counter += 1
                apt_id = f"APT{appointment_counter:03d}"
                
                # Create appointments in the past or future
                days_offset = random.randint(-180, 60)
                apt_date = datetime.now() + timedelta(days=days_offset)
                
                # Set status based on date
                if days_offset < 0:
                    status = random.choice(['Completed', 'Cancelled', 'No-show'])
                else:
                    status = 'Scheduled'
                
                query = """
                CREATE (a:Appointment {
                    id: $id,
                    date: datetime($date),
                    duration: $duration,
                    type: $type,
                    status: $status,
                    reason: $reason
                })
                WITH a
                MATCH (p:Patient {id: $patient_id}), (d:Doctor {id: $doctor_id})
                CREATE (p)-[:HAS_APPOINTMENT]->(a)<-[:CONDUCTS]-(d)
                """
                
                params = {
                    'id': apt_id,
                    'date': apt_date.isoformat(),
                    'duration': random.choice([15, 30, 45, 60]),
                    'type': random.choice(APPOINTMENT_TYPES),
                    'status': status,
                    'reason': random.choice(['Annual checkup', 'Follow-up', 'New symptoms', 'Medication review', 'Test results']),
                    'patient_id': patient_id,
                    'doctor_id': doctor_id
                }
                
                try:
                    self.db.execute_write(query, params)
                except Exception as e:
                    logger.error(f"Failed to create appointment: {e}")
        
        logger.info(f"Created {appointment_counter} appointments")
    
    def generate_complete_dataset(self, num_patients: int = 20):
        """
        Generate a complete dataset with patients and all relationships
        
        Args:
            num_patients: Number of new patients to generate
        """
        logger.info("Starting complete dataset generation...")
        
        # Load existing data
        self.load_existing_ids()
        
        # Generate new patients
        new_patient_ids = self.generate_patients(num_patients)
        
        # Create relationships for new patients
        self.assign_doctors_to_patients(new_patient_ids)
        self.assign_diagnoses(new_patient_ids)
        self.create_prescriptions(new_patient_ids)
        self.create_appointments(new_patient_ids)
        
        logger.info("✅ Complete dataset generation finished!")
        
        # Print summary
        db_info = self.db.get_database_info()
        print("\n" + "="*50)
        print("DATABASE SUMMARY")
        print("="*50)
        for item in db_info.get('node_counts', []):
            print(f"{item['label']}: {item['count']}")
        print(f"Total Relationships: {db_info.get('total_relationships', 0)}")
        print("="*50)


def main():
    """Main execution function"""
    print("🏥 Patient Care Network - Data Generator")
    print("="*50)
    
    try:
        with Neo4jConnection() as db:
            if not db.verify_connection():
                print("❌ Cannot connect to database. Check your configuration.")
                return
            
            generator = DataGenerator(db)
            
            # Generate data
            num_patients = int(input("\nHow many new patients to generate? (default 20): ") or "20")
            generator.generate_complete_dataset(num_patients)
            
            print("\n✅ Data generation complete!")
            
    except Exception as e:
        logger.error(f"Data generation failed: {e}")
        print(f"\n❌ Error: {e}")


if __name__ == "__main__":
    main()
