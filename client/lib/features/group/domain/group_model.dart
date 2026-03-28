class GroupModel {
  final int? id;
  final String name;
  final String inviteCode;
  final int? memberCount;
  final String? creatorNickname;

  GroupModel({
    this.id,
    required this.name,
    required this.inviteCode,
    this.memberCount,
    this.creatorNickname,
  });

  factory GroupModel.fromJson(Map<String, dynamic> json) {
    return GroupModel(
      id: json['id'] as int?,
      name: json['name'] as String,
      inviteCode: json['inviteCode'] as String,
      memberCount: json['memberCount'] as int?,
      creatorNickname: json['creatorNickname'] as String?,
    );
  }
}
