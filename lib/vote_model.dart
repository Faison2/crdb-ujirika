// To parse this JSON data, do
//
//     final welcome = welcomeFromJson(jsonString);

import 'dart:convert';

import 'package:egm/post.dart';

Vote VoteFromJson(String str) => Vote.fromJson(json.decode(str));

String voteToJson(Post data) => json.encode(data.toJson());

class Vote {
  Vote({
    required this.voteCode,
  });

  String voteCode;

  factory Vote.fromJson(Map<String, dynamic> json) => Vote(
        voteCode: json["VoteCode"],
      );

  Map<String, dynamic> toJson() => {
        "VoteCode": voteCode,
      };
}
