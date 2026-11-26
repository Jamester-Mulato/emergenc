/// A contact the citizen adds to their own Saved short list. LGU-verified
/// hotlines live separately in the app; these are personal numbers only.
class EcPersonalContact {
  const EcPersonalContact({
    required this.id,
    required this.name,
    required this.phone,
    required this.relation,
  });

  final String id;
  final String name;
  final String phone;
  final String relation;

  EcPersonalContact copyWith({String? name, String? phone, String? relation}) =>
      EcPersonalContact(
        id: id,
        name: name ?? this.name,
        phone: phone ?? this.phone,
        relation: relation ?? this.relation,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'phone': phone,
    'relation': relation,
  };

  factory EcPersonalContact.fromJson(Map<String, dynamic> json) =>
      EcPersonalContact(
        id:
            json['id'] as String? ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        name: json['name'] as String? ?? 'Contact',
        phone: json['phone'] as String? ?? '',
        relation: json['relation'] as String? ?? 'Personal',
      );
}
