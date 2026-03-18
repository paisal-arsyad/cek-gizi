import 'package:bmi/second.dart';
import 'package:flutter/material.dart';

class FIRST extends StatefulWidget {
  const FIRST({super.key});

  @override
  State<FIRST> createState() => _FIRSTState();
}

class _FIRSTState extends State<FIRST> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return const SECOND();
  }
}
