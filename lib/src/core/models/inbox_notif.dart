import 'dart:convert';

enum NotifType { meal, health, tip, plan }

class InAppNotif {
  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  bool isRead;
  final NotifType type;
  final String? route;

  InAppNotif({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.isRead = false,
    required this.type,
    this.route,
  });

  Map<String, dynamic> toJson() => {
    'id':        id,
    'title':     title,
    'body':      body,
    'createdAt': createdAt.toIso8601String(),
    'isRead':    isRead,
    'type':      type.name,
    'route':     route,
  };

  factory InAppNotif.fromJson(Map<String, dynamic> j) => InAppNotif(
    id:        j['id'] as String,
    title:     j['title'] as String,
    body:      j['body'] as String,
    createdAt: DateTime.parse(j['createdAt'] as String),
    isRead:    j['isRead'] as bool? ?? false,
    type:      NotifType.values.firstWhere(
                 (e) => e.name == j['type'],
                 orElse: () => NotifType.tip,
               ),
    route:     j['route'] as String?,
  );

  static String encodeList(List<InAppNotif> list) =>
      jsonEncode(list.map((n) => n.toJson()).toList());

  static List<InAppNotif> decodeList(String raw) {
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => InAppNotif.fromJson(e as Map<String, dynamic>)).toList();
  }
}
