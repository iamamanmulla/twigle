import 'package:flutter/material.dart';

class GroupModel {
  final String id;
  final String title;
  final String emoji;
  final Color bgColor;
  final int memberCount;
  final int onlineCount;
  final String description;

  const GroupModel({
    required this.id,
    required this.title,
    required this.emoji,
    required this.bgColor,
    required this.memberCount,
    required this.onlineCount,
    required this.description,
  });

  // Factory to create from Firestore document (placeholder for future real data)
  factory GroupModel.fromMap(Map<String, dynamic> map, String id) {
    return GroupModel(
      id: id,
      title: map['name'] ?? 'Unknown Group',
      emoji: map['emoji'] ?? '💬',
      bgColor: Color(map['bgColor'] ?? 0xFFEEEEEE),
      memberCount: map['memberCount'] ?? 0,
      onlineCount: map['onlineCount'] ?? 0,
      description: map['description'] ?? '',
    );
  }
}
