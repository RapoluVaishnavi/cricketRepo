import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'dart:async';
import 'dart:core';
import 'package:path/path.dart';

import '../config/IpConfig.dart';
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


}