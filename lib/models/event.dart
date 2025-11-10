class Event {
  final String id;
  final String title;
  final DateTime date;
  final String location;
  final String description;
  final String imageUrl;
  final String? category;
  final String? ticketUrl;

  Event({
    required this.id,
    required this.title,
    required this.date,
    required this.location,
    required this.description,
    required this.imageUrl,
    this.category,
    this.ticketUrl,
  });
}