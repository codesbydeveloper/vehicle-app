class ApiEndpoints {
  ApiEndpoints._();

  static const login = '/api/auth/login';
  static const logout = '/api/auth/logout';
  static const dashboard = '/api/dashboard';
  static const logs = '/api/logs';
  static const logsSummary = '/api/logs/summary';
  static const vehicleLogs = '/api/vehicle-logs';
  static const eeMechLogs = '/api/ee-mech-logs';
  static const tcmLogs = '/api/tcm-logs';
  static const optoLogs = '/api/opto-logs';
  static const nscLogs = '/api/nsc-logs';
  static const smallArmsLogs = '/api/small-arms-logs';
  static const gunLogs = '/api/gun-logs';
  static const missionReliability = '/api/mission-reliability';
  static const maintenanceAnalysis = '/api/maintenance-analysis';
  static const maintenanceAnalysisDownload = '/api/maintenance-analysis/download';
  static const vintageAnalysis = '/api/vintage-analysis';
  static const vintageAnalysisDownload = '/api/vintage-analysis/download';
  static const faultAnalysis = '/api/fault-analysis';
  static const faultAnalysisDownload = '/api/fault-analysis/download';
  static const spareAnalysis = '/api/spare-analysis';
  static const spareAnalysisDownload = '/api/spare-analysis/download';
  static const missionReliabilityDownload = '/api/mission-reliability/download';
  static const equipmentSearch = '/api/equipment/search';
  static const profile = '/api/profile';
  static const profileSettings = '/api/profile/settings';
  static const profileChangePassword = '/api/profile/change-password';

  static String logById(int id) => '/api/logs/$id';
  static String vehicleLogById(int id) => '/api/vehicle-logs/$id';
  static String eeMechLogById(int id) => '/api/ee-mech-logs/$id';
  static String tcmLogById(int id) => '/api/tcm-logs/$id';
  static String optoLogById(int id) => '/api/opto-logs/$id';
  static String nscLogById(int id) => '/api/nsc-logs/$id';
  static String smallArmsLogById(int id) => '/api/small-arms-logs/$id';
  static String gunLogById(int id) => '/api/gun-logs/$id';
  static String vehicleLogIssueVoucher(int id) =>
      '/api/vehicle-logs/$id/issue-voucher';
  static String eeMechLogIssueVoucher(int id) =>
      '/api/ee-mech-logs/$id/issue-voucher';
  static String tcmLogIssueVoucher(int id) =>
      '/api/tcm-logs/$id/issue-voucher';
  static String optoLogIssueVoucher(int id) =>
      '/api/opto-logs/$id/issue-voucher';
  static String nscLogIssueVoucher(int id) =>
      '/api/nsc-logs/$id/issue-voucher';
  static String smallArmsLogIssueVoucher(int id) =>
      '/api/small-arms-logs/$id/issue-voucher';
  static String gunLogIssueVoucher(int id) =>
      '/api/gun-logs/$id/issue-voucher';
}
