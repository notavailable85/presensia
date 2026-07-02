class DeviceTokenModel {
  final int userId;
  final String playerId;

  DeviceTokenModel({
    required this.userId,
    required this.playerId,
  });

  factory DeviceTokenModel.fromJson(Map<String, dynamic> json) {
    return DeviceTokenModel(
      userId: json['user_id'],
      playerId: json['player_id'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'player_id': playerId,
    };
  }
}
