import 'dart:convert';
import 'dart:async';
import 'package:egm/constants/constants.dart';
import 'package:egm/constants/error_handling.dart';
import 'package:egm/constants/ui_constants.dart';
import 'package:egm/model/register_model.dart';
import 'package:egm/model/register_response.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:loader_overlay/loader_overlay.dart';

register(BuildContext context, RegisterModel model) async {
  String url = '${api}Home/register';
  try{
    final response = await http.post(
      Uri.parse(url),
      body: {
        "ShareholderNumber": model.shareholderNumber,
        "RegAction": "Register",
        "MobileNumber": model.mobileNumber,
        "TIN": model.tin,
        "Bank": model.bank,
        "BankAccountNumber": model.accountNumber,
      },
    ).timeout(const Duration(seconds: 10));
    var responseJson = json.decode(response.body);

    httpErrorHandler(
        response: response,
        context: context,
        onSuccess: (){
          debugPrint(response.body);
          showToast(context, responseJson[0]['responseMessage']);
          Navigator.of(context).pop();
        });

  } on TimeoutException catch (_) {
    try { context.loaderOverlay.hide(); } catch(_) {}
    showToast(context, "Request timed out. Please check your connection and try again.");
  } catch(e){
    try { context.loaderOverlay.hide(); } catch(_) {}
    debugPrint(e.toString());
  }
}

registerNonShareholder(BuildContext context, Map<String, String> data) async {
  String url = '${api}Home/registerNonShareholder';
  try{
    final response = await http.post(
      Uri.parse(url),
      body: data,
    ).timeout(const Duration(seconds: 10));
    var responseJson = json.decode(response.body);

    httpErrorHandler(
      response: response,
      context: context,
      onSuccess: (){
        debugPrint(response.body);
        showToast(context, responseJson[0]['responseMessage']);
        Navigator.of(context).pop();
      }
    );
  } on TimeoutException catch (_) {
    try { context.loaderOverlay.hide(); } catch(_) {}
    showToast(context, "Request timed out. Please check your connection and try again.");
  } catch(e){
    try { context.loaderOverlay.hide(); } catch(_) {}
    debugPrint(e.toString());
  }
}

Future<String> confirmName(BuildContext context, String shareholderNumber) async {
  String url = '${api}Home/register';
  String shareholderName = "";
  try {
    final response = await http.post(
      Uri.parse(url),
      body: {
        "ShareholderNumber": shareholderNumber,
        "RegAction": "GetDetails"
      },
    ).timeout(const Duration(seconds: 10));
    httpErrorHandler(
        response: response,
        context: context,
        onSuccess: () {
          List data = jsonDecode(response.body);
          for(Map<String, dynamic> i in data){
            RegisterResponseModel model = RegisterResponseModel.fromJson(i);
            shareholderName = model.responseMessage!;
          }
        });
  } on TimeoutException catch (_) {
    try { context.loaderOverlay.hide(); } catch(_) {}
    showToast(context, "Request timed out. Please check your connection and try again.");
  } catch(e){
    try { context.loaderOverlay.hide(); } catch(_) {}
    debugPrint("ERROR: " + e.toString());
  }
  return shareholderName;
}