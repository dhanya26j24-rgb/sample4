import '../models/government_scheme.dart';

class SchemeService {
  const SchemeService();

  static const List<String> categories = [
    'Education',
    'Agriculture',
    'Healthcare',
    'Employment',
    'Women Welfare',
    'Senior Citizens',
    'Housing',
    'Financial Assistance',
  ];

  static const List<GovernmentScheme> _schemes = [
    GovernmentScheme(
      id: 'edu-1',
      name: 'National Scholarship Portal',
      category: 'Education',
      department: 'Ministry of Education',
      description: 'Merit and means-based scholarships for school and college students.',
      eligibility: 'Students enrolled in recognized institutions meeting income criteria.',
      benefits: 'Annual tuition support and maintenance allowance.',
      deadline: '15 Jan 2027',
      officialUrl: 'https://scholarships.gov.in',
    ),
    GovernmentScheme(
      id: 'edu-2',
      name: 'Skill & Digital Learning Grant',
      category: 'Education',
      department: 'Higher Education Board',
      description: 'Financial aid for certified online courses and vocational training.',
      eligibility: 'Youth aged 16–30 pursuing accredited technical or digital skills.',
      benefits: 'Up to 100% reimbursement of approved certification fees.',
      deadline: '28 Feb 2027',
      officialUrl: 'https://www.education.gov.in',
    ),
    GovernmentScheme(
      id: 'agr-1',
      name: 'Farmer Income Support Scheme',
      category: 'Agriculture',
      department: 'Ministry of Agriculture',
      description: 'Direct seasonal benefit transfers for registered small-scale farmers.',
      eligibility: 'Small and marginal landholding farmer families.',
      benefits: 'Direct bank transfer in three equal installments per year.',
      deadline: '31 Mar 2027',
      officialUrl: 'https://pmkisan.gov.in',
    ),
    GovernmentScheme(
      id: 'agr-2',
      name: 'Crop Insurance Shield',
      category: 'Agriculture',
      department: 'Department of Agri Welfare',
      description: 'Subsidized protection against natural calamities and yield loss.',
      eligibility: 'All farmers growing notified crops in insured areas.',
      benefits: 'Comprehensive crop loss compensation at low premium rates.',
      deadline: '20 Feb 2027',
      officialUrl: 'https://pmfby.gov.in',
    ),
    GovernmentScheme(
      id: 'hea-1',
      name: 'Citizen Health Shield',
      category: 'Healthcare',
      department: 'Department of Health',
      description: 'Cashless preventive and secondary care coverage for eligible families.',
      eligibility: 'Families listed in the national socio-economic welfare registry.',
      benefits: 'Up to \$6,000 annual cashless hospitalization coverage per family.',
      deadline: 'Open Year-Round',
      officialUrl: 'https://nha.gov.in',
    ),
    GovernmentScheme(
      id: 'emp-1',
      name: 'Youth Skill Apprenticeship',
      category: 'Employment',
      department: 'Ministry of Labour',
      description: 'Paid on-the-job training with partner public and private enterprises.',
      eligibility: 'Graduates and diploma holders aged 18–28.',
      benefits: 'Monthly stipend and nationally recognized completion certificate.',
      deadline: '10 Feb 2027',
      officialUrl: 'https://www.apprenticeshipindia.gov.in',
    ),
    GovernmentScheme(
      id: 'wom-1',
      name: 'Women Entrepreneurship Fund',
      category: 'Women Welfare',
      department: 'Ministry of Women & Child',
      description: 'Low-interest business loans and mentorship for women-led ventures.',
      eligibility: 'Women founders of micro or small businesses.',
      benefits: 'Subsidized credit access, training, and market linkage support.',
      deadline: '15 Mar 2027',
      officialUrl: 'https://wcd.nic.in',
    ),
    GovernmentScheme(
      id: 'sen-1',
      name: 'Senior Pension Plan',
      category: 'Senior Citizens',
      department: 'Social Security Department',
      description: 'Monthly pension support for eligible citizens aged 60 and above.',
      eligibility: 'Resident citizens aged 60+ meeting household income limits.',
      benefits: 'Guaranteed monthly pension transferred directly to bank account.',
      deadline: 'Open Year-Round',
      officialUrl: 'https://nsap.nic.in',
    ),
    GovernmentScheme(
      id: 'hou-1',
      name: 'Urban Housing Grant',
      category: 'Housing',
      department: 'Ministry of Housing',
      description: 'Subsidized home loan interest support for first-time homebuyers.',
      eligibility: 'Families who do not currently own a permanent house.',
      benefits: 'Interest subsidy on eligible home loans.',
      deadline: '31 Jan 2027',
      officialUrl: 'https://pmaymis.gov.in',
    ),
    GovernmentScheme(
      id: 'fin-1',
      name: 'Small Business Credit Guarantee',
      category: 'Financial Assistance',
      department: 'National Credit Board',
      description: 'Collateral-free loans for eligible micro and small enterprises.',
      eligibility: 'Registered micro and small enterprises with a valid business plan.',
      benefits: 'Credit guarantee coverage reducing collateral requirements.',
      deadline: '30 Apr 2027',
      officialUrl: 'https://www.cgtmse.in',
    ),
  ];

  List<GovernmentScheme> getAll() => _schemes;

  List<GovernmentScheme> getByCategory(String? category) {
    if (category == null || category == 'All') return _schemes;
    return _schemes.where((s) => s.category == category).toList();
  }
}
