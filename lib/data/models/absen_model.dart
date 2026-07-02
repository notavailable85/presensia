class AbsenModel {
  final int id;
  final String? attendanceDate;
  final String? checkInTime;
  final double? checkInLat;
  final double? checkInLng;
  final String? checkInLocation;
  final String? checkInAddress;
  final String? checkOutTime;
  final double? checkOutLat;
  final double? checkOutLng;
  final String? checkOutLocation;
  final String? checkOutAddress;
  final String? status;
  final String? alasanIzin;
  final String? createdAt;
  final String? updatedAt;

  AbsenModel({
    required this.id,
    this.attendanceDate,
    this.checkInTime,
    this.checkInLat,
    this.checkInLng,
    this.checkInLocation,
    this.checkInAddress,
    this.checkOutTime,
    this.checkOutLat,
    this.checkOutLng,
    this.checkOutLocation,
    this.checkOutAddress,
    this.status,
    this.alasanIzin,
    this.createdAt,
    this.updatedAt,
  });

  factory AbsenModel.fromJson(Map<String, dynamic> json) {
    return AbsenModel(
      id: json['id'],
      attendanceDate: json['attendance_date'],
      checkInTime: json['check_in_time'] ?? json['check_in'],
      checkInLat: json['check_in_lat'] != null ? double.tryParse(json['check_in_lat'].toString()) : null,
      checkInLng: json['check_in_lng'] != null ? double.tryParse(json['check_in_lng'].toString()) : null,
      checkInLocation: json['check_in_location'],
      checkInAddress: json['check_in_address'],
      checkOutTime: json['check_out_time'] ?? json['check_out'],
      checkOutLat: json['check_out_lat'] != null ? double.tryParse(json['check_out_lat'].toString()) : null,
      checkOutLng: json['check_out_lng'] != null ? double.tryParse(json['check_out_lng'].toString()) : null,
      checkOutLocation: json['check_out_location'],
      checkOutAddress: json['check_out_address'],
      status: json['status'],
      alasanIzin: json['alasan_izin'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'attendance_date': attendanceDate,
      'check_in_time': checkInTime,
      'check_in_lat': checkInLat,
      'check_in_lng': checkInLng,
      'check_in_location': checkInLocation,
      'check_in_address': checkInAddress,
      'check_out_time': checkOutTime,
      'check_out_lat': checkOutLat,
      'check_out_lng': checkOutLng,
      'check_out_location': checkOutLocation,
      'check_out_address': checkOutAddress,
      'status': status,
      'alasan_izin': alasanIzin,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
