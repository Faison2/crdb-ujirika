// To parse this JSON data, do
//
//     final welcome = welcomeFromJson(jsonString);

import 'dart:convert';

Post postFromJson(String str) {
    final jsonData = json.decode(str);
    return Post.fromJson(jsonData);
}

String postToJson(Post data) {
    final dyn = data.toJson();
    return json.encode(dyn);
}
class Post {
    Post({
      required this.shareholderNumber,
      required this.regAction,
    });

    String shareholderNumber;
    String regAction;

    factory Post.fromJson(Map<String, dynamic> json) => Post(
        shareholderNumber: json["ShareholderNumber"],
        regAction: json["RegAction"],
    );

    Map<String, dynamic> toJson() => {
        "ShareholderNumber": shareholderNumber,
        "RegAction": regAction,
    };
}