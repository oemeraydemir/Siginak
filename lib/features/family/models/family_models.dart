class MeetingPoint {
  final String id;
  final String name;
  final String description;
  final String address;
  final double? latitude;
  final double? longitude;
  final bool isPrimary;

  const MeetingPoint({
    required this.id,
    required this.name,
    required this.description,
    required this.address,
    this.latitude,
    this.longitude,
    required this.isPrimary,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'isPrimary': isPrimary,
      };

  factory MeetingPoint.fromJson(Map<String, dynamic> j) => MeetingPoint(
        id: j['id'] as String,
        name: j['name'] as String,
        description: j['description'] as String,
        address: j['address'] as String,
        latitude: j['latitude'] as double?,
        longitude: j['longitude'] as double?,
        isPrimary: j['isPrimary'] as bool,
      );
}

class FamilyMember {
  final String id;
  final String name;
  final String relation;
  final String phone;
  final String phone2;
  final String bloodType;
  final String medicalNotes;
  final String photo; // emoji avatar

  const FamilyMember({
    required this.id,
    required this.name,
    required this.relation,
    required this.phone,
    required this.phone2,
    required this.bloodType,
    required this.medicalNotes,
    required this.photo,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'relation': relation,
        'phone': phone,
        'phone2': phone2,
        'bloodType': bloodType,
        'medicalNotes': medicalNotes,
        'photo': photo,
      };

  factory FamilyMember.fromJson(Map<String, dynamic> j) => FamilyMember(
        id: j['id'] as String,
        name: j['name'] as String,
        relation: j['relation'] as String,
        phone: j['phone'] as String,
        phone2: j['phone2'] as String,
        bloodType: j['bloodType'] as String,
        medicalNotes: j['medicalNotes'] as String,
        photo: j['photo'] as String,
      );
}

class EmergencyPlan {
  final String meetingMessage;
  final String outOfCityContact;
  final String outOfCityPhone;
  final List<String> customRules;

  const EmergencyPlan({
    required this.meetingMessage,
    required this.outOfCityContact,
    required this.outOfCityPhone,
    required this.customRules,
  });

  Map<String, dynamic> toJson() => {
        'meetingMessage': meetingMessage,
        'outOfCityContact': outOfCityContact,
        'outOfCityPhone': outOfCityPhone,
        'customRules': customRules,
      };

  factory EmergencyPlan.fromJson(Map<String, dynamic> j) => EmergencyPlan(
        meetingMessage: j['meetingMessage'] as String,
        outOfCityContact: j['outOfCityContact'] as String,
        outOfCityPhone: j['outOfCityPhone'] as String,
        customRules: List<String>.from(j['customRules'] as List),
      );
}
