import '../../domain/entities/business_entity.dart';

enum BusinessLoadStatus { initial, loading, loaded, failure }

final class BusinessState {
  const BusinessState._({
    required this.status,
    required this.businesses,
    this.errorMessage,
    this.isCreating = false,
    this.creationErrorMessage,
    this.creationFieldErrors = const <String, String>{},
  });

  const BusinessState.initial()
    : this._(status: BusinessLoadStatus.initial, businesses: const []);

  const BusinessState.loading()
    : this._(status: BusinessLoadStatus.loading, businesses: const []);

  BusinessState.loaded(
    List<BusinessEntity> businesses, {
    bool isCreating = false,
    String? creationErrorMessage,
    Map<String, String> creationFieldErrors = const <String, String>{},
  }) : this._(
         status: BusinessLoadStatus.loaded,
         businesses: List<BusinessEntity>.unmodifiable(businesses),
         isCreating: isCreating,
         creationErrorMessage: creationErrorMessage,
         creationFieldErrors: Map<String, String>.unmodifiable(
           creationFieldErrors,
         ),
       );

  const BusinessState.failure(String message)
    : this._(
        status: BusinessLoadStatus.failure,
        businesses: const [],
        errorMessage: message,
      );

  final BusinessLoadStatus status;
  final List<BusinessEntity> businesses;
  final String? errorMessage;
  final bool isCreating;
  final String? creationErrorMessage;
  final Map<String, String> creationFieldErrors;

  bool get isLoading => status == BusinessLoadStatus.loading;

  bool get hasBusinesses =>
      status == BusinessLoadStatus.loaded && businesses.isNotEmpty;

  bool get hasFailure => status == BusinessLoadStatus.failure;

  BusinessState copyWithCreation({
    bool? isCreating,
    String? creationErrorMessage,
    bool clearCreationErrorMessage = false,
    Map<String, String>? creationFieldErrors,
    bool clearCreationFieldErrors = false,
  }) {
    return BusinessState._(
      status: status,
      businesses: businesses,
      errorMessage: errorMessage,
      isCreating: isCreating ?? this.isCreating,
      creationErrorMessage: clearCreationErrorMessage
          ? null
          : creationErrorMessage ?? this.creationErrorMessage,
      creationFieldErrors: clearCreationFieldErrors
          ? const <String, String>{}
          : Map<String, String>.unmodifiable(
              creationFieldErrors ?? this.creationFieldErrors,
            ),
    );
  }
}
