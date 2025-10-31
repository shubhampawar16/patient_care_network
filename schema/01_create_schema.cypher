// ============================================
// PATIENT CARE NETWORK SCHEMA
// ============================================
// This script creates the basic schema for the patient care network
// Run this in Neo4j Browser or using cypher-shell

// Clear existing data (CAUTION: This deletes everything!)
// Uncomment the following line if you want to start fresh
// MATCH (n) DETACH DELETE n;

// ============================================
// CREATE HOSPITALS
// ============================================

CREATE (h1:Hospital {
    id: 'H001',
    name: 'City General Hospital',
    location: 'Downtown',
    address: '123 Main Street, New York, NY 10001',
    phone: '+1-555-0101',
    totalBeds: 500,
    type: 'General',
    accredited: true,
    established: date('1950-06-15')
})

CREATE (h2:Hospital {
    id: 'H002',
    name: 'St. Mary Medical Center',
    location: 'Westside',
    address: '456 Oak Avenue, New York, NY 10002',
    phone: '+1-555-0102',
    totalBeds: 350,
    type: 'Specialty',
    accredited: true,
    established: date('1965-03-20')
})

CREATE (h3:Hospital {
    id: 'H003',
    name: 'University Medical Center',
    location: 'University District',
    address: '789 College Road, New York, NY 10003',
    phone: '+1-555-0103',
    totalBeds: 600,
    type: 'Teaching',
    accredited: true,
    established: date('1920-09-01')
});

// ============================================
// CREATE DEPARTMENTS
// ============================================

CREATE (d1:Department {
    id: 'DEPT001',
    name: 'Cardiology',
    floor: 3,
    capacity: 50,
    emergencyServices: true
})

CREATE (d2:Department {
    id: 'DEPT002',
    name: 'Neurology',
    floor: 4,
    capacity: 40,
    emergencyServices: false
})

CREATE (d3:Department {
    id: 'DEPT003',
    name: 'Orthopedics',
    floor: 2,
    capacity: 45,
    emergencyServices: true
})

CREATE (d4:Department {
    id: 'DEPT004',
    name: 'Pediatrics',
    floor: 5,
    capacity: 60,
    emergencyServices: true
})

CREATE (d5:Department {
    id: 'DEPT005',
    name: 'Oncology',
    floor: 6,
    capacity: 35,
    emergencyServices: false
})

CREATE (d6:Department {
    id: 'DEPT006',
    name: 'Emergency Medicine',
    floor: 1,
    capacity: 30,
    emergencyServices: true
})

CREATE (d7:Department {
    id: 'DEPT007',
    name: 'Internal Medicine',
    floor: 3,
    capacity: 55,
    emergencyServices: false
})

CREATE (d8:Department {
    id: 'DEPT008',
    name: 'Surgery',
    floor: 2,
    capacity: 40,
    emergencyServices: true
});

// Link Departments to Hospitals
MATCH (h:Hospital {id: 'H001'}), (d:Department) WHERE d.id IN ['DEPT001', 'DEPT003', 'DEPT006', 'DEPT007']
CREATE (d)-[:LOCATED_IN]->(h);

MATCH (h:Hospital {id: 'H002'}), (d:Department) WHERE d.id IN ['DEPT002', 'DEPT004', 'DEPT008']
CREATE (d)-[:LOCATED_IN]->(h);

MATCH (h:Hospital {id: 'H003'}), (d:Department) WHERE d.id IN ['DEPT005', 'DEPT001', 'DEPT002']
CREATE (d)-[:LOCATED_IN]->(h);

// ============================================
// CREATE DOCTORS
// ============================================

CREATE (doc1:Doctor {
    id: 'D001',
    name: 'Dr. Emily Chen',
    specialty: 'Cardiology',
    licenseNumber: 'MD-NY-12345',
    yearsExperience: 15,
    phone: '+1-555-1001',
    email: 'e.chen@cityhospital.com',
    education: 'Harvard Medical School',
    boardCertified: true
})

CREATE (doc2:Doctor {
    id: 'D002',
    name: 'Dr. Michael Rodriguez',
    specialty: 'Neurology',
    licenseNumber: 'MD-NY-12346',
    yearsExperience: 12,
    phone: '+1-555-1002',
    email: 'm.rodriguez@stmary.com',
    education: 'Johns Hopkins University',
    boardCertified: true
})

CREATE (doc3:Doctor {
    id: 'D003',
    name: 'Dr. Sarah Williams',
    specialty: 'Pediatrics',
    licenseNumber: 'MD-NY-12347',
    yearsExperience: 8,
    phone: '+1-555-1003',
    email: 's.williams@stmary.com',
    education: 'Stanford Medical School',
    boardCertified: true
})

CREATE (doc4:Doctor {
    id: 'D004',
    name: 'Dr. James Thompson',
    specialty: 'Orthopedics',
    licenseNumber: 'MD-NY-12348',
    yearsExperience: 20,
    phone: '+1-555-1004',
    email: 'j.thompson@cityhospital.com',
    education: 'Yale School of Medicine',
    boardCertified: true
})

CREATE (doc5:Doctor {
    id: 'D005',
    name: 'Dr. Lisa Anderson',
    specialty: 'Oncology',
    licenseNumber: 'MD-NY-12349',
    yearsExperience: 18,
    phone: '+1-555-1005',
    email: 'l.anderson@university.com',
    education: 'Columbia University',
    boardCertified: true
})

CREATE (doc6:Doctor {
    id: 'D006',
    name: 'Dr. Robert Kim',
    specialty: 'Emergency Medicine',
    licenseNumber: 'MD-NY-12350',
    yearsExperience: 10,
    phone: '+1-555-1006',
    email: 'r.kim@cityhospital.com',
    education: 'University of Pennsylvania',
    boardCertified: true
})

CREATE (doc7:Doctor {
    id: 'D007',
    name: 'Dr. Maria Garcia',
    specialty: 'Internal Medicine',
    licenseNumber: 'MD-NY-12351',
    yearsExperience: 14,
    phone: '+1-555-1007',
    email: 'm.garcia@cityhospital.com',
    education: 'Duke University',
    boardCertified: true
})

CREATE (doc8:Doctor {
    id: 'D008',
    name: 'Dr. David Brown',
    specialty: 'Cardiology',
    licenseNumber: 'MD-NY-12352',
    yearsExperience: 22,
    phone: '+1-555-1008',
    email: 'd.brown@university.com',
    education: 'Mayo Clinic',
    boardCertified: true
});

// Link Doctors to Departments and Hospitals
MATCH (doc:Doctor {id: 'D001'}), (dept:Department {id: 'DEPT001'}), (h:Hospital {id: 'H001'})
CREATE (doc)-[:WORKS_IN]->(dept)
CREATE (doc)-[:EMPLOYED_BY {startDate: date('2015-03-01'), employmentType: 'Full-time'}]->(h);

MATCH (doc:Doctor {id: 'D002'}), (dept:Department {id: 'DEPT002'}), (h:Hospital {id: 'H002'})
CREATE (doc)-[:WORKS_IN]->(dept)
CREATE (doc)-[:EMPLOYED_BY {startDate: date('2018-07-15'), employmentType: 'Full-time'}]->(h);

MATCH (doc:Doctor {id: 'D003'}), (dept:Department {id: 'DEPT004'}), (h:Hospital {id: 'H002'})
CREATE (doc)-[:WORKS_IN]->(dept)
CREATE (doc)-[:EMPLOYED_BY {startDate: date('2020-01-10'), employmentType: 'Full-time'}]->(h);

MATCH (doc:Doctor {id: 'D004'}), (dept:Department {id: 'DEPT003'}), (h:Hospital {id: 'H001'})
CREATE (doc)-[:WORKS_IN]->(dept)
CREATE (doc)-[:EMPLOYED_BY {startDate: date('2010-05-20'), employmentType: 'Full-time'}]->(h);

MATCH (doc:Doctor {id: 'D005'}), (dept:Department {id: 'DEPT005'}), (h:Hospital {id: 'H003'})
CREATE (doc)-[:WORKS_IN]->(dept)
CREATE (doc)-[:EMPLOYED_BY {startDate: date('2012-09-01'), employmentType: 'Full-time'}]->(h);

MATCH (doc:Doctor {id: 'D006'}), (dept:Department {id: 'DEPT006'}), (h:Hospital {id: 'H001'})
CREATE (doc)-[:WORKS_IN]->(dept)
CREATE (doc)-[:EMPLOYED_BY {startDate: date('2019-02-14'), employmentType: 'Full-time'}]->(h);

MATCH (doc:Doctor {id: 'D007'}), (dept:Department {id: 'DEPT007'}), (h:Hospital {id: 'H001'})
CREATE (doc)-[:WORKS_IN]->(dept)
CREATE (doc)-[:EMPLOYED_BY {startDate: date('2016-11-30'), employmentType: 'Full-time'}]->(h);

MATCH (doc:Doctor {id: 'D008'}), (dept:Department {id: 'DEPT001'}), (h:Hospital {id: 'H003'})
CREATE (doc)-[:WORKS_IN]->(dept)
CREATE (doc)-[:EMPLOYED_BY {startDate: date('2008-04-01'), employmentType: 'Full-time'}]->(h);

// ============================================
// CREATE DISEASES
// ============================================

CREATE (dis1:Disease {
    id: 'DIS001',
    name: 'Hypertension',
    icd10: 'I10',
    category: 'Cardiovascular',
    chronic: true,
    description: 'High blood pressure'
})

CREATE (dis2:Disease {
    id: 'DIS002',
    name: 'Type 2 Diabetes',
    icd10: 'E11',
    category: 'Endocrine',
    chronic: true,
    description: 'Diabetes mellitus type 2'
})

CREATE (dis3:Disease {
    id: 'DIS003',
    name: 'Coronary Artery Disease',
    icd10: 'I25.1',
    category: 'Cardiovascular',
    chronic: true,
    description: 'Atherosclerotic heart disease'
})

CREATE (dis4:Disease {
    id: 'DIS004',
    name: 'Asthma',
    icd10: 'J45',
    category: 'Respiratory',
    chronic: true,
    description: 'Chronic inflammatory airway disease'
})

CREATE (dis5:Disease {
    id: 'DIS005',
    name: 'Osteoarthritis',
    icd10: 'M19',
    category: 'Musculoskeletal',
    chronic: true,
    description: 'Degenerative joint disease'
})

CREATE (dis6:Disease {
    id: 'DIS006',
    name: 'Migraine',
    icd10: 'G43',
    category: 'Neurological',
    chronic: true,
    description: 'Recurrent headache disorder'
})

CREATE (dis7:Disease {
    id: 'DIS007',
    name: 'Breast Cancer',
    icd10: 'C50',
    category: 'Oncology',
    chronic: false,
    description: 'Malignant neoplasm of breast'
})

CREATE (dis8:Disease {
    id: 'DIS008',
    name: 'Pneumonia',
    icd10: 'J18',
    category: 'Respiratory',
    chronic: false,
    description: 'Acute lung infection'
})

CREATE (dis9:Disease {
    id: 'DIS009',
    name: 'Acute Myocardial Infarction',
    icd10: 'I21',
    category: 'Cardiovascular',
    chronic: false,
    description: 'Heart attack'
})

CREATE (dis10:Disease {
    id: 'DIS010',
    name: 'Chronic Kidney Disease',
    icd10: 'N18',
    category: 'Renal',
    chronic: true,
    description: 'Progressive loss of kidney function'
});

// ============================================
// CREATE MEDICATIONS
// ============================================

CREATE (med1:Medication {
    id: 'MED001',
    name: 'Lisinopril',
    genericName: 'Lisinopril',
    brandName: 'Prinivil',
    type: 'ACE Inhibitor',
    dosageForm: 'Tablet',
    strength: '10mg',
    manufacturer: 'Various'
})

CREATE (med2:Medication {
    id: 'MED002',
    name: 'Metformin',
    genericName: 'Metformin',
    brandName: 'Glucophage',
    type: 'Biguanide',
    dosageForm: 'Tablet',
    strength: '500mg',
    manufacturer: 'Various'
})

CREATE (med3:Medication {
    id: 'MED003',
    name: 'Atorvastatin',
    genericName: 'Atorvastatin',
    brandName: 'Lipitor',
    type: 'Statin',
    dosageForm: 'Tablet',
    strength: '20mg',
    manufacturer: 'Pfizer'
})

CREATE (med4:Medication {
    id: 'MED004',
    name: 'Albuterol',
    genericName: 'Albuterol',
    brandName: 'Ventolin',
    type: 'Bronchodilator',
    dosageForm: 'Inhaler',
    strength: '90mcg',
    manufacturer: 'GlaxoSmithKline'
})

CREATE (med5:Medication {
    id: 'MED005',
    name: 'Ibuprofen',
    genericName: 'Ibuprofen',
    brandName: 'Advil',
    type: 'NSAID',
    dosageForm: 'Tablet',
    strength: '200mg',
    manufacturer: 'Various'
})

CREATE (med6:Medication {
    id: 'MED006',
    name: 'Aspirin',
    genericName: 'Aspirin',
    brandName: 'Bayer',
    type: 'Antiplatelet',
    dosageForm: 'Tablet',
    strength: '81mg',
    manufacturer: 'Bayer'
})

CREATE (med7:Medication {
    id: 'MED007',
    name: 'Amoxicillin',
    genericName: 'Amoxicillin',
    brandName: 'Amoxil',
    type: 'Antibiotic',
    dosageForm: 'Capsule',
    strength: '500mg',
    manufacturer: 'Various'
})

CREATE (med8:Medication {
    id: 'MED008',
    name: 'Omeprazole',
    genericName: 'Omeprazole',
    brandName: 'Prilosec',
    type: 'Proton Pump Inhibitor',
    dosageForm: 'Capsule',
    strength: '20mg',
    manufacturer: 'AstraZeneca'
});

// Link Medications to Diseases they treat
MATCH (med:Medication {id: 'MED001'}), (dis:Disease {id: 'DIS001'})
CREATE (med)-[:TREATS]->(dis);

MATCH (med:Medication {id: 'MED002'}), (dis:Disease {id: 'DIS002'})
CREATE (med)-[:TREATS]->(dis);

MATCH (med:Medication {id: 'MED003'}), (dis:Disease {id: 'DIS003'})
CREATE (med)-[:TREATS]->(dis);

MATCH (med:Medication {id: 'MED004'}), (dis:Disease {id: 'DIS004'})
CREATE (med)-[:TREATS]->(dis);

MATCH (med:Medication {id: 'MED005'}), (dis:Disease {id: 'DIS005'})
CREATE (med)-[:TREATS]->(dis);

MATCH (med:Medication {id: 'MED006'}), (dis:Disease {id: 'DIS003'})
CREATE (med)-[:TREATS]->(dis);

// ============================================
// CREATE PATIENTS
// ============================================

CREATE (p1:Patient {
    id: 'P001',
    name: 'John Smith',
    dob: date('1975-05-15'),
    age: 49,
    gender: 'M',
    bloodType: 'A+',
    phone: '+1-555-2001',
    email: 'john.smith@email.com',
    address: '100 Oak Street, New York, NY 10010',
    emergencyContact: 'Jane Smith',
    emergencyPhone: '+1-555-2002',
    insuranceProvider: 'BlueCross',
    insuranceId: 'BC123456'
})

CREATE (p2:Patient {
    id: 'P002',
    name: 'Mary Johnson',
    dob: date('1960-08-20'),
    age: 64,
    gender: 'F',
    bloodType: 'O+',
    phone: '+1-555-2003',
    email: 'mary.johnson@email.com',
    address: '200 Maple Avenue, New York, NY 10011',
    emergencyContact: 'Robert Johnson',
    emergencyPhone: '+1-555-2004',
    insuranceProvider: 'Aetna',
    insuranceId: 'AE789012'
})

CREATE (p3:Patient {
    id: 'P003',
    name: 'Robert Davis',
    dob: date('1985-03-10'),
    age: 39,
    gender: 'M',
    bloodType: 'B+',
    phone: '+1-555-2005',
    email: 'robert.davis@email.com',
    address: '300 Pine Road, New York, NY 10012',
    emergencyContact: 'Lisa Davis',
    emergencyPhone: '+1-555-2006',
    insuranceProvider: 'UnitedHealth',
    insuranceId: 'UH345678'
})

CREATE (p4:Patient {
    id: 'P004',
    name: 'Jennifer Wilson',
    dob: date('1992-11-25'),
    age: 32,
    gender: 'F',
    bloodType: 'AB+',
    phone: '+1-555-2007',
    email: 'jennifer.wilson@email.com',
    address: '400 Elm Street, New York, NY 10013',
    emergencyContact: 'Michael Wilson',
    emergencyPhone: '+1-555-2008',
    insuranceProvider: 'Cigna',
    insuranceId: 'CG901234'
})

CREATE (p5:Patient {
    id: 'P005',
    name: 'Michael Brown',
    dob: date('1978-07-08'),
    age: 46,
    gender: 'M',
    bloodType: 'A-',
    phone: '+1-555-2009',
    email: 'michael.brown@email.com',
    address: '500 Cedar Lane, New York, NY 10014',
    emergencyContact: 'Sarah Brown',
    emergencyPhone: '+1-555-2010',
    insuranceProvider: 'BlueCross',
    insuranceId: 'BC567890'
})

CREATE (p6:Patient {
    id: 'P006',
    name: 'Sarah Martinez',
    dob: date('1955-12-30'),
    age: 68,
    gender: 'F',
    bloodType: 'O-',
    phone: '+1-555-2011',
    email: 'sarah.martinez@email.com',
    address: '600 Birch Avenue, New York, NY 10015',
    emergencyContact: 'Carlos Martinez',
    emergencyPhone: '+1-555-2012',
    insuranceProvider: 'Medicare',
    insuranceId: 'MC123789'
})

CREATE (p7:Patient {
    id: 'P007',
    name: 'David Lee',
    dob: date('2010-04-18'),
    age: 14,
    gender: 'M',
    bloodType: 'B-',
    phone: '+1-555-2013',
    email: 'david.lee@email.com',
    address: '700 Willow Street, New York, NY 10016',
    emergencyContact: 'Amy Lee',
    emergencyPhone: '+1-555-2014',
    insuranceProvider: 'Aetna',
    insuranceId: 'AE456123'
})

CREATE (p8:Patient {
    id: 'P008',
    name: 'Emily Taylor',
    dob: date('1968-09-05'),
    age: 56,
    gender: 'F',
    bloodType: 'A+',
    phone: '+1-555-2015',
    email: 'emily.taylor@email.com',
    address: '800 Spruce Road, New York, NY 10017',
    emergencyContact: 'James Taylor',
    emergencyPhone: '+1-555-2016',
    insuranceProvider: 'UnitedHealth',
    insuranceId: 'UH789456'
})

CREATE (p9:Patient {
    id: 'P009',
    name: 'Christopher Anderson',
    dob: date('1982-02-14'),
    age: 42,
    gender: 'M',
    bloodType: 'O+',
    phone: '+1-555-2017',
    email: 'christopher.anderson@email.com',
    address: '900 Ash Lane, New York, NY 10018',
    emergencyContact: 'Michelle Anderson',
    emergencyPhone: '+1-555-2018',
    insuranceProvider: 'Cigna',
    insuranceId: 'CG234567'
})

CREATE (p10:Patient {
    id: 'P010',
    name: 'Amanda White',
    dob: date('1995-06-22'),
    age: 29,
    gender: 'F',
    bloodType: 'AB-',
    phone: '+1-555-2019',
    email: 'amanda.white@email.com',
    address: '1000 Poplar Avenue, New York, NY 10019',
    emergencyContact: 'Daniel White',
    emergencyPhone: '+1-555-2020',
    insuranceProvider: 'BlueCross',
    insuranceId: 'BC890123'
});

// ============================================
// CREATE PATIENT-DOCTOR RELATIONSHIPS
// ============================================

// John Smith (P001) - Cardiology Patient
MATCH (p:Patient {id: 'P001'}), (d:Doctor {id: 'D001'})
CREATE (p)-[:TREATED_BY {
    since: date('2020-01-15'),
    primaryCare: true,
    status: 'Active'
}]->(d);

// Mary Johnson (P002) - Multiple chronic conditions
MATCH (p:Patient {id: 'P002'}), (d:Doctor {id: 'D001'})
CREATE (p)-[:TREATED_BY {
    since: date('2018-06-20'),
    primaryCare: true,
    status: 'Active'
}]->(d);

MATCH (p:Patient {id: 'P002'}), (d:Doctor {id: 'D007'})
CREATE (p)-[:TREATED_BY {
    since: date('2019-03-10'),
    primaryCare: false,
    status: 'Active'
}]->(d);

// Robert Davis (P003) - Neurology patient
MATCH (p:Patient {id: 'P003'}), (d:Doctor {id: 'D002'})
CREATE (p)-[:TREATED_BY {
    since: date('2022-09-05'),
    primaryCare: true,
    status: 'Active'
}]->(d);

// Jennifer Wilson (P004) - Internal Medicine
MATCH (p:Patient {id: 'P004'}), (d:Doctor {id: 'D007'})
CREATE (p)-[:TREATED_BY {
    since: date('2023-02-14'),
    primaryCare: true,
    status: 'Active'
}]->(d);

// Michael Brown (P005) - Orthopedics
MATCH (p:Patient {id: 'P005'}), (d:Doctor {id: 'D004'})
CREATE (p)-[:TREATED_BY {
    since: date('2021-11-30'),
    primaryCare: true,
    status: 'Active'
}]->(d);

// Sarah Martinez (P006) - Oncology and Cardiology
MATCH (p:Patient {id: 'P006'}), (d:Doctor {id: 'D005'})
CREATE (p)-[:TREATED_BY {
    since: date('2023-05-15'),
    primaryCare: true,
    status: 'Active'
}]->(d);

MATCH (p:Patient {id: 'P006'}), (d:Doctor {id: 'D008'})
CREATE (p)-[:TREATED_BY {
    since: date('2023-06-01'),
    primaryCare: false,
    status: 'Active'
}]->(d);

// David Lee (P007) - Pediatrics
MATCH (p:Patient {id: 'P007'}), (d:Doctor {id: 'D003'})
CREATE (p)-[:TREATED_BY {
    since: date('2015-08-20'),
    primaryCare: true,
    status: 'Active'
}]->(d);

// Emily Taylor (P008) - Internal Medicine
MATCH (p:Patient {id: 'P008'}), (d:Doctor {id: 'D007'})
CREATE (p)-[:TREATED_BY {
    since: date('2017-04-10'),
    primaryCare: true,
    status: 'Active'
}]->(d);

// Christopher Anderson (P009) - Cardiology
MATCH (p:Patient {id: 'P009'}), (d:Doctor {id: 'D008'})
CREATE (p)-[:TREATED_BY {
    since: date('2024-01-05'),
    primaryCare: true,
    status: 'Active'
}]->(d);

// Amanda White (P010) - Emergency then Internal Medicine
MATCH (p:Patient {id: 'P010'}), (d:Doctor {id: 'D007'})
CREATE (p)-[:TREATED_BY {
    since: date('2024-03-20'),
    primaryCare: true,
    status: 'Active'
}]->(d);

// ============================================
// CREATE DIAGNOSES
// ============================================

// John Smith - Hypertension and Coronary Artery Disease
MATCH (p:Patient {id: 'P001'}), (dis:Disease {id: 'DIS001'})
CREATE (p)-[:DIAGNOSED_WITH {
    diagnosisDate: date('2020-01-20'),
    diagnosedBy: 'D001',
    severity: 'Moderate',
    status: 'Managed'
}]->(dis);

MATCH (p:Patient {id: 'P001'}), (dis:Disease {id: 'DIS003'})
CREATE (p)-[:DIAGNOSED_WITH {
    diagnosisDate: date('2022-03-15'),
    diagnosedBy: 'D001',
    severity: 'Mild',
    status: 'Under Treatment'
}]->(dis);

// Mary Johnson - Multiple conditions
MATCH (p:Patient {id: 'P002'}), (dis:Disease {id: 'DIS001'})
CREATE (p)-[:DIAGNOSED_WITH {
    diagnosisDate: date('2018-07-10'),
    diagnosedBy: 'D001',
    severity: 'Severe',
    status: 'Managed'
}]->(dis);

MATCH (p:Patient {id: 'P002'}), (dis:Disease {id: 'DIS002'})
CREATE (p)-[:DIAGNOSED_WITH {
    diagnosisDate: date('2019-03-20'),
    diagnosedBy: 'D007',
    severity: 'Moderate',
    status: 'Managed'
}]->(dis);

MATCH (p:Patient {id: 'P002'}), (dis:Disease {id: 'DIS010'})
CREATE (p)-[:DIAGNOSED_WITH {
    diagnosisDate: date('2021-11-05'),
    diagnosedBy: 'D007',
    severity: 'Moderate',
    status: 'Progressive'
}]->(dis);

// Robert Davis - Migraine
MATCH (p:Patient {id: 'P003'}), (dis:Disease {id: 'DIS006'})
CREATE (p)-[:DIAGNOSED_WITH {
    diagnosisDate: date('2022-09-15'),
    diagnosedBy: 'D002',
    severity: 'Moderate',
    status: 'Episodic'
}]->(dis);

// Michael Brown - Osteoarthritis
MATCH (p:Patient {id: 'P005'}), (dis:Disease {id: 'DIS005'})
CREATE (p)-[:DIAGNOSED_WITH {
    diagnosisDate: date('2021-12-10'),
    diagnosedBy: 'D004',
    severity: 'Moderate',
    status: 'Degenerative'
}]->(dis);

// Sarah Martinez - Breast Cancer and Hypertension
MATCH (p:Patient {id: 'P006'}), (dis:Disease {id: 'DIS007'})
CREATE (p)-[:DIAGNOSED_WITH {
    diagnosisDate: date('2023-05-20'),
    diagnosedBy: 'D005',
    severity: 'Stage II',
    status: 'In Treatment'
}]->(dis);

MATCH (p:Patient {id: 'P006'}), (dis:Disease {id: 'DIS001'})
CREATE (p)-[:DIAGNOSED_WITH {
    diagnosisDate: date('2020-02-14'),
    diagnosedBy: 'D008',
    severity: 'Mild',
    status: 'Managed'
}]->(dis);

// David Lee - Asthma
MATCH (p:Patient {id: 'P007'}), (dis:Disease {id: 'DIS004'})
CREATE (p)-[:DIAGNOSED_WITH {
    diagnosisDate: date('2016-04-22'),
    diagnosedBy: 'D003',
    severity: 'Mild Persistent',
    status: 'Controlled'
}]->(dis);

// Emily Taylor - Type 2 Diabetes
MATCH (p:Patient {id: 'P008'}), (dis:Disease {id: 'DIS002'})
CREATE (p)-[:DIAGNOSED_WITH {
    diagnosisDate: date('2017-05-30'),
    diagnosedBy: 'D007',
    severity: 'Moderate',
    status: 'Managed'
}]->(dis);

// Christopher Anderson - Acute MI (recent)
MATCH (p:Patient {id: 'P009'}), (dis:Disease {id: 'DIS009'})
CREATE (p)-[:DIAGNOSED_WITH {
    diagnosisDate: date('2024-01-10'),
    diagnosedBy: 'D006',
    severity: 'STEMI',
    status: 'Recovered'
}]->(dis);

// ============================================
// CREATE PRESCRIPTIONS
// ============================================

// John Smith prescriptions
MATCH (p:Patient {id: 'P001'}), (doc:Doctor {id: 'D001'}), (med:Medication {id: 'MED001'})
CREATE (doc)-[:PRESCRIBED {
    prescriptionDate: date('2020-02-01'),
    dosage: '10mg once daily',
    duration: 'Ongoing',
    refills: 12,
    instructions: 'Take in the morning'
}]->(med)-[:PRESCRIBED_TO]->(p);

MATCH (p:Patient {id: 'P001'}), (doc:Doctor {id: 'D001'}), (med:Medication {id: 'MED003'})
CREATE (doc)-[:PRESCRIBED {
    prescriptionDate: date('2022-03-20'),
    dosage: '20mg once daily',
    duration: 'Ongoing',
    refills: 12,
    instructions: 'Take at bedtime'
}]->(med)-[:PRESCRIBED_TO]->(p);

MATCH (p:Patient {id: 'P001'}), (doc:Doctor {id: 'D001'}), (med:Medication {id: 'MED006'})
CREATE (doc)-[:PRESCRIBED {
    prescriptionDate: date('2022-03-20'),
    dosage: '81mg once daily',
    duration: 'Ongoing',
    refills: 12,
    instructions: 'Take with food'
}]->(med)-[:PRESCRIBED_TO]->(p);

// Mary Johnson prescriptions
MATCH (p:Patient {id: 'P002'}), (doc:Doctor {id: 'D001'}), (med:Medication {id: 'MED001'})
CREATE (doc)-[:PRESCRIBED {
    prescriptionDate: date('2018-08-01'),
    dosage: '20mg once daily',
    duration: 'Ongoing',
    refills: 12,
    instructions: 'Take in the morning'
}]->(med)-[:PRESCRIBED_TO]->(p);

MATCH (p:Patient {id: 'P002'}), (doc:Doctor {id: 'D007'}), (med:Medication {id: 'MED002'})
CREATE (doc)-[:PRESCRIBED {
    prescriptionDate: date('2019-04-01'),
    dosage: '500mg twice daily',
    duration: 'Ongoing',
    refills: 12,
    instructions: 'Take with meals'
}]->(med)-[:PRESCRIBED_TO]->(p);

// David Lee prescription
MATCH (p:Patient {id: 'P007'}), (doc:Doctor {id: 'D003'}), (med:Medication {id: 'MED004'})
CREATE (doc)-[:PRESCRIBED {
    prescriptionDate: date('2016-05-01'),
    dosage: '2 puffs as needed',
    duration: 'Ongoing',
    refills: 6,
    instructions: 'Use during asthma attacks'
}]->(med)-[:PRESCRIBED_TO]->(p);

// Emily Taylor prescription
MATCH (p:Patient {id: 'P008'}), (doc:Doctor {id: 'D007'}), (med:Medication {id: 'MED002'})
CREATE (doc)-[:PRESCRIBED {
    prescriptionDate: date('2017-06-15'),
    dosage: '500mg twice daily',
    duration: 'Ongoing',
    refills: 12,
    instructions: 'Take with meals'
}]->(med)-[:PRESCRIBED_TO]->(p);

// Michael Brown prescription
MATCH (p:Patient {id: 'P005'}), (doc:Doctor {id: 'D004'}), (med:Medication {id: 'MED005'})
CREATE (doc)-[:PRESCRIBED {
    prescriptionDate: date('2021-12-20'),
    dosage: '200mg three times daily',
    duration: '30 days',
    refills: 3,
    instructions: 'Take with food, as needed for pain'
}]->(med)-[:PRESCRIBED_TO]->(p);

// ============================================
// CREATE APPOINTMENTS
// ============================================

CREATE (apt1:Appointment {
    id: 'APT001',
    date: datetime('2024-11-05T10:00:00'),
    duration: 30,
    type: 'Follow-up',
    status: 'Scheduled',
    reason: 'Blood pressure check'
})

CREATE (apt2:Appointment {
    id: 'APT002',
    date: datetime('2024-11-10T14:30:00'),
    duration: 45,
    type: 'Initial Consultation',
    status: 'Scheduled',
    reason: 'New patient evaluation'
})

CREATE (apt3:Appointment {
    id: 'APT003',
    date: datetime('2024-10-20T09:00:00'),
    duration: 30,
    type: 'Follow-up',
    status: 'Completed',
    reason: 'Diabetes management',
    notes: 'A1C levels improved'
})

CREATE (apt4:Appointment {
    id: 'APT004',
    date: datetime('2024-10-25T11:00:00'),
    duration: 60,
    type: 'Procedure',
    status: 'Completed',
    reason: 'Joint injection',
    notes: 'Procedure successful, minimal discomfort'
})

CREATE (apt5:Appointment {
    id: 'APT005',
    date: datetime('2024-11-15T15:00:00'),
    duration: 45,
    type: 'Follow-up',
    status: 'Scheduled',
    reason: 'Chemotherapy session'
});

// Link appointments
MATCH (p:Patient {id: 'P001'}), (apt:Appointment {id: 'APT001'}), (doc:Doctor {id: 'D001'})
CREATE (p)-[:HAS_APPOINTMENT]->(apt)<-[:CONDUCTS]-(doc);

MATCH (p:Patient {id: 'P010'}), (apt:Appointment {id: 'APT002'}), (doc:Doctor {id: 'D007'})
CREATE (p)-[:HAS_APPOINTMENT]->(apt)<-[:CONDUCTS]-(doc);

MATCH (p:Patient {id: 'P008'}), (apt:Appointment {id: 'APT003'}), (doc:Doctor {id: 'D007'})
CREATE (p)-[:HAS_APPOINTMENT]->(apt)<-[:CONDUCTS]-(doc);

MATCH (p:Patient {id: 'P005'}), (apt:Appointment {id: 'APT004'}), (doc:Doctor {id: 'D004'})
CREATE (p)-[:HAS_APPOINTMENT]->(apt)<-[:CONDUCTS]-(doc);

MATCH (p:Patient {id: 'P006'}), (apt:Appointment {id: 'APT005'}), (doc:Doctor {id: 'D005'})
CREATE (p)-[:HAS_APPOINTMENT]->(apt)<-[:CONDUCTS]-(doc);

// ============================================
// CREATE LAB TESTS
// ============================================

CREATE (lab1:LabTest {
    id: 'LAB001',
    name: 'Complete Blood Count',
    code: 'CBC',
    date: date('2024-10-15'),
    status: 'Completed',
    result: 'Normal',
    notes: 'All parameters within normal range'
})

CREATE (lab2:LabTest {
    id: 'LAB002',
    name: 'Lipid Panel',
    code: 'LIPID',
    date: date('2024-10-01'),
    status: 'Completed',
    result: 'Elevated LDL',
    notes: 'LDL: 160 mg/dL, recommend lifestyle modifications'
})

CREATE (lab3:LabTest {
    id: 'LAB003',
    name: 'Hemoglobin A1C',
    code: 'HBA1C',
    date: date('2024-10-18'),
    status: 'Completed',
    result: '6.8%',
    notes: 'Improved from previous 7.2%'
})

CREATE (lab4:LabTest {
    id: 'LAB004',
    name: 'Kidney Function Panel',
    code: 'RENAL',
    date: date('2024-10-12'),
    status: 'Completed',
    result: 'Abnormal',
    notes: 'eGFR: 45, Stage 3 CKD confirmed'
});

// Link lab tests
MATCH (p:Patient {id: 'P001'}), (lab:LabTest {id: 'LAB001'}), (doc:Doctor {id: 'D001'})
CREATE (doc)-[:ORDERED]->(lab)<-[:UNDERWENT]-(p);

MATCH (p:Patient {id: 'P001'}), (lab:LabTest {id: 'LAB002'}), (doc:Doctor {id: 'D001'})
CREATE (doc)-[:ORDERED]->(lab)<-[:UNDERWENT]-(p);

MATCH (p:Patient {id: 'P008'}), (lab:LabTest {id: 'LAB003'}), (doc:Doctor {id: 'D007'})
CREATE (doc)-[:ORDERED]->(lab)<-[:UNDERWENT]-(p);

MATCH (p:Patient {id: 'P002'}), (lab:LabTest {id: 'LAB004'}), (doc:Doctor {id: 'D007'})
CREATE (doc)-[:ORDERED]->(lab)<-[:UNDERWENT]-(p);

// ============================================
// CREATE HOSPITAL ADMISSIONS
// ============================================

CREATE (adm1:Admission {
    id: 'ADM001',
    admissionDate: datetime('2024-01-10T08:30:00'),
    dischargeDate: datetime('2024-01-15T14:00:00'),
    reason: 'Acute Myocardial Infarction',
    type: 'Emergency',
    status: 'Discharged'
})

CREATE (adm2:Admission {
    id: 'ADM002',
    admissionDate: datetime('2024-09-05T12:00:00'),
    dischargeDate: datetime('2024-09-08T10:00:00'),
    reason: 'Pneumonia',
    type: 'Emergency',
    status: 'Discharged'
});

// Link admissions
MATCH (p:Patient {id: 'P009'}), (adm:Admission {id: 'ADM001'}), (h:Hospital {id: 'H001'}), (doc:Doctor {id: 'D006'})
CREATE (p)-[:ADMITTED_TO]->(adm)-[:AT_HOSPITAL]->(h)
CREATE (doc)-[:ATTENDING_PHYSICIAN]->(adm);

MATCH (p:Patient {id: 'P002'}), (adm:Admission {id: 'ADM002'}), (h:Hospital {id: 'H001'}), (doc:Doctor {id: 'D007'})
CREATE (p)-[:ADMITTED_TO]->(adm)-[:AT_HOSPITAL]->(h)
CREATE (doc)-[:ATTENDING_PHYSICIAN]->(adm);

// ============================================
// CREATE REFERRALS
// ============================================

MATCH (referring:Doctor {id: 'D007'}), (referred:Doctor {id: 'D005'}), (p:Patient {id: 'P006'})
CREATE (referring)-[:REFERRED {
    date: date('2023-05-10'),
    reason: 'Suspected breast cancer',
    urgency: 'High',
    status: 'Completed'
}]->(referred)<-[:REFERRED_TO]-(p);

MATCH (referring:Doctor {id: 'D006'}), (referred:Doctor {id: 'D008'}), (p:Patient {id: 'P009'})
CREATE (referring)-[:REFERRED {
    date: date('2024-01-12'),
    reason: 'Post-MI cardiac rehabilitation',
    urgency: 'Routine',
    status: 'Active'
}]->(referred)<-[:REFERRED_TO]-(p);

// ============================================
// VERIFICATION QUERY
// ============================================

// Return counts of each entity type
MATCH (n) 
RETURN labels(n)[0] as EntityType, count(n) as Count 
ORDER BY Count DESC;
