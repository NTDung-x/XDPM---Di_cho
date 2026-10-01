import 'package:flutter/material.dart';
import '../application/fridge_controller.dart';

class FridgeScreen extends StatelessWidget {
  const FridgeScreen({super.key, required this.controller});

  final FridgeController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tủ lạnh'),
      ),
      body: const Center(
        child: Text('Màn hình Tủ lạnh'),
      ),
    );
  }
}
