
class ScheduleModel {
  final int? id;
  final String subject;
  final String day;
  final String startTime;
  final String endTime;
  final String room;

  ScheduleModel({
    this.id,
    required this.subject,
    required this.day,
    required this.startTime,
    required this.endTime,
    required this.room,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'subject': subject,
      'day': day,
      'startTime': startTime,
      'endTime': endTime,
      'room': room,
    };
  }

  factory ScheduleModel.fromMap(Map<String, dynamic> map) {
    return ScheduleModel(
      id: map['id'] as int?,
      subject: map['subject'] as String,
      day: map['day'] as String,
      startTime: map['startTime'] as String,
      endTime: map['endTime'] as String,
      room: map['room'] as String,
    );
  }
}
