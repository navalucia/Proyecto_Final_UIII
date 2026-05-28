import 'package:flutter/material.dart';
import 'crud_productos_screen.dart';
import 'clientes_screen.dart';
import '../widgets/custom_button.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                '¿Qué deseas administrar?',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              CustomButton(
                text: 'Bebidas (Productos)',
                icon: Icons.local_drink,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CrudProductosScreen()),
                ),
              ),
              const SizedBox(height: 20),
              CustomButton(
                text: 'Clientes / Empleados',
                icon: Icons.people,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ClientesScreen()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}