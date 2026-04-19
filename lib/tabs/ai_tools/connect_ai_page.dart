import 'package:flutter/material.dart';
import 'dart:math';

// ─────────────────────────────────────────────
//  SAINTGITS DATASET — embedded directly in code
//  No JSON file needed! Works on web and mobile!
// ─────────────────────────────────────────────
const List<Map<String, String>> _campusDataset = [
  {
    'question': 'What is SAINTGITS College of Engineering',
    'answer': 'SAINTGITS College of Engineering is a premier autonomous engineering institution located in Kottayam, Kerala.\n\nEstablished: 2002\nAffiliation: APJ Abdul Kalam Technological University (KTU)\nAutonomous status granted by UGC for 10 years from June 2020\nOnly unaided institute in Kerala with 7 NBA accredited programs\nRanked among Top 30 National Universities for Engineering (NIRF 2024)',
  },
  {
    'question': 'Who is the principal of SAINTGITS',
    'answer': 'The Principal of SAINTGITS College of Engineering is Dr. Sudha T.\n\nShe leads the academic and administrative functions of the college.\n\nFor official queries contact: www.saintgits.org',
  },
  {
    'question': 'Who is the chairman of SAINTGITS',
    'answer': 'The Executive Chairman of SAINTGITS College of Engineering is Er. Punnoose George.\n\nHe is also the Secretary of Mar Gregorios Educational Society.\n\nHe oversees the overall management and governance of SAINTGITS Group of Institutions.',
  },
  {
    'question': 'Who manages SAINTGITS college',
    'answer': 'SAINTGITS Management:\n\nExecutive Chairman: Er. Punnoose George\nPrincipal: Dr. Sudha T\nManager (Office Administration): Shaji Paul\nDean (Research and International Studies): Dr. M D Mathew\n\nThe college is managed by the Mar Gregorios Educational Society.',
  },
  {
    'question': 'Who is the dean of SAINTGITS',
    'answer': 'The Dean at SAINTGITS is Dr. M D Mathew.\n\nHe serves as Dean (Research and International Studies) and Associate Provost at SAINTGITS College of Engineering (Autonomous).\n\nHe oversees research activities and international collaborations.',
  },
  {
    'question': 'Where is SAINTGITS located',
    'answer': 'SAINTGITS College of Engineering\nKottukulam Hills, Pathamuttom,\nKottayam, Kerala - 686532\n\nThe campus is situated on a beautiful hilltop in Kottayam district, Kerala.\nSearch SAINTGITS College of Engineering Kottayam on Google Maps for directions.',
  },
  {
    'question': 'What is the address of SAINTGITS',
    'answer': 'Address: Kottukulam Hills, Pathamuttom, Kottayam, Kerala - 686532\n\nWebsite: www.saintgits.org\nContact the admission office for more details.',
  },
  {
    'question': 'When was SAINTGITS established',
    'answer': 'SAINTGITS College of Engineering was established in 2002.\n\nIt was established by a group of educators under the Mar Gregorios Educational Society.\n\nIt has grown to become one of the premier engineering institutions in Kerala, with autonomous status granted by UGC and 7 NBA accredited programs.',
  },
  {
    'question': 'What is the affiliation of SAINTGITS',
    'answer': 'SAINTGITS is affiliated to:\n\nAPJ Abdul Kalam Technological University (KTU)\nApproved by AICTE\nAutonomous status granted by UGC for 10 years from June 2020\n7 NBA accredited programs\nAICTE Extended EOA approval for 2024-2027',
  },
  {
    'question': 'What are the departments in SAINTGITS',
    'answer': 'Departments at SAINTGITS:\n\nB.Tech Programs:\n- Computer Science and Engineering (CSE)\n- Information Technology (IT)\n- Artificial Intelligence and Data Science (AI&DS)\n- Mechanical Engineering\n- Civil Engineering\n- Electrical and Electronics Engineering (EEE)\n- Electronics and Communication Engineering (ECE)\n- Robotics and Automation\n- Food Technology\n\nPG Programs:\n- MCA, M.Tech, MBA\n\nPhD programs also available.',
  },
  {
    'question': 'What courses are offered at SAINTGITS',
    'answer': 'Courses at SAINTGITS:\n\nUndergraduate:\n- B.Tech (4 years) with 9 specializations\n- B.Des (Design)\n\nPostgraduate:\n- M.Tech (2 years)\n- MCA (3 years)\n- MBA (2 years)\n\nDoctoral:\n- PhD programs\n\nAll affiliated to KTU and approved by AICTE.',
  },
  {
    'question': 'What is the fee structure of SAINTGITS',
    'answer': 'Fee Structure at SAINTGITS:\n\nB.Tech: Total fee approximately Rs 5.02 Lakhs (4 years)\nM.Tech: Approximately Rs 50,000 per year\nMBA: Rs 4.2 Lakhs total (2 years)\nHostel: Approximately Rs 1.76 Lakhs per year (meals included)\n\nContact admission office for latest and exact fee details.',
  },
  {
    'question': 'How much is the tuition fee',
    'answer': 'Tuition Fee at SAINTGITS:\n\nB.Tech total: Approximately Rs 5.02 Lakhs (4 years)\nM.Tech: Approximately Rs 50,000 per year\nMBA: Rs 4.2 Lakhs total (2 years)\n\nContact the admission office for exact and up to date fee details.',
  },
  {
    'question': 'What scholarships are available at SAINTGITS',
    'answer': 'Scholarships at SAINTGITS:\n\nFee Waivers based on Plus Two marks:\n- Full fee waiver for students with 95% and above\n- Special waiver for KEAM rank below 7500\n\nMerit Scholarships:\n- 90% and above marks: 50% scholarship\n- 85% and above marks: 25% scholarship\n\nInternal CGPA Scholarships:\n- CGPA 7.5 and above: Rs 75,000\n- CGPA 7.0 to 7.5: Rs 55,000\n- CGPA 6.0 to 7.0: Rs 45,000\n\nMinimum 75% attendance is required for scholarship eligibility.',
  },
  {
    'question': 'How to get admission in SAINTGITS',
    'answer': 'Admission Process at SAINTGITS:\n\nB.Tech:\n- Entrance: KEAM or JEE scores accepted\n- Counselling through CEE Kerala\n- Eligibility: 10+2 with Physics, Chemistry, Mathematics\n- Management quota seats also available\n\nM.Tech:\n- Valid GATE score mandatory\n\nMBA:\n- Entrance: CAT, CMAT, or KMAT Kerala\n\nPhD:\n- Minimum CGPA 6.5 from Masters degree\n\nApply at: www.saintgits.org',
  },
  {
    'question': 'What is the KEAM cutoff for SAINTGITS',
    'answer': 'SAINTGITS KEAM Cutoff 2024:\n\nGeneral Category overall cutoff rank: 11362 to 50234\n\nCutoff varies by branch and category.\n\nFor exact branch-wise cutoff details, visit: www.saintgits.org or check the official CEE Kerala website.',
  },
  {
    'question': 'Tell me about hostel facilities',
    'answer': 'Hostel Facilities at SAINTGITS:\n\n- Separate hostels for Boys and Girls\n- Multiple hostel blocks available\n- High-speed Wi-Fi in all hostel blocks\n- Mess and canteen with quality food\n- Students are permitted to go out on weekends\n- 24/7 security\n- Common rooms and recreation areas\n\nHostel Fee: Approximately Rs 1.76 Lakhs per year (meals included)\n\nContact the college office after admission confirmation for hostel booking.',
  },
  {
    'question': 'What is the hostel fee',
    'answer': 'Hostel Fee at SAINTGITS: Approximately Rs 1.76 Lakhs per year.\n\nThis includes meal charges.\n\nFacilities include:\n- Wi-Fi\n- 24/7 security\n- Separate blocks for boys and girls\n\nContact the hostel office for exact and latest fee details.',
  },
  {
    'question': 'What are the library facilities',
    'answer': 'Library at SAINTGITS:\n\n- Large, well-equipped central library\n- Thousands of books across all engineering disciplines\n- Digital library and e-resources\n- National and international journals\n- Dedicated reading rooms\n- OPAC (Online Public Access Catalog) available\n- Open during regular college hours',
  },
  {
    'question': 'What are the lab facilities',
    'answer': 'Labs at SAINTGITS:\n\n- Only college in Kerala with ANSYS tools in labs\n- Government-funded IoT Research Lab\n- Fab Lab for inventors and researchers\n- Modern computer labs with latest hardware\n- Mechatronics and Control Systems labs\n- Well-equipped labs in all departments\n- External students can also use facilities for a nominal fee',
  },
  {
    'question': 'What are the campus facilities',
    'answer': 'Campus Facilities at SAINTGITS:\n\n- Free Wi-Fi across the entire campus\n- Modern air-conditioned classrooms\n- Well-equipped labs in all departments\n- Large central library\n- Canteen (approximately Rs 75 to 80 per meal)\n- Sports facilities and annual tournaments\n- Separate Boys and Girls hostels\n- Transportation facility\n- Medical center on campus\n- Auditorium\n- ATM facility\n\nThe campus is situated on a scenic hilltop in Kottayam, Kerala.',
  },
  {
    'question': 'Is WiFi available in SAINTGITS',
    'answer': 'Yes, free high-speed Wi-Fi is available across the entire SAINTGITS campus.\n\n- Available in classrooms, labs, and library\n- Available in all hostel blocks\n- 24/7 internet connectivity\n\nStudents can connect using their college credentials.',
  },
  {
    'question': 'What are the placement details',
    'answer': 'Placements at SAINTGITS:\n\nPlacement Stats 2023-24:\n- Total placement offers: 208\n- Total placement drives: 59\n- Median salary (B.Tech): Rs 3.52 LPA (NIRF 2025)\n\nTop Recruiters:\nInfosys, VMWare, Amazon, TCS, IBM, MRF, SAP, Accenture, UST Global, IBS Software, Quest Global and 100+ more companies\n\nEligibility: Minimum CGPA 6.5 required\n\nSAINTGITS also hosts pooled campus drives for nearby colleges.',
  },
  {
    'question': 'What is the highest package at SAINTGITS',
    'answer': 'Placement Packages at SAINTGITS:\n\nHighest Package: 19.50 LPA\nMedian Package (NIRF 2025): Rs 3.52 LPA for B.Tech\n\nTop Recruiters: Infosys, VMWare, Amazon, TCS, IBM, SAP, Accenture and more\n\nMinimum CGPA 6.5 required for placements.',
  },
  {
    'question': 'Which companies recruit from SAINTGITS',
    'answer': 'Top Recruiters at SAINTGITS:\n\nIT Companies:\nInfosys, TCS, Wipro, IBM, VMWare, SAP, Accenture, UST Global, IBS Software, Quest Global, Amazon\n\nCore Companies:\nMRF, L&T, TATA, Bosch, Siemens\n\nTotal: 100+ companies recruit every year.\n\nIn 2023-24, 208 total offers were made through 59 placement drives.',
  },
  {
    'question': 'Tell me about events at SAINTGITS',
    'answer': 'Events at SAINTGITS:\n\nNAKSHATRA - Annual Techno-Cultural Festival:\n- One of the biggest college fests in Kerala\n- 4500+ students from colleges across India participate\n- Technical and cultural competitions\n- Held at the beginning of every academic year\n\nSRISHTI - Major intercollege event\n\nOther Events:\n- National and state level seminars\n- Technical symposiums\n- Hackathons and coding contests\n- Sports tournaments\n- Department level events',
  },
  {
    'question': 'What is Nakshatra fest',
    'answer': 'NAKSHATRA is the Annual Techno-Cultural Festival of SAINTGITS College of Engineering.\n\n- One of the biggest college fests in Kerala\n- Over 4500 students participate from colleges across India\n- Technical competitions including coding contests and project exhibitions\n- Cultural performances and events\n- Held at the beginning of every academic year',
  },
  {
    'question': 'What sports facilities are available',
    'answer': 'Sports Facilities at SAINTGITS:\n\n- Cricket ground\n- Football field\n- Basketball court\n- Volleyball court\n- Badminton court\n- Table tennis\n- Indoor games room\n- Annual sports meet\n- Inter-department tournaments',
  },
  {
    'question': 'What clubs are available at SAINTGITS',
    'answer': 'Clubs and Societies at SAINTGITS:\n\nTechnical Clubs:\n- Coding Club\n- Robotics Club\n- IEEE Student Chapter\n- CSI Student Chapter\n- ISTE Chapter\n\nCultural Clubs:\n- Music Club\n- Dance Club\n- Drama Club\n- Photography Club\n\nSocial and Service:\n- NSS (National Service Scheme)\n- NCC\n- Nature Club',
  },
  {
    'question': 'What is the canteen like',
    'answer': 'Canteen at SAINTGITS:\n\n- Affordable prices (approximately Rs 75 to 80 per meal)\n- Variety of food options available\n- Breakfast, lunch, and snacks served\n- Clean and hygienic environment\n- Open during regular college hours',
  },
  {
    'question': 'Is there transportation at SAINTGITS',
    'answer': 'Transportation at SAINTGITS:\n\n- College bus facility is available\n- Routes covering major areas in Kottayam\n- Affordable transport fees\n- Regular timing schedules\n\nContact the college office for bus routes and timing details.',
  },
  {
    'question': 'What CGPA is required for placements',
    'answer': 'CGPA Requirements for Placements at SAINTGITS:\n\nMinimum CGPA required: 6.5\nNo active backlogs allowed\n\nCGPA also matters for scholarships:\n- CGPA 7.5 and above: Rs 75,000 scholarship\n- CGPA 7.0 to 7.5: Rs 55,000 scholarship\n- CGPA 6.0 to 7.0: Rs 45,000 scholarship',
  },
  {
    'question': 'What is the attendance requirement',
    'answer': 'Attendance Requirements at SAINTGITS:\n\nMinimum attendance required: 75%\n\nConsequences of falling below 75%:\n- Not eligible to appear for end semester exams\n- Not eligible for merit scholarships\n\nTips to maintain attendance:\n- Attend all scheduled classes\n- Apply for medical leave if sick\n- Inform faculty in advance for planned absences',
  },
  {
    'question': 'What is the contact number of SAINTGITS',
    'answer': 'Contact SAINTGITS:\n\nWebsite: www.saintgits.org\nAddress: Kottukulam Hills, Pathamuttom, Kottayam, Kerala - 686532\n\nFor admission queries, placement information, or general inquiries, visit the official website or contact the respective department office on working days.',
  },
  {
    'question': 'What is the ranking of SAINTGITS',
    'answer': 'Rankings and Achievements of SAINTGITS:\n\n- Ranked among Top 30 National Universities for Engineering (NIRF 2024)\n- Ranked as India best Management Institute by NIRF\n- Only unaided institute in Kerala with 7 NBA accredited programs\n- Autonomous status by UGC\n- AICTE approved with extended EOA for 2024-2027\n- Won First Prize at KPIT Sparkle 2026 Innovation Competition',
  },
  {
    'question': 'What are the college timings',
    'answer': 'College Timings at SAINTGITS:\n\nRegular Classes: Monday to Friday, 9:00 AM to 4:00 PM\nSaturday: Alternate working days, 9:00 AM to 1:00 PM\nCollege Office: Monday to Friday, 9:00 AM to 5:00 PM\nLibrary: Open during regular college hours\n\nTimings may vary. Check the official notice board for updates.',
  },
  {
    'question': 'How many seats are available',
    'answer': 'Seat Availability at SAINTGITS:\n\nB.Tech seats per branch:\n- CSE: 120 seats\n- IT: 60 seats\n- AI and Data Science: 60 seats\n- ECE: 60 seats\n- EEE: 60 seats\n- Mechanical Engineering: 60 seats\n- Civil Engineering: 120 seats\n- Robotics and Automation: 60 seats\n- Food Technology: 60 seats',
  },
  {
    'question': 'Tell me about AI and Data Science department',
    'answer': 'Artificial Intelligence and Data Science (AI&DS) at SAINTGITS:\n\n- 60 seats per year\n- State-of-the-art AI and ML labs\n- Industry-experienced faculty\n- Strong focus on practical projects\n- Excellent placement opportunities\n\nKey subjects:\n- Machine Learning and Deep Learning\n- Data Analytics\n- Python and R programming\n- Big Data technologies\n- Neural Networks',
  },
  {
    'question': 'What is the exam pattern',
    'answer': 'Exam Pattern at SAINTGITS (KTU Autonomous):\n\nInternal Assessment:\n- 2 series exams per semester\n- Assignments and presentations\n- Lab records\n- Minimum 75% attendance required\n\nEnd Semester Exam:\n- University exam conducted under KTU\n- 3 hours duration\n- Theory and practical exams\n\nGrading:\n- Credit-based CGPA system\n- CGPA calculated each semester',
  },
  {
    'question': 'How to apply for scholarship',
    'answer': 'Scholarship Application at SAINTGITS:\n\nMerit scholarships are applied automatically at the time of admission based on Plus Two marks.\n\nCGPA-based scholarships are processed at the end of each academic year.\n\nGovernment scholarships can be applied through: scholarships.gov.in\n\nRequirements:\n- Minimum 75% attendance\n- No active backlogs\n\nContact the scholarship office for detailed information.',
  },
  {
    'question': 'Is there medical facility at SAINTGITS',
    'answer': 'Medical Facilities at SAINTGITS:\n\n- First aid facility available on campus\n- Medical center with a nurse on duty\n- Tie-up with nearby hospitals for emergencies\n- Ambulance available for emergencies\n\nNearby Hospital: Kottayam Medical College\n\nStudent health and safety is a priority at SAINTGITS.',
  },
  {
    'question': 'Tell me about CSE department',
    'answer': 'Computer Science and Engineering (CSE) at SAINTGITS:\n\n- NBA accredited department\n- 120 seats per year\n- Modern computer labs with latest hardware\n- Strong placement record\n- Active coding club and hackathon participation\n- Industry-experienced faculty\n\nTop Recruiters: Infosys, TCS, VMWare, Amazon, IBM and more.',
  },
  {
    'question': 'Tell me about MCA program',
    'answer': 'MCA (Master of Computer Applications) at SAINTGITS:\n\nDuration: 3 years (6 semesters)\nAffiliation: KTU\n\nEligibility:\n- Any degree with Mathematics\n- Valid KMAT score\n\nHighlights:\n- Strong industry connections\n- Good placement support\n- Modern computer labs\n- Experienced faculty',
  },
  {
    'question': 'Tell me about MBA program',
    'answer': 'MBA at SAINTGITS:\n\nDuration: 2 years (4 semesters)\nTotal Fee: Rs 4.2 Lakhs\n\nEligibility:\n- Any degree with 50% marks\n- Valid CAT, CMAT, or KMAT Kerala score\n\nSpecializations:\n- Finance\n- Marketing\n- Human Resources\n- Operations\n- Logistics and Supply Chain Management\n\nRanked as India best Management Institute by NIRF.',
  },
  {
    'question': 'What is NSS at SAINTGITS',
    'answer': 'NSS (National Service Scheme) at SAINTGITS:\n\n- Active NSS unit on campus\n- Regular community service activities\n- Annual NSS camp\n- Blood donation drives\n- Environmental awareness programs\n- Village adoption programs\n\nNSS participation adds value to student profiles and overall college life.',
  },
  {
    'question': 'What is the placement process',
    'answer': 'Placement Process at SAINTGITS:\n\nStep 1: Register with the Training and Placement Cell\nStep 2: Attend pre-placement training sessions\nStep 3: Apply for companies visiting campus\nStep 4: Aptitude test\nStep 5: Technical interview\nStep 6: HR interview\nStep 7: Receive offer letter\n\nEligibility: Minimum CGPA 6.5 and no active backlogs',
  },
  {
    'question': 'What is the grading system',
    'answer': 'Grading System at SAINTGITS (KTU Autonomous):\n\nS grade: 90 to 100 marks - 10 grade points\nA+ grade: 85 to 89 marks - 9 grade points\nA grade: 80 to 84 marks - 8.5 grade points\nB+ grade: 70 to 79 marks - 8 grade points\nB grade: 60 to 69 marks - 7 grade points\nC+ grade: 50 to 59 marks - 6 grade points\nC grade: 45 to 49 marks - 5 grade points\nD grade: 40 to 44 marks - 4 grade points\nF grade: below 40 marks - Fail\n\nCGPA is calculated as the weighted average of all grade points.',
  },
  {
    'question': 'How to reach SAINTGITS from Kottayam',
    'answer': 'How to Reach SAINTGITS:\n\nFrom Kottayam City (approximately 25 km):\n- KSRTC buses available to Pathamuttom\n- College bus service from Kottayam city\n- Auto rickshaw and taxi available from Kottayam\n\nNearest Railway Station: Kottayam Railway Station (approximately 25 km)\nNearest Airport: Cochin International Airport (approximately 90 km)\n\nSearch SAINTGITS College on Google Maps for exact directions.',
  },
  {
    'question': 'What is the dress code',
    'answer': 'Dress Code at SAINTGITS:\n\nBoys: Formal shirt and trousers\nGirls: Formal salwar or churidar or saree\nLab sessions: Lab coat required in relevant labs\nCollege ID card must be worn at all times on campus\n\nProper dress code is mandatory on all working days.',
  },
  {
    'question': 'What extracurricular activities are available',
    'answer': 'Extracurricular Activities at SAINTGITS:\n\nFests and Events:\n- NAKSHATRA - Annual Techno-Cultural Fest\n- SRISHTI - Intercollege event\n\nTechnical:\n- Hackathons and coding contests\n- IEEE, CSI, and ISTE chapter events\n- Project exhibitions\n\nCultural:\n- Music, dance, and drama competitions\n- Photography and fine arts contests\n\nSports:\n- Annual sports meet\n- Inter-department tournaments\n\nSocial Service:\n- NSS camps\n- Blood donation drives\n- Environmental initiatives',
  },
  {
    'question': 'What achievements has SAINTGITS won recently',
    'answer': 'Recent Achievements of SAINTGITS:\n\n- First Prize with Rs 10 Lakhs cash award at KPIT Sparkle 2026 Innovation Competition\n- ASCE Saintgits Team represented India at international competition in Louisiana USA\n- ASCE Saintgits won Third Prize at National Concrete Canoe Competition in Chandigarh\n- Won IDA STEM Award for Community Development\n- NIRF ranking among Top 30 National Universities for Engineering\n- Ranked as India best Management Institute by NIRF\n- Only NBA accredited B.Tech Food Technology programme in Kerala',
  },
  {
    'question': 'What is the college website',
    'answer': 'SAINTGITS College of Engineering official website: www.saintgits.org\n\nYou can find information about:\n- Admissions and courses\n- Fee structure\n- Placements\n- Faculty and departments\n- Events and news\n- Scholarships\n- Governing body details',
  },
  {
    'question': 'Tell me about Food Technology department',
    'answer': 'Food Technology at SAINTGITS:\n\n- The only NBA accredited B.Tech Food Technology programme in Kerala\n- This is a unique distinction that sets SAINTGITS apart from other colleges\n- Well-equipped food technology labs\n- Strong industry connections in the food sector\n\nThis program is one of the highlights of SAINTGITS among engineering colleges in Kerala.',
  },
  {
    'question': 'Does SAINTGITS have research center',
    'answer': 'Research at SAINTGITS:\n\n- Government-funded IoT Research Lab\n- Fab Lab for inventors and innovators\n- Only college in Kerala with ANSYS tools\n- Active PhD research programs\n- Industry-collaborated research projects\n- Publications in national and international journals\n- External researchers can use facilities\n\nSAINTGITS strongly encourages research and innovation.',
  },
  {
    'question': 'What is the vision of SAINTGITS',
    'answer': 'Vision of SAINTGITS:\n\nTo be a globally recognized institution for technical education, research, and innovation, producing competent professionals with strong ethical values.\n\nMission:\n- Provide quality technical education\n- Foster research and innovation\n- Develop industry-ready professionals\n- Inculcate ethical and social values\n- Promote holistic development of students',
  },
];

// ─────────────────────────────────────────────
//  TF-IDF + COSINE SIMILARITY ENGINE
// ─────────────────────────────────────────────
class TFIDFEngine {

  static const Set<String> _stopWords = {
    'is', 'the', 'a', 'an', 'are', 'was', 'were', 'what',
    'where', 'when', 'how', 'who', 'which', 'i', 'my', 'me',
    'do', 'does', 'can', 'of', 'to', 'in', 'at', 'for',
    'on', 'and', 'or', 'tell', 'about', 'please', 'need',
    'want', 'know', 'get', 'give', 'have', 'has', 'had',
    'will', 'would', 'could', 'should', 'its', 'it', 'this',
    'that', 'these', 'those', 'with', 'from', 'by', 'as',
  };

  static const Map<String, String> _synonyms = {
    'fee': 'payment', 'fees': 'payment', 'pay': 'payment', 'cost': 'payment',
    'food': 'cafeteria', 'canteen': 'cafeteria', 'eat': 'cafeteria', 'mess': 'cafeteria',
    'teacher': 'professor', 'faculty': 'professor', 'lecturer': 'professor',
    'exam': 'examination', 'test': 'examination',
    'marks': 'result', 'grade': 'result', 'score': 'result',
    'wifi': 'internet', 'network': 'internet',
    'bus': 'transport', 'vehicle': 'transport',
    'stipend': 'scholarship', 'financial': 'scholarship',
    'department': 'branch', 'departments': 'branch',
    'course': 'program', 'courses': 'program',
    'placement': 'job', 'placements': 'job', 'recruit': 'job',
    'fest': 'event', 'festival': 'event', 'nakshatra': 'event',
    'principal': 'head', 'director': 'head',
    'chairman': 'head', 'dean': 'head', 'manager': 'head',
    'rank': 'ranking', 'position': 'ranking',
    'admission': 'join', 'apply': 'join', 'enroll': 'join',
    'location': 'address',
    'hostel': 'accommodation', 'dorm': 'accommodation',
    'library': 'books', 'reading': 'books',
  };

  static const Map<String, String> _corrections = {
    'libary': 'library', 'librry': 'library',
    'cafetria': 'cafeteria', 'scolarship': 'scholarship',
    'hostell': 'hostel', 'hostal': 'hostel',
    'collge': 'college', 'colege': 'college',
    'wify': 'wifi', 'saintgit': 'saintgits',
    'placment': 'placement', 'departmnt': 'department',
    'princple': 'principal', 'princpal': 'principal',
    'prinicpal': 'principal', 'chairmn': 'chairman',
    'addmission': 'admission', 'admision': 'admission',
  };

  Map<String, double> _idfScores = {};
  List<Map<String, double>> _documentVectors = [];
  List<String> _answers = [];
  bool isReady = false;

  String _correctSpelling(String word) => _corrections[word] ?? word;

  String _stem(String word) {
    if (word.endsWith('ing') && word.length > 5) return word.substring(0, word.length - 3);
    if (word.endsWith('tion') && word.length > 5) return word.substring(0, word.length - 4);
    if (word.endsWith('ed') && word.length > 4) return word.substring(0, word.length - 2);
    if (word.endsWith('es') && word.length > 3) return word.substring(0, word.length - 2);
    if (word.endsWith('s') && word.length > 3) return word.substring(0, word.length - 1);
    if (word.endsWith('ly') && word.length > 4) return word.substring(0, word.length - 2);
    return word;
  }

  List<String> preprocess(String text) {
    String cleaned = text.toLowerCase().replaceAll(RegExp(r'[^a-zA-Z0-9\s]'), '').trim();
    List<String> tokens = cleaned.split(' ').where((w) => w.isNotEmpty).toList();
    tokens = tokens.map((w) => _correctSpelling(w)).toList();
    tokens = tokens.where((w) => !_stopWords.contains(w)).toList();
    tokens = tokens.map((w) => _synonyms[w] ?? w).toList();
    tokens = tokens.map((w) => _stem(w)).toList();
    return tokens;
  }

  Map<String, double> _computeTF(List<String> tokens) {
    Map<String, double> tf = {};
    if (tokens.isEmpty) return tf;
    for (String token in tokens) {
      tf[token] = (tf[token] ?? 0) + 1;
    }
    tf.forEach((key, value) { tf[key] = value / tokens.length; });
    return tf;
  }

  Map<String, double> _computeIDF(List<List<String>> allDocuments) {
    Map<String, double> idf = {};
    int totalDocs = allDocuments.length;
    Map<String, int> docFrequency = {};
    for (List<String> doc in allDocuments) {
      Set<String> uniqueWords = doc.toSet();
      for (String word in uniqueWords) {
        docFrequency[word] = (docFrequency[word] ?? 0) + 1;
      }
    }
    docFrequency.forEach((word, count) {
      idf[word] = log(totalDocs / count);
    });
    return idf;
  }

  Map<String, double> _computeTFIDF(List<String> tokens) {
    Map<String, double> tf = _computeTF(tokens);
    Map<String, double> tfidf = {};
    tf.forEach((word, tfScore) {
      double idfScore = _idfScores[word] ?? 0.0;
      tfidf[word] = tfScore * idfScore;
    });
    return tfidf;
  }

  double _cosineSimilarity(Map<String, double> vecA, Map<String, double> vecB) {
    if (vecA.isEmpty || vecB.isEmpty) return 0.0;
    double dotProduct = 0.0;
    vecA.forEach((word, scoreA) {
      if (vecB.containsKey(word)) dotProduct += scoreA * vecB[word]!;
    });
    double magA = sqrt(vecA.values.fold(0.0, (sum, val) => sum + val * val));
    double magB = sqrt(vecB.values.fold(0.0, (sum, val) => sum + val * val));
    if (magA == 0 || magB == 0) return 0.0;
    return dotProduct / (magA * magB);
  }

  void buildIndex(List<Map<String, String>> dataset) {
    _answers = dataset.map((item) => item['answer']!).toList();
    List<List<String>> allDocuments = dataset.map((item) => preprocess(item['question']!)).toList();
    _idfScores = _computeIDF(allDocuments);
    _documentVectors = allDocuments.map((tokens) => _computeTFIDF(tokens)).toList();
    isReady = true;
    debugPrint('TF-IDF index built: ${_documentVectors.length} documents');
  }

  String? findAnswer(String userQuestion) {
    if (!isReady || _documentVectors.isEmpty) return null;
    List<String> userTokens = preprocess(userQuestion);
    if (userTokens.isEmpty) return null;
    Map<String, double> queryVector = _computeTFIDF(userTokens);
    double bestScore = 0.0;
    int bestIndex = -1;
    for (int i = 0; i < _documentVectors.length; i++) {
      double score = _cosineSimilarity(queryVector, _documentVectors[i]);
      if (score > bestScore) {
        bestScore = score;
        bestIndex = i;
      }
    }
    debugPrint('TF-IDF Cosine best score: $bestScore');
    if (bestScore >= 0.10 && bestIndex != -1) return _answers[bestIndex];
    return null;
  }
}

// ─────────────────────────────────────────────
//  MESSAGE MODEL
// ─────────────────────────────────────────────
enum _Sender { user, ai }

class _Message {
  final String text;
  final _Sender sender;
  _Message({required this.text, required this.sender});
}

// ─────────────────────────────────────────────
//  CONNECT AI PAGE
// ─────────────────────────────────────────────
class ConnectAIPage extends StatefulWidget {
  const ConnectAIPage({super.key});

  @override
  State<ConnectAIPage> createState() => _ConnectAIPageState();
}

class _ConnectAIPageState extends State<ConnectAIPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final TFIDFEngine _tfidf = TFIDFEngine();

  static const _bg            = Color(0xFF0F0F13);
  static const _surface       = Color(0xFF1A1A22);
  static const _userBubble    = Color(0xFF2563EB);
  static const _aiBubble      = Color(0xFF1E1E28);
  static const _accent        = Color(0xFF3B82F6);
  static const _textPrimary   = Color(0xFFE8E8F0);
  static const _textSecondary = Color(0xFF8888AA);
  static const _inputBg       = Color(0xFF16161F);
  static const _divider       = Color(0xFF2A2A38);

  final List<_Message> _messages = [];
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    // Build index directly from embedded dataset — no file loading needed!
    _tfidf.buildIndex(_campusDataset);
    _messages.add(_Message(
      text: '',
      sender: _Sender.ai,
    ));
  }

  void _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(_Message(text: text, sender: _Sender.user));
      _isTyping = true;
      _controller.clear();
    });
    _scrollToBottom();
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    final answer = _tfidf.findAnswer(text);
    setState(() {
      _isTyping = false;
      _messages.add(_Message(
        text: answer ??
            'I do not have information about that yet.\n\nTry asking about:\n- Principal or management\n- College info and history\n- Departments and courses\n- Fee structure\n- Hostel and facilities\n- Placements and packages\n- Scholarships\n- Events and fests\n\nOr rephrase your question.',
        sender: _Sender.ai,
      ));
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 100,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(child: _buildMessageList()),
          if (_isTyping) _buildTypingIndicator(),
          _buildSuggestedQuestions(),
          _buildInputBar(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: _surface,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: _textPrimary, size: 20),
        onPressed: () => Navigator.maybePop(context),
      ),
      title: Row(
        children: [
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.school_rounded, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 10),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Connect AI', style: TextStyle(color: _textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
              Text('TF-IDF + Cosine Similarity', style: TextStyle(color: _textSecondary, fontSize: 11)),
            ],
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Icon(Icons.circle, size: 10, color: _tfidf.isReady ? Colors.greenAccent : Colors.redAccent),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: _divider),
      ),
    );
  }

  Widget _buildMessageList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      itemCount: _messages.length,
      itemBuilder: (context, index) => _buildMessageBubble(_messages[index]),
    );
  }

  Widget _buildMessageBubble(_Message msg) {
    final isUser = msg.sender == _Sender.user;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!isUser) _botAvatar(),
              if (!isUser) const SizedBox(width: 8),
              Flexible(
                child: Container(
                  constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: isUser ? _userBubble : _aiBubble,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft: Radius.circular(isUser ? 18 : 4),
                      bottomRight: Radius.circular(isUser ? 4 : 18),
                    ),
                    border: !isUser ? Border.all(color: _divider, width: 1) : null,
                  ),
                  child: Text(msg.text, style: const TextStyle(color: _textPrimary, fontSize: 14, height: 1.5)),
                ),
              ),
              if (isUser) const SizedBox(width: 8),
              if (isUser) _userAvatar(),
            ],
          ),
          if (!isUser)
            Padding(
              padding: const EdgeInsets.only(left: 44, top: 4),
              child: Row(
                children: const [
                  Icon(Icons.auto_awesome_rounded, size: 11, color: Colors.greenAccent),
                  SizedBox(width: 4),
                  Text('SAINTGITS Dataset · TF-IDF + Cosine Similarity',
                      style: TextStyle(color: Colors.greenAccent, fontSize: 10)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _botAvatar() => Container(
        width: 30, height: 30,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(9),
        ),
        child: const Icon(Icons.school_rounded, color: Colors.white, size: 16),
      );

  Widget _userAvatar() => Container(
        width: 30, height: 30,
        decoration: BoxDecoration(color: _userBubble, borderRadius: BorderRadius.circular(9)),
        child: const Center(
          child: Text('J', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
        ),
      );

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(left: 16, bottom: 8),
      child: Row(
        children: [
          _botAvatar(),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: _aiBubble,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _divider),
            ),
            child: Row(
              children: List.generate(3, (i) => _TypingDot(delay: Duration(milliseconds: i * 200))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestedQuestions() {
    final suggestions = ['Who is the principal', 'Fee structure', 'Departments', 'Hostel', 'Placements', 'Scholarships', 'Events', 'WiFi'];
    return Container(
      height: 42,
      color: _bg,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: suggestions.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {
              _controller.text = suggestions[index];
              _sendMessage();
            },
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _divider),
              ),
              child: Text(suggestions[index], style: const TextStyle(color: _textSecondary, fontSize: 12)),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      color: _inputBg,
      padding: EdgeInsets.only(
        left: 16, right: 12, top: 10,
        bottom: MediaQuery.of(context).padding.bottom + 10,
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              style: const TextStyle(color: _textPrimary, fontSize: 14.5),
              maxLines: null,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _sendMessage(),
              decoration: InputDecoration(
                hintText: 'Ask about SAINTGITS...',
                hintStyle: const TextStyle(color: _textSecondary, fontSize: 14.5),
                filled: true,
                fillColor: _surface,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: const BorderSide(color: _divider)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: const BorderSide(color: _divider)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: const BorderSide(color: _accent, width: 1.5)),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _sendMessage,
            child: Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF3B82F6), Color(0xFF6366F1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypingDot extends StatefulWidget {
  final Duration delay;
  const _TypingDot({required this.delay});
  @override
  State<_TypingDot> createState() => _TypingDotState();
}

class _TypingDotState extends State<_TypingDot> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))..repeat(reverse: true);
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
    Future.delayed(widget.delay, () { if (mounted) _ctrl.forward(); });
  }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _anim,
      child: Container(
        width: 7, height: 7,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: const BoxDecoration(color: Color(0xFF8888AA), shape: BoxShape.circle),
      ),
    );
  }
}