/// A staff member registered on the Staff Management screen, picked when a
/// cup's DUMP reason is recorded.
class Staff {
  const Staff({required this.id, required this.name});

  /// Stable id, kept when the name is edited.
  final String id;
  final String name;

  factory Staff.fromJson(Map<String, dynamic> json) => Staff(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
      );

  Map<String, dynamic> toJson() => <String, dynamic>{'id': id, 'name': name};

  @override
  bool operator ==(Object other) =>
      other is Staff && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}
