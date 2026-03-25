import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class LoadingWidget extends StatelessWidget {
  const LoadingWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children:  const [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.0),
            child: SpinKitChasingDots(
              color: Colors.green,
            ),
          ),
          SizedBox(height: 10),
          DefaultTextStyle(
            style: TextStyle(fontSize: 14, color: Colors.black),
            child: Text(
              'Loading...'
            ),
          ),
        ],
      ),
    );
  }
}
