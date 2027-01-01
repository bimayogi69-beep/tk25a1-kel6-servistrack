class ServiceRecord {
  final String kode;
  final String perangkat;
  final String keluhan;
  final String status;
  final num perkiraanBiaya;

  const ServiceRecord({
    required this.kode,
    required this.perangkat,
    required this.keluhan,
    required this.status,
    required this.perkiraanBiaya,
  });

  factory ServiceRecord.fromMap(Map<String, dynamic> map) {
    return ServiceRecord(
      kode: map['kode'] as String,
      perangkat: map['perangkat'] as String,
      keluhan: map['keluhan'] as String,
      status: map['status'] as String,
      perkiraanBiaya: map['perkiraan_biaya'] as num,
    );
  }

  Map<String, dynamic> toInsertMap() => {
        'kode': kode,
        'perangkat': perangkat,
        'keluhan': keluhan,
        'status': status,
        'perkiraan_biaya': perkiraanBiaya,
      };
}
