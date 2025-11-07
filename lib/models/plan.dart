class Plan {
  final String id;
  final String eventId;
  final String createdBy;
  final int invitedFriends;
  final String status; // 'active' | 'cancelled'
  final List<String>? invitedContacts;

  const Plan({
    required this.id,
    required this.eventId,
    required this.createdBy,
    required this.invitedFriends,
    required this.status,
    this.invitedContacts,
  });
}
