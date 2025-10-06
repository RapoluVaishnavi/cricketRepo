import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'dart:async';
import 'dart:core';
import 'package:path/path.dart';

import '../config/IpConfig.dart';
import '../model/match_update.dart';
import '../model/teams.dart';


class HttpService {
  var client = http.Client();
  // final IOClient client = secureClient;


  // method to getting list of vehicle plate numbers
  Future<List<TeamsDTO>> getTeamsDetails() async {
    try {
      final response = await client.get(
        Uri.parse("${IpConfig.apiAddress}/cricket/teams"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
      );
      print('teams list ::::::  ${response.body}');
      if (response.statusCode == 200) {
        List<dynamic> jsonResponse = jsonDecode(response.body);
        print(response.body);
        List<TeamsDTO> driverList = jsonResponse.map((item) =>
            TeamsDTO.fromJson(item)).toList();
        return driverList;
      } else {
        throw Exception('Failed to load getVehiclePlateNumbers');
      }
    } catch (e) {
      print('Error fetching vehicle plate numbers: $e');
      throw e;
    }
  }

  //api call to store the feedback details
    Future<void> startMatchApi(int? team1Id, int? team2Id) async {
    print('2222 $team1Id-----$team2Id');
      try {
        final response = await http.post(
          Uri.parse(
            '${IpConfig.apiAddress}/cricket/match/init?team1Id=$team1Id&team2Id=$team2Id'),
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
          },);

        if (response.statusCode == 200) {
          print(" Match started: ${response.body}");
          // You can parse the response if backend sends JSON
        } else {
          print("❌ Error: ${response.statusCode}");
        }
      } catch (e) {
        print("⚠️ Exception: $e");
      }
    }
  int currentInning = 1; // 1 = 1st innings, 2 = 2nd innings

  Future<MatchUpdate?> fetchNextBall(int team1Id, int team2Id) async {


    try {
      // final response = await http.get(url);
      final response = await client.get(
          Uri.parse('${IpConfig.apiAddress}'
              '/cricket/match/nextBall?team1Id=$team1Id&team2Id=$team2Id'));

      print('response-------${response.body}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // ✅ Determine inning from scores (optional if backend doesn't provide)
        // If Team 1 has finished all balls, switch to inning 2
        if (data["team1TotalNoofBalls"] == 120 && data["team2TotalNoofBalls"] > 0) {
          currentInning = 2;
        }else{
          currentInning = 1;
        }

        return MatchUpdate.fromJson(data, currentInning);
      } else {
        print("❌ Error: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print("⚠️ Exception: $e");
      return null;
    }
  }

  }