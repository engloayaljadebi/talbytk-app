final class BusinessCreationValidationException implements Exception {
  const BusinessCreationValidationException(this.fieldErrors);

  final Map<String, String> fieldErrors;

  @override
  String toString() =>
      'BusinessCreationValidationException(${fieldErrors.keys.join(', ')})';
}
