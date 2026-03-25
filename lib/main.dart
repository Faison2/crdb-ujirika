import 'package:egm/home_screen.dart';
import 'package:egm/widgets/loading_widget.dart';
import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GlobalLoaderOverlay(
      useDefaultLoading: false,
      overlayWidget: const LoadingWidget(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'CRDB egm',
        theme: ThemeData(
          primaryColor: Color(0xFF1B5AA8),
        ),
        darkTheme: ThemeData(
          brightness: Brightness.dark,
          primaryColor: Color(0xFF1B5AA8),
        ),
        home: HomeScreen(),
      ),
    );
  }
}