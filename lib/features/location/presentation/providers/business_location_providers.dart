import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:talbytk/core/network/network_providers.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/datasources/remote/business_location_remote_datasource.dart';
import '../../data/repositories/business_location_repository_impl.dart';
import '../../domain/repositories/business_location_repository.dart';

final businessLocationRemoteDataSourceProvider =
    Provider<BusinessLocationRemoteDataSource>(
      (ref) => BusinessLocationRemoteDataSourceImpl(
        ref.watch(generatedApiClientProvider),
      ),
    );

final businessLocationRepositoryProvider = Provider<BusinessLocationRepository>(
  (ref) => BusinessLocationRepositoryImpl(
    ref.watch(businessLocationRemoteDataSourceProvider),
  ),
);

/// Opens an external maps URL (free Google Maps directions/search link).
final openExternalMapUrlProvider = Provider<Future<bool> Function(Uri uri)>(
  (ref) => (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

/// Shares formatted location text (WhatsApp / any app).
final shareLocationTextProvider = Provider<Future<void> Function(String text)>(
  (ref) => (text) async {
    await SharePlus.instance.share(ShareParams(text: text));
  },
);
