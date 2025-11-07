import 'package:flutter/foundation.dart';

@immutable
class AppUser {
  final String uid;
  final String email;
  final String name;
  final DateTime? birthday;
  final DateTime createdAt;
  final String? username;
  final String? location;
  final List<String> friends;
  final List<String> attendingEvents;
  final List<String> savedEvents;

  const AppUser({
    required this.uid,
    required this.email,
    required this.name,
    required this.createdAt,
    this.birthday,
    this.username,
    this.location,
    this.friends = const [],
    this.attendingEvents = const [],
    this.savedEvents = const [],
  });

  AppUser copyWith({
    String? name,
    DateTime? birthday,
    String? username,
    String? location,
    List<String>? friends,
    List<String>? attendingEvents,
    List<String>? savedEvents,
  }) => AppUser(
        uid: uid,
        email: email,
        name: name ?? this.name,
        birthday: birthday ?? this.birthday,
        createdAt: createdAt,
        username: username ?? this.username,
        location: location ?? this.location,
        friends: friends ?? this.friends,
        attendingEvents: attendingEvents ?? this.attendingEvents,
        savedEvents: savedEvents ?? this.savedEvents,
      );
}
