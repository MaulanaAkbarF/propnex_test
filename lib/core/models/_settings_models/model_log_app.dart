class LogAppModel {
  final int? id;
  final DateTime logDate;
  final String level;
  final int? statusCode;
  final String title;
  final String? subtitle;
  final String? description;
  final String logs;

  LogAppModel({
    this.id,
    required this.logDate,
    required this.level,
    this.statusCode,
    required this.title,
    this.subtitle,
    this.description,
    required this.logs,
  });

  /// Konversi dari Map (biasanya dari database) ke object
  factory LogAppModel.fromMap(Map<String, dynamic> map) {
    return LogAppModel(
      id: map['id'] as int?,
      logDate: DateTime.parse(map['logDate'] as String),
      level: map['level'] as String,
      statusCode: map['statusCode'] as int?,
      title: map['title'] as String,
      subtitle: map['subtitle'] as String?,
      description: map['description'] as String?,
      logs: map['logs'] as String,
    );
  }

  /// Konversi ke Map untuk insert ke database
  /// Parameter excludeId untuk mengontrol apakah id dimasukkan atau tidak
  Map<String, dynamic> toMap({bool excludeId = false}) {
    return {
      if (!excludeId && id != null) 'id': id,
      'logDate': logDate.toIso8601String(),
      'level': level,
      'statusCode': statusCode,
      'title': title,
      'subtitle': subtitle,
      'description': description,
      'logs': logs,
    };
  }

  /// Method khusus untuk insert (tanpa id)
  Map<String, dynamic> toMapForInsert() {
    return {
      'logDate': logDate.toIso8601String(),
      'level': level,
      'statusCode': statusCode,
      'title': title,
      'subtitle': subtitle,
      'description': description,
      'logs': logs,
    };
  }

  /// Method untuk update (dengan id)
  Map<String, dynamic> toMapForUpdate() {
    return {
      'id': id,
      'logDate': logDate.toIso8601String(),
      'level': level,
      'statusCode': statusCode,
      'title': title,
      'subtitle': subtitle,
      'description': description,
      'logs': logs,
    };
  }
}