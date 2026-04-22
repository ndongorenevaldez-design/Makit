import '../../repositories/investment_repository.dart';

class MockInvestmentService implements InvestmentRepository {
  final List<Map<String, dynamic>> _mockProjects = [
    {
      'id': 'proj1',
      'ownerId': 'farmer-456',
      'title': '2 Hectares of Maize',
      'description': 'Need \$1,000 to cultivate 2 hectares of maize. Expected ROI: 25% in 4 months.',
      'requiredCapital': 1000.0,
      'fundedCapital': 250.0,
      'expectedRoi': 25.0,
      'durationMonths': 4,
    }
  ];

  @override
  Future<List<Map<String, dynamic>>> getProjects() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return _mockProjects;
  }

  @override
  Future<List<Map<String, dynamic>>> getProjectsByFarmer(String farmerId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockProjects.where((p) => p['ownerId'] == farmerId).toList();
  }

  @override
  Future<Map<String, dynamic>> createProject(Map<String, dynamic> project) async {
    await Future.delayed(const Duration(seconds: 1));
    final newProject = {
      ...project,
      'id': 'proj${DateTime.now().millisecondsSinceEpoch}',
      'fundedCapital': 0.0,
    };
    _mockProjects.add(newProject);
    return newProject;
  }

  @override
  Future<Map<String, dynamic>> fundProject(String projectId, double amount) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _mockProjects.indexWhere((p) => p['id'] == projectId);
    if (index == -1) throw Exception('Project not found');
    
    final project = _mockProjects[index];
    final newFunded = (project['fundedCapital'] as double) + amount;
    
    _mockProjects[index] = {...project, 'fundedCapital': newFunded};
    return _mockProjects[index];
  }
}
