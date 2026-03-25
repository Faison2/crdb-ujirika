class CandidateModel {
  String? resNo;
  String? iD;
  String? nomineeName;
  String? orderNumber;
  String? resExistingVote;

  CandidateModel(
      {this.resNo,
      this.iD,
      this.nomineeName,
      this.orderNumber,
      this.resExistingVote});

  CandidateModel.fromJson(Map<String, dynamic> json) {
    resNo = json['resNo'];
    iD = json['ID'];
    nomineeName = json['NomineeName'];
    orderNumber = json['OrderNumber'];
    resExistingVote = json['resExistingVote'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['resNo'] = resNo;
    data['ID'] = iD;
    data['NomineeName'] = nomineeName;
    data['OrderNumber'] = orderNumber;
    data['resExistingVote'] = resExistingVote;
    return data;
  }

  @override
  String toString() {
    return 'CandidateModel{resNo: $resNo, iD: $iD, nomineeName: $nomineeName, orderNumber: $orderNumber, resExistingVote: $resExistingVote}';
  }
}
