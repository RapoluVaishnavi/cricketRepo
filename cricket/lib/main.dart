import 'package:cricket/model/teams.dart';
import 'package:cricket/services/http_service.dart';
import 'package:flutter/material.dart';

import 'model/match_update.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Live Cricket',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyLiveCricket(),
    );
  }
}

class MyLiveCricket extends StatefulWidget {
  const MyLiveCricket({super.key, });


  @override
  State<MyLiveCricket> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyLiveCricket> {
  TeamsDTO? selectedTeam1;
  TeamsDTO? selectedTeam2;

  HttpService _httpService = HttpService();
  List<TeamsDTO> teamDetails = [];

  bool isMatchStarted = false;
  bool matchCompleted = false;

  List<MatchUpdate> commentary = [];

  @override
  void initState() {
    super.initState();
    _getMatchTeamsDetails();
  }

  Future<void> _getMatchTeamsDetails() async {
    teamDetails = await _httpService.getTeamsDetails();
    setState(() {});
  }

  // Continuous polling for next ball
  Future<void> _startMatchUpdates(int? team1Id, int? team2Id) async {
    while (!matchCompleted) {
      final update = await _httpService.fetchNextBall(team1Id ?? 0, team2Id ?? 0);

      if (update != null) {
        setState(() {
          commentary.insert(0, update); // latest on top
        });

        if (update.playersMessage.contains("Match Completed")) {
          setState(() {
            selectedTeam1 =null;
            selectedTeam2 =null;

            matchCompleted = true;
            isMatchStarted = false;
            commentary.clear();
          });
          break;
        }
      }

      await Future.delayed(const Duration(seconds: 2));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.green[700],
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Live Cricket",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22,color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildDropdownCard(
              title: "Select Group 1 Team",
              value: selectedTeam1,
              onChanged: (val) => setState(() => selectedTeam1 = val),
            ),
            const SizedBox(height: 16),
            _buildDropdownCard(
              title: "Select Group 2 Team",
              value: selectedTeam2,
              onChanged: (val) => setState(() => selectedTeam2 = val),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  // Change background color dynamically
                  backgroundColor: (selectedTeam1 != null &&
                      selectedTeam2 != null &&
                      !isMatchStarted)
                      ? null // default gradient will be used via Ink
                      : Colors.grey, // disabled color
                ),
                onPressed: (selectedTeam1 != null &&
                    selectedTeam2 != null &&
                    !isMatchStarted) //  disable after match starts
                    ? () async {
                  await _httpService.startMatchApi(
                      selectedTeam1!.id, selectedTeam2!.id);

                  setState(() {

                    isMatchStarted = true;
                    commentary.clear();
                    matchCompleted = false;
                  });

                  _startMatchUpdates(selectedTeam1!.id, selectedTeam2!.id);
                }
                    : null,
                child: Ink(
                  decoration: (selectedTeam1 != null &&
                      selectedTeam2 != null && (selectedTeam1 != selectedTeam2) &&
                      !isMatchStarted)
                      ? BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Colors.green, Colors.teal]),
                    borderRadius: BorderRadius.circular(12),
                  )
                      : BoxDecoration(
                    color: Colors.grey,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Text(
                      "Start Match",
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Commentary Section
            if (isMatchStarted)
              _buildCommentaryList()
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.light_mode_rounded,color: Colors.amber,),
                  SizedBox(width: 5,),
                  const Text(
                    "Select teams and start the match",
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownCard({
    required String title,
    required TeamsDTO? value,
    required Function(TeamsDTO?) onChanged,
  }) {
    return Card(
      elevation: 4,
      shadowColor: Colors.green.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: DropdownButtonFormField<TeamsDTO>(
          decoration: InputDecoration(labelText: title, border: InputBorder.none),
          value: value,
          items: teamDetails.map((team) {
            return DropdownMenuItem(
              value: team,
              child: Text(
                team.teamCountry ?? "",
                style: const TextStyle(fontSize: 16),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
  Widget _buildCommentaryList() {
    return SizedBox(
      height: 600,
      child: ListView.builder(
        itemCount: commentary.length,
        itemBuilder: (context, index) {
          final update = commentary[index];
          return _buildCommentaryCard(update);
        },
      ),
    );
  }
  Widget _buildCommentaryCard(MatchUpdate update) {
    Color bgColor = update.inning == 1 ? Colors.grey.shade200 : Colors.grey.shade400;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(1, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Inning Header
          Container(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            decoration: BoxDecoration(
              color: update.inning == 1 ? Colors.green[300] : Colors.blue[300],
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              "Innings ${update.inning}",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Score Details
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _scoreDetail("Team 1", update.team1Score, update.team1TotalBalls,
                  update.team1NoOf4s, update.team1NoOf6s),
              _scoreDetail("Team 2", update.team2Score, update.team2TotalBalls,
                  update.team2NoOf4s, update.team2NoOf6s),
            ],
          ),
          const SizedBox(height: 8),

          // Commentary Text
          Text(
            update.playersMessage,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
        ],
      ),
    );
  }

// Helper for score details
  Widget _scoreDetail(String teamName, int score, int balls, int fours, int sixes) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "$teamName: $score",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        Row(
          children: [
            Text("4s: $fours  ", style: const TextStyle(fontSize: 12)),
            Text("6s: $sixes", style: const TextStyle(fontSize: 12)),
          ],
        ),
      ],
    );
  }

}
