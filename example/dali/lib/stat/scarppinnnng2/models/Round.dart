class Round {
  final String id;
  final String name;
  final String? startDate;
  final String? endDate;
    final bool isCurrent;


  final String stageId;

  Round({
    required this.id,
    required this.name,
     this.isCurrent=false,
    this.startDate,
    this.endDate,
    required this.stageId
  });

  factory Round.fromJson(Map<String, dynamic> json,{bool isCurrent = false}) {
    return Round(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      startDate: json['start_date'],
      endDate: json['end_date'],
            stageId: json['stage_id'],
                  isCurrent: isCurrent,


    );
  }
}
