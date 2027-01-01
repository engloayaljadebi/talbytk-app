import 'package:flutter/foundation.dart';

import '../../domain/entities/business_creation_validation_exception.dart';
import '../../domain/entities/business_entity.dart';
import '../../domain/entities/create_business_params.dart';
import '../../domain/usecases/business_usecase.dart';
import '../state/business_state.dart';

final class BusinessController extends ChangeNotifier {
  BusinessController(this._useCase);

  final BusinessUseCase _useCase;

  BusinessState state = const BusinessState.initial();

  bool _disposed = false;
  bool _creationInFlight = false;

  Future<void> loadBusinesses() async {
    if (state.isLoading) {
      return;
    }

    _setState(const BusinessState.loading());

    try {
      final businesses = await _useCase.getAccessibleBusinesses();

      if (_disposed) {
        return;
      }

      _setState(BusinessState.loaded(businesses));
    } catch (error, stackTrace) {
      debugPrint('Business loading failed: $error\n$stackTrace');

      _setState(
        const BusinessState.failure(
          'تعذر تحميل الأنشطة التجارية. حاول مرة أخرى.',
        ),
      );
    }
  }

  /// Creates a new business while preventing duplicate submissions on double-tap or retry.
  Future<BusinessEntity?> createBusiness(CreateBusinessParams params) async {
    if (_creationInFlight || state.isCreating) {
      return null;
    }

    _creationInFlight = true;
    _setState(
      state.copyWithCreation(
        isCreating: true,
        clearCreationErrorMessage: true,
        clearCreationFieldErrors: true,
      ),
    );

    try {
      final created = await _useCase.createBusiness(params);

      if (_disposed) {
        return created;
      }

      final updated = <BusinessEntity>[
        ...state.businesses.where((b) => b.id != created.id),
        created,
      ];

      _setState(
        BusinessState.loaded(
          updated,
          isCreating: false,
          creationErrorMessage: null,
          creationFieldErrors: const <String, String>{},
        ),
      );

      return created;
    } on BusinessCreationValidationException catch (error) {
      _setState(
        state.copyWithCreation(
          isCreating: false,
          creationFieldErrors: error.fieldErrors,
          creationErrorMessage:
              'يرجى مراجعة بيانات النشاط وتصحيح الحقول التي تحتوي على أخطاء.',
        ),
      );
      return null;
    } catch (error, stackTrace) {
      debugPrint('Business creation failed: $error\n$stackTrace');

      _setState(
        state.copyWithCreation(
          isCreating: false,
          clearCreationFieldErrors: true,
          creationErrorMessage:
              'تعذر إنشاء النشاط التجاري. تحقق من الاتصال وحاول مرة أخرى.',
        ),
      );
      return null;
    } finally {
      _creationInFlight = false;
    }
  }

  void replaceBusiness(BusinessEntity business) {
    final businesses = state.businesses;

    if (businesses.isEmpty) {
      return;
    }

    var found = false;

    final updated = businesses
        .map((current) {
          if (current.id != business.id) {
            return current;
          }

          found = true;
          return business;
        })
        .toList(growable: false);

    if (!found) {
      return;
    }

    _setState(BusinessState.loaded(updated));
  }

  void _setState(BusinessState value) {
    if (_disposed) {
      return;
    }

    state = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
