class MatchUpdate {
  final int team1Score;
  final int team2Score;
  final int team1TotalBalls;
  final int team2TotalBalls;
  final int team1NoOf6s;
  final int team1NoOf4s;
  final int team2NoOf6s;
  final int team2NoOf4s;
  final String playersMessage;
  final int inning; // 1 or 2

  // ✅ New fields for ball-by-ball
  final int ballNumber;       // absolute ball count
  final String overNotation;  // e.g. "0.1", "1.2"
  final int runs;             // runs scored in this ball
  final bool isWicket;        // true if wicket fell
  MatchUpdate({
    required this.team1Score,
    required this.team2Score,
    required this.team1TotalBalls,
    required this.team2TotalBalls,
    required this.team1NoOf6s,
    required this.team1NoOf4s,
    required this.team2NoOf6s,
    required this.team2NoOf4s,
    required this.playersMessage,
    required this.inning,
    required this.ballNumber,
    required this.overNotation,
    required this.runs,
    required this.isWicket,
  });

  factory MatchUpdate.fromJson(Map<String, dynamic> json, int inning) {
    // ✅ Ball number calculation
    num ballsPlayed = 120 - (json["team1TotalNoofBalls"] ?? 120);
    num ballNumber = ballsPlayed + 1; // start from 1

    int over = (ballNumber - 1) ~/ 6;
    num ballInOver = (ballNumber - 1) % 6 + 1;
    String overNotation = "$over.$ballInOver";

    // ✅ Extract runs/wickets from message
    String msg = json["playersMesage"] ?? "";
    bool isWicket = msg.toLowerCase().contains("out");
    int runs = 0;
    if (msg.contains("Scored")) {
      runs = int.tryParse(
        msg.replaceAll(RegExp(r'[^0-9]'), ''), // only digits
      ) ?? 0;
    }

    return MatchUpdate(
      team1Score: json["team1Score"] ?? 0,
      team2Score: json["team2Score"] ?? 0,
      team1TotalBalls: json["team1TotalNoofBalls"] ?? 0,
      team2TotalBalls: json["team2TotalNoofBalls"] ?? 0,
      team1NoOf6s: json["team1NoOf6s"] ?? 0,
      team1NoOf4s: json["team1NoOf4s"] ?? 0,
      team2NoOf6s: json["team2NoOf6s"] ?? 0,
      team2NoOf4s: json["team2NoOf4s"] ?? 0,
      playersMessage: msg,
      inning: inning,
      ballNumber: ballNumber.toInt(),
      overNotation: overNotation,
      runs: runs,
      isWicket: isWicket,
    );
  }
}
