class OsagoResponse {
  final String plate;
  final bool hasOsago;
  final String status;

  OsagoResponse({
    required this.plate,
    required this.hasOsago,
    required this.status,
  });

  factory OsagoResponse.fromJson(Map<String, dynamic> json) {
    return OsagoResponse(
      plate: json['plate'] ?? '',
      hasOsago: json['hasOsago'] ?? false,
      status: json['status'] ?? '',
    );
  }
}