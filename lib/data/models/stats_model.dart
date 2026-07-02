class StatsModel {
  final int totalAbsen;
  final int totalMasuk;
  final int totalIzin;
  final bool sudahAbsenHariIni;

  StatsModel({
    required this.totalAbsen,
    required this.totalMasuk,
    required this.totalIzin,
    required this.sudahAbsenHariIni,
  });

  factory StatsModel.fromJson(Map<String, dynamic> json) {
    return StatsModel(
      totalAbsen: json['total_absen'] ?? 0,
      totalMasuk: json['total_masuk'] ?? 0,
      totalIzin: json['total_izin'] ?? 0,
      sudahAbsenHariIni: json['sudah_absen_hari_ini'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_absen': totalAbsen,
      'total_masuk': totalMasuk,
      'total_izin': totalIzin,
      'sudah_absen_hari_ini': sudahAbsenHariIni,
    };
  }
}
