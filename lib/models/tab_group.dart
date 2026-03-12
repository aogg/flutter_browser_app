import 'package:flutter/material.dart';

class TabGroup {
  final String id;
  String name;
  Color color;
  bool isCollapsed;
  final List<String> tabIds;

  TabGroup({
    required this.id,
    required this.name,
    required this.color,
    this.isCollapsed = false,
    List<String>? tabIds,
  }) : tabIds = tabIds ?? [];

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'color': color.value,
      'isCollapsed': isCollapsed,
      'tabIds': tabIds,
    };
  }

  static TabGroup? fromMap(Map<String, dynamic>? map) {
    if (map == null) return null;
    return TabGroup(
      id: map['id'],
      name: map['name'],
      color: Color(map['color']),
      isCollapsed: map['isCollapsed'] ?? false,
      tabIds: List<String>.from(map['tabIds'] ?? []),
    );
  }
}
