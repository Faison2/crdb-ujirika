import 'dart:convert';

import 'package:egm/constants/constants.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;


class NextPage extends StatelessWidget {
  String theVotersCode = "";
  String respRef = "";
  String responseMessage = "";
  //This is Handling data from the backend passing it to the frontend
  //

  String agmId = "";
  String company = "";
  String meetingInfo = "";
  // String CDSNo = "";
  // String Name = "";
  // String resType = "";

  // String Shares = "";
  // String RegStatus = "";

  NextPage({
    Key? key,
    required this.responseMessage,
    required this.respRef,
  }) : super(key: key);

  String urlAllDetails = '${api}Home/getVoteDetails';

  handleVote(String voteCode) async {
    debugPrint("Vote Code is $voteCode");
    Map data = {"VoteCode": "voteCode"};

    var body = json.encode(data);
    final response = await http.post(
      Uri.parse(urlAllDetails),
      body: {"VoteCode": respRef},
    );
    final responseJson = json.decode(response.body);
    // ignore: avoid_print
    meetingInfo = responseJson[0]["MeetingInfo"].toString();

    // ignore: avoid_print
    debugPrint(responseJson);
    debugPrint("response Json");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Shareholders Details"),
      ),
      body: Column(
        children: [
          const SizedBox(
            height: 25,
          ),
          // Text("You have successfully Registered! $responseMessage"),
          Text(
            'You have successfully Registered! $responseMessage',
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(
            'Vote Code: $respRef',
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          TextField(
            //controller: controller,
            decoration: InputDecoration(
              labelText: "Enter CDS Number",
              border:
              OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
            ),
          ),
          ElevatedButton(
              onPressed: () {
                handleVote(theVotersCode);
              },
              child: const Text("Vote")),
          Text(
            meetingInfo == "" ? "CDS no: " : "CDS no: $meetingInfo",
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const Text(
            'Name:',
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const Text(
            ' Shares:',
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const Text(
            ' Status:',
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          const SizedBox(
            height: 20,
          ),
        ],
      ),
    );
  }
}