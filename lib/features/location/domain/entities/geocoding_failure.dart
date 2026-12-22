enum GeocodingFailureKind { busy, unavailable, network, unknown }

final class GeocodingException implements Exception {
  const GeocodingException({
    required this.message,
    required this.kind,
    this.statusCode,
  });

  final String message;
  final GeocodingFailureKind kind;
  final int? statusCode;

  bool get canRetry =>
      kind == GeocodingFailureKind.busy ||
      kind == GeocodingFailureKind.unavailable ||
      kind == GeocodingFailureKind.network;

  @override
  String toString() => message;
}
