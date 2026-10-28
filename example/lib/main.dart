import 'package:flutter/material.dart';
import 'package:styled_divider/styled_divider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StyledDivider Demo',
      theme: ThemeData(colorSchemeSeed: Colors.blue),
      home: const MyHomePage(title: 'StyledDivider Demo'),
    );
  }
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          StyledDivider(
            color: Colors.blue,
            height: 50,
            thickness: 0,
            lineStyle: DividerLineStyle.solid,
            indent: 10,
            endIndent: 10,
          ),
          StyledDivider(
            color: Colors.green,
            height: 50,
            thickness: 2,
            lineStyle: DividerLineStyle.dotted,
            indent: 20,
            endIndent: 20,
          ),
          StyledDivider(
            color: Colors.red,
            height: 50,
            thickness: 4,
            lineStyle: DividerLineStyle.dashed,
            indent: 30,
            endIndent: 30,
          ),
          StyledDivider(
            color: Colors.black,
            height: 50,
            thickness: 8,
            lineStyle: DividerLineStyle.dashdotted,
            indent: 40,
            endIndent: 40,
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                StyledVerticalDivider(
                  color: Colors.blue,
                  width: 50,
                  thickness: 0,
                  lineStyle: DividerLineStyle.solid,
                  indent: 10,
                  endIndent: 10,
                ),
                StyledVerticalDivider(
                  color: Colors.green,
                  width: 50,
                  thickness: 2,
                  lineStyle: DividerLineStyle.dotted,
                  indent: 20,
                  endIndent: 20,
                ),
                StyledVerticalDivider(
                  color: Colors.red,
                  width: 50,
                  thickness: 4,
                  lineStyle: DividerLineStyle.dashed,
                  indent: 30,
                  endIndent: 30,
                ),
                StyledVerticalDivider(
                  color: Colors.black,
                  width: 50,
                  thickness: 8,
                  lineStyle: DividerLineStyle.dashdotted,
                  indent: 40,
                  endIndent: 40,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
