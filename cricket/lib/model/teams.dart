import 'package:http/http.dart' as http;

class TeamsDTO {
  final int? id;
  final String? teamCountry;

  TeamsDTO({
    this.id,
    this.teamCountry,
  });

  factory TeamsDTO.fromJson(Map<String, dynamic> json) {
    return TeamsDTO(
      id: json['id'],
      teamCountry: json['teamCountry'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'teamCountry': teamCountry,
    };
  }
}
