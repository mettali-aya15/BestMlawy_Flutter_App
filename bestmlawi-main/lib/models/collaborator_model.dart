class Collaborator {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String address;
  final CollaboratorRole role;
  final String? salesPointId; // SalesPoint ID
  final String? transportType;
  final bool isOnline;
  final DateTime? lastLocationUpdate;
  final double? currentLatitude;
  final double? currentLongitude;
  final int assignedOrdersCount;
  final bool isActive;
  final DateTime joinDate;

  Collaborator({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.role,
    this.salesPointId,
    this.transportType,
    this.isOnline = false,
    this.lastLocationUpdate,
    this.currentLatitude,
    this.currentLongitude,
    this.assignedOrdersCount = 0,
    this.isActive = true,
    required this.joinDate,
  });
}

enum CollaboratorRole {
  collaborator,  // Préparateur
  coordinator,   // Coordinateur
  deliver,       // Livreur
  manager        // Gérant
}

class CollaboratorLocation {
  final String collaboratorId;
  final double latitude;
  final double longitude;
  final DateTime timestamp;

  CollaboratorLocation({
    required this.collaboratorId,
    required this.latitude,
    required this.longitude,
    required this.timestamp,
  });
}