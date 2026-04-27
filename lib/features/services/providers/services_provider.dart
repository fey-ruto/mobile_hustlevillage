import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/service_model.dart';
import '../../../services/firestore_service.dart';
import '../../auth/providers/auth_provider.dart';

final firestoreServiceProvider = Provider<FirestoreService>(
  (ref) => FirestoreService(),
);

// All services stream — re-evaluates when auth state changes so a cached
// permission-denied error from app startup is replaced once auth is ready.
final servicesStreamProvider = StreamProvider<List<ServiceModel>>((ref) {
  ref.watch(authStateProvider);
  return ref.watch(firestoreServiceProvider).streamServices();
});

// Services by category
final servicesByCategoryProvider =
    StreamProvider.family<List<ServiceModel>, String>((ref, category) {
  ref.watch(authStateProvider);
  return ref.watch(firestoreServiceProvider).streamServices(
        category: category == 'All' ? null : category,
      );
});

// Single service
final singleServiceProvider =
    FutureProvider.family<ServiceModel?, String>((ref, serviceId) {
  return ref.watch(firestoreServiceProvider).getService(serviceId);
});

// Services by seller
final sellerServicesProvider =
    StreamProvider.family<List<ServiceModel>, String>((ref, sellerId) {
  return ref.watch(firestoreServiceProvider).streamSellerServices(sellerId);
});