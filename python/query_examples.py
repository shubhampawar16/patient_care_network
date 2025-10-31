"""
Query Examples for Patient Care Network
Demonstrates how to query Neo4j database using Python
"""

from database import Neo4jConnection
from typing import List, Dict
import pandas as pd
from datetime import datetime


class PatientCareQueries:
    """Collection of useful queries for the patient care network"""
    
    def __init__(self, db_connection: Neo4jConnection):
        self.db = db_connection
    
    def get_patient_profile(self, patient_id: str) -> Dict:
        """Get complete profile for a patient"""
        query = """
        MATCH (p:Patient {id: $patient_id})
        OPTIONAL MATCH (p)-[:DIAGNOSED_WITH]->(d:Disease)
        OPTIONAL MATCH (p)<-[:PRESCRIBED_TO]-(m:Medication)
        OPTIONAL MATCH (p)-[:TREATED_BY]->(doc:Doctor)
        OPTIONAL MATCH (p)-[:HAS_APPOINTMENT]->(a:Appointment)
        WHERE a.status = 'Scheduled' AND a.date >= datetime()
        RETURN p.name AS name,
               p.age AS age,
               p.gender AS gender,
               p.bloodType AS bloodType,
               p.phone AS phone,
               p.email AS email,
               collect(DISTINCT d.name) AS diagnoses,
               collect(DISTINCT m.name) AS medications,
               collect(DISTINCT doc.name + ' (' + doc.specialty + ')') AS doctors,
               collect(DISTINCT {date: toString(a.date), type: a.type, reason: a.reason}) AS upcomingAppointments
        """
        
        result = self.db.execute_query(query, {'patient_id': patient_id})
        return result[0] if result else {}
    
    def find_patients_by_condition(self, condition_name: str) -> List[Dict]:
        """Find all patients with a specific condition"""
        query = """
        MATCH (p:Patient)-[r:DIAGNOSED_WITH]->(d:Disease)
        WHERE toLower(d.name) CONTAINS toLower($condition_name)
        RETURN p.id AS patientId,
               p.name AS patientName,
               p.age AS age,
               d.name AS diagnosis,
               r.diagnosisDate AS diagnosedOn,
               r.severity AS severity
        ORDER BY r.diagnosisDate DESC
        """
        
        return self.db.execute_query(query, {'condition_name': condition_name})
    
    def get_doctor_workload(self) -> pd.DataFrame:
        """Get patient count for each doctor"""
        query = """
        MATCH (d:Doctor)<-[:TREATED_BY]-(p:Patient)
        OPTIONAL MATCH (d)-[:WORKS_IN]->(dept:Department)-[:LOCATED_IN]->(h:Hospital)
        RETURN d.name AS doctor,
               d.specialty AS specialty,
               h.name AS hospital,
               dept.name AS department,
               count(p) AS patientCount
        ORDER BY patientCount DESC
        """
        
        results = self.db.execute_query(query)
        return pd.DataFrame(results)
    
    def get_disease_statistics(self) -> pd.DataFrame:
        """Get statistics about disease prevalence"""
        query = """
        MATCH (p:Patient)-[:DIAGNOSED_WITH]->(d:Disease)
        WITH d.name AS disease,
             d.category AS category,
             count(p) AS patientCount,
             avg(p.age) AS avgAge
        RETURN disease,
               category,
               patientCount,
               round(avgAge) AS averageAge
        ORDER BY patientCount DESC
        """
        
        results = self.db.execute_query(query)
        return pd.DataFrame(results)
    
    def find_patients_needing_followup(self) -> List[Dict]:
        """Find patients with chronic conditions who need follow-up"""
        query = """
        MATCH (p:Patient)-[:DIAGNOSED_WITH]->(d:Disease)
        WHERE d.chronic = true
        WITH p, collect(d.name) AS conditions
        OPTIONAL MATCH (p)-[:HAS_APPOINTMENT]->(a:Appointment)
        WHERE a.status = 'Scheduled' AND a.date >= datetime()
        WITH p, conditions, max(a.date) AS nextAppt
        WHERE nextAppt IS NULL OR nextAppt > datetime() + duration({days: 90})
        RETURN p.id AS patientId,
               p.name AS patientName,
               p.age AS age,
               p.phone AS phone,
               conditions AS chronicConditions,
               nextAppt AS nextAppointment,
               CASE
                 WHEN nextAppt IS NULL THEN 'No appointment scheduled'
                 ELSE 'Appointment too far out'
               END AS reason
        ORDER BY p.name
        """
        
        return self.db.execute_query(query)
    
    def get_medication_usage(self) -> pd.DataFrame:
        """Get medication usage statistics"""
        query = """
        MATCH (m:Medication)<-[:PRESCRIBED_TO]-(p:Patient)
        RETURN m.name AS medication,
               m.type AS medicationType,
               count(p) AS prescribedToPatients,
               collect(DISTINCT p.age) AS patientAges
        ORDER BY prescribedToPatients DESC
        """
        
        results = self.db.execute_query(query)
        df = pd.DataFrame(results)
        
        # Calculate age statistics
        if not df.empty:
            df['avgPatientAge'] = df['patientAges'].apply(lambda x: sum(x)/len(x) if x else 0)
            df['minAge'] = df['patientAges'].apply(lambda x: min(x) if x else 0)
            df['maxAge'] = df['patientAges'].apply(lambda x: max(x) if x else 0)
            df = df.drop('patientAges', axis=1)
        
        return df
    
    def find_patients_on_multiple_medications(self, min_count: int = 3) -> List[Dict]:
        """Find patients taking multiple medications"""
        query = """
        MATCH (p:Patient)<-[:PRESCRIBED_TO]-(m:Medication)
        WITH p, count(m) AS medCount, collect(m.name) AS medications
        WHERE medCount >= $min_count
        RETURN p.id AS patientId,
               p.name AS patientName,
               p.age AS age,
               medCount AS medicationCount,
               medications AS medications
        ORDER BY medCount DESC
        """
        
        return self.db.execute_query(query, {'min_count': min_count})
    
    def get_hospital_statistics(self) -> pd.DataFrame:
        """Get comprehensive hospital statistics"""
        query = """
        MATCH (h:Hospital)
        OPTIONAL MATCH (h)<-[:LOCATED_IN]-(dept:Department)<-[:WORKS_IN]-(doc:Doctor)
        OPTIONAL MATCH (doc)<-[:TREATED_BY]-(p:Patient)
        RETURN h.name AS hospital,
               h.location AS location,
               h.totalBeds AS totalBeds,
               count(DISTINCT dept) AS departments,
               count(DISTINCT doc) AS doctors,
               count(DISTINCT p) AS patients,
               CASE WHEN count(DISTINCT doc) > 0 
                    THEN round(toFloat(count(DISTINCT p)) / count(DISTINCT doc), 1) 
                    ELSE 0 
               END AS patientsPerDoctor
        ORDER BY patients DESC
        """
        
        results = self.db.execute_query(query)
        return pd.DataFrame(results)
    
    def find_similar_patients(self, patient_id: str, min_similarity: int = 2) -> List[Dict]:
        """Find patients with similar conditions"""
        query = """
        MATCH (p1:Patient {id: $patient_id})-[:DIAGNOSED_WITH]->(d:Disease)<-[:DIAGNOSED_WITH]-(p2:Patient)
        WHERE p1.id <> p2.id
        WITH p1, p2, collect(DISTINCT d.name) AS sharedDiseases, count(DISTINCT d) AS similarity
        WHERE similarity >= $min_similarity
        RETURN p2.id AS patientId,
               p2.name AS patientName,
               p2.age AS age,
               similarity AS sharedConditions,
               sharedDiseases AS commonDiseases
        ORDER BY similarity DESC
        """
        
        return self.db.execute_query(query, {
            'patient_id': patient_id,
            'min_similarity': min_similarity
        })
    
    def get_upcoming_appointments(self, days_ahead: int = 7) -> pd.DataFrame:
        """Get appointments scheduled in the next N days"""
        query = """
        MATCH (p:Patient)-[:HAS_APPOINTMENT]->(a:Appointment)<-[:CONDUCTS]-(d:Doctor)
        WHERE a.status = 'Scheduled' 
          AND a.date >= datetime() 
          AND a.date <= datetime() + duration({days: $days_ahead})
        RETURN a.date AS appointmentDate,
               p.name AS patient,
               p.phone AS patientPhone,
               d.name AS doctor,
               d.specialty AS specialty,
               a.type AS appointmentType,
               a.reason AS reason,
               a.duration AS durationMinutes
        ORDER BY a.date
        """
        
        results = self.db.execute_query(query, {'days_ahead': days_ahead})
        return pd.DataFrame(results)
    
    def analyze_patient_age_demographics(self) -> pd.DataFrame:
        """Analyze patient demographics by age group"""
        query = """
        MATCH (p:Patient)
        WITH p,
             CASE
               WHEN p.age < 18 THEN '0-17 (Pediatric)'
               WHEN p.age < 30 THEN '18-29 (Young Adult)'
               WHEN p.age < 50 THEN '30-49 (Adult)'
               WHEN p.age < 65 THEN '50-64 (Middle Age)'
               ELSE '65+ (Senior)'
             END AS ageGroup
        RETURN ageGroup,
               count(p) AS patientCount,
               round(avg(p.age)) AS averageAge,
               min(p.age) AS youngestAge,
               max(p.age) AS oldestAge
        ORDER BY averageAge
        """
        
        results = self.db.execute_query(query)
        return pd.DataFrame(results)
    
    def get_doctor_referral_network(self) -> List[Dict]:
        """Get doctor referral patterns"""
        query = """
        MATCH (d1:Doctor)-[r:REFERRED]->(d2:Doctor)
        RETURN d1.name AS referringDoctor,
               d1.specialty AS referringSpecialty,
               d2.name AS referredToDoctor,
               d2.specialty AS referredToSpecialty,
               r.reason AS referralReason,
               r.date AS referralDate
        ORDER BY r.date DESC
        """
        
        return self.db.execute_query(query)


def display_menu():
    """Display interactive menu"""
    print("\n" + "="*60)
    print("PATIENT CARE NETWORK - QUERY EXAMPLES")
    print("="*60)
    print("\n1.  Get Patient Profile")
    print("2.  Find Patients by Condition")
    print("3.  View Doctor Workload")
    print("4.  Disease Statistics")
    print("5.  Patients Needing Follow-up")
    print("6.  Medication Usage Stats")
    print("7.  Patients on Multiple Medications")
    print("8.  Hospital Statistics")
    print("9.  Find Similar Patients")
    print("10. Upcoming Appointments")
    print("11. Age Demographics")
    print("12. Doctor Referral Network")
    print("0.  Exit")
    print("\n" + "="*60)


def main():
    """Main interactive program"""
    try:
        with Neo4jConnection() as db:
            queries = PatientCareQueries(db)
            
            while True:
                display_menu()
                choice = input("\nEnter your choice (0-12): ").strip()
                
                if choice == '0':
                    print("\n👋 Goodbye!")
                    break
                
                elif choice == '1':
                    patient_id = input("Enter Patient ID (e.g., P001): ").strip()
                    profile = queries.get_patient_profile(patient_id)
                    if profile:
                        print("\n" + "="*60)
                        print(f"PATIENT PROFILE: {profile['name']}")
                        print("="*60)
                        print(f"Age: {profile['age']} | Gender: {profile['gender']} | Blood Type: {profile['bloodType']}")
                        print(f"Phone: {profile['phone']} | Email: {profile['email']}")
                        print(f"\nDiagnoses: {', '.join(profile['diagnoses']) if profile['diagnoses'] else 'None'}")
                        print(f"Medications: {', '.join(profile['medications']) if profile['medications'] else 'None'}")
                        print(f"Doctors: {', '.join(profile['doctors']) if profile['doctors'] else 'None'}")
                        if profile['upcomingAppointments']:
                            print("\nUpcoming Appointments:")
                            for apt in profile['upcomingAppointments']:
                                if apt:
                                    print(f"  - {apt.get('date', 'N/A')}: {apt.get('type', 'N/A')} - {apt.get('reason', 'N/A')}")
                    else:
                        print(f"\n❌ Patient {patient_id} not found")
                
                elif choice == '2':
                    condition = input("Enter condition name (or part of it): ").strip()
                    results = queries.find_patients_by_condition(condition)
                    if results:
                        df = pd.DataFrame(results)
                        print(f"\n📊 Found {len(results)} patients with '{condition}':")
                        print(df.to_string(index=False))
                    else:
                        print(f"\n❌ No patients found with condition '{condition}'")
                
                elif choice == '3':
                    df = queries.get_doctor_workload()
                    print("\n📊 Doctor Workload:")
                    print(df.to_string(index=False))
                
                elif choice == '4':
                    df = queries.get_disease_statistics()
                    print("\n📊 Disease Statistics:")
                    print(df.to_string(index=False))
                
                elif choice == '5':
                    results = queries.find_patients_needing_followup()
                    if results:
                        df = pd.DataFrame(results)
                        print(f"\n⚠️  {len(results)} patients need follow-up:")
                        print(df.to_string(index=False))
                    else:
                        print("\n✅ All patients have appropriate follow-up scheduled")
                
                elif choice == '6':
                    df = queries.get_medication_usage()
                    print("\n📊 Medication Usage Statistics:")
                    print(df.to_string(index=False))
                
                elif choice == '7':
                    min_count = int(input("Minimum medication count (default 3): ").strip() or "3")
                    results = queries.find_patients_on_multiple_medications(min_count)
                    if results:
                        print(f"\n⚠️  Patients on {min_count}+ medications:")
                        for patient in results:
                            print(f"\n{patient['patientName']} (Age {patient['age']}) - {patient['medicationCount']} medications")
                            print(f"  Medications: {', '.join(patient['medications'])}")
                    else:
                        print(f"\n✅ No patients on {min_count}+ medications")
                
                elif choice == '8':
                    df = queries.get_hospital_statistics()
                    print("\n📊 Hospital Statistics:")
                    print(df.to_string(index=False))
                
                elif choice == '9':
                    patient_id = input("Enter Patient ID (e.g., P001): ").strip()
                    results = queries.find_similar_patients(patient_id)
                    if results:
                        print(f"\n👥 Patients similar to {patient_id}:")
                        for patient in results:
                            print(f"\n{patient['patientName']} (Age {patient['age']})")
                            print(f"  Shared conditions ({patient['sharedConditions']}): {', '.join(patient['commonDiseases'])}")
                    else:
                        print(f"\n❌ No similar patients found for {patient_id}")
                
                elif choice == '10':
                    days = int(input("Days ahead to check (default 7): ").strip() or "7")
                    df = queries.get_upcoming_appointments(days)
                    if not df.empty:
                        print(f"\n📅 Appointments in next {days} days:")
                        print(df.to_string(index=False))
                    else:
                        print(f"\n✅ No appointments scheduled in next {days} days")
                
                elif choice == '11':
                    df = queries.analyze_patient_age_demographics()
                    print("\n📊 Patient Age Demographics:")
                    print(df.to_string(index=False))
                
                elif choice == '12':
                    results = queries.get_doctor_referral_network()
                    if results:
                        print("\n🔄 Doctor Referral Network:")
                        for ref in results:
                            print(f"\n{ref['referringDoctor']} ({ref['referringSpecialty']}) → {ref['referredToDoctor']} ({ref['referredToSpecialty']})")
                            print(f"  Reason: {ref['referralReason']} | Date: {ref['referralDate']}")
                    else:
                        print("\n❌ No referrals found in database")
                
                else:
                    print("\n❌ Invalid choice. Please try again.")
                
                input("\nPress Enter to continue...")
    
    except Exception as e:
        print(f"\n❌ Error: {e}")


if __name__ == "__main__":
    main()
