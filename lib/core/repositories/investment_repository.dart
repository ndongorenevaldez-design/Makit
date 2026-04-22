abstract class InvestmentRepository {
  Future<List<Map<String, dynamic>>> getProjects();
  Future<List<Map<String, dynamic>>> getProjectsByFarmer(String farmerId);
  Future<Map<String, dynamic>> createProject(Map<String, dynamic> project);
  Future<Map<String, dynamic>> fundProject(String projectId, double amount);
}
