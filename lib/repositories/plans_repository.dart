import 'package:myapp/models/plan.dart';

/// Contract for Plans API
abstract class IPlansRepository {
  /// POST /plans -> returns Plan (requires Bearer token)
  Future<Plan> createPlan(
    String token, {
    required String eventId,
    required List<String> invitedContacts,
  });

  /// GET /plans/me -> returns Plan[] (requires Bearer token)
  Future<List<Plan>> getMyPlans(String token);
}
