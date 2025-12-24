import 'package:get/get.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';
import '../services/local_storage_service.dart';
import '../controllers/auth_controller.dart';
import '../controllers/match_controller.dart';
import '../controllers/contest_controller.dart';
import '../controllers/wallet_controller.dart';
import '../controllers/profile_controller.dart';
import '../controllers/admin_controller.dart';

/// App Bindings
/// Dependency injection setup using GetX
class AppBindings extends Bindings {
  @override
  void dependencies() {
    // Services
    Get.lazyPut<FirestoreService>(() => FirestoreService(), fenix: true);
    Get.lazyPut<AuthService>(() => AuthService(), fenix: true);
    Get.lazyPut<StorageService>(() => StorageService(), fenix: true);
    Get.lazyPut<LocalStorageService>(() => LocalStorageService(), fenix: true);

    // Controllers
    Get.lazyPut<AuthController>(() => AuthController(), fenix: true);
    Get.lazyPut<MatchController>(() => MatchController(), fenix: true);
    Get.lazyPut<ContestController>(() => ContestController(), fenix: true);
    Get.lazyPut<WalletController>(() => WalletController(), fenix: true);
    Get.lazyPut<ProfileController>(() => ProfileController(), fenix: true);
    Get.lazyPut<AdminController>(() => AdminController(), fenix: true);
  }
}

