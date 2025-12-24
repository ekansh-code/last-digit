import 'package:get/get.dart';
import '../models/match_model.dart';
import '../services/firestore_service.dart';
import '../utils/snackbar_helper.dart';

/// Match Controller
/// Manages match data and operations
class MatchController extends GetxController {
  final FirestoreService _firestoreService = Get.find<FirestoreService>();

  // Observable state
  RxList<MatchModel> matches = <MatchModel>[].obs;
  Rx<MatchModel?> selectedMatch = Rx<MatchModel?>(null);
  Rx<bool> isLoading = false.obs;
  
  // Match name cache: matchId -> matchName
  final RxMap<String, String> matchNameCache = <String, String>{}.obs;

  @override
  void onInit() {
    super.onInit();
    loadMatches();
  }

  /// Load all matches
  void loadMatches() {
    try {
      _firestoreService.getAllMatches().listen((matchesList) {
        matches.value = matchesList;
        // Update cache
        for (final match in matchesList) {
          final matchName = match.matchName.isNotEmpty
              ? match.matchName
              : '${match.team1} vs ${match.team2}';
          matchNameCache[match.id] = matchName;
        }
      });
    } catch (e) {
      SnackbarHelper.showError(message: 'Failed to load matches');
    }
  }

  /// Get match name by ID (from cache)
  String? getMatchNameById(String matchId) {
    return matchNameCache[matchId];
  }

  /// Get matches by status
  List<MatchModel> getMatchesByStatus(String status) {
    return matches.where((match) => match.status == status).toList();
  }

  /// Select a match
  void selectMatch(MatchModel match) {
    selectedMatch.value = match;
  }

  /// Get match by ID
  MatchModel? getMatchById(String matchId) {
    try {
      return matches.firstWhere((match) => match.id == matchId);
    } catch (e) {
      return null;
    }
  }
}

