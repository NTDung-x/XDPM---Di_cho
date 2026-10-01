import 'package:flutter/material.dart';
import '../application/fridge_controller.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key, required this.controller});

  final FridgeController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nhắc nhở'),
      ),
      body: const Center(
        child: Text('Màn hình Nhắc nhở'),
      ),
    );
  }
}
