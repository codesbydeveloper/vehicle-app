enum AlertType { maintenance, mission, system, critical }

enum AlertPriority { high, medium, low }

class AlertItem {
  const AlertItem({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.priority,
    required this.time,
    required this.isRead,
    required this.equipmentLabel,
  });

  final String id;
  final String title;
  final String message;
  final AlertType type;
  final AlertPriority priority;
  final String time;
  final bool isRead;
  final String equipmentLabel;
}
