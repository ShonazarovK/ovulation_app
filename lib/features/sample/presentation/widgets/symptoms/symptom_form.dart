import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/symptom/symptom_bloc.dart';
import '../../bloc/symptom/symptom_state.dart';

class SymptomForm extends StatefulWidget {
  const SymptomForm({super.key});

  @override
  _SymptomFormState createState() => _SymptomFormState();
}

class _SymptomFormState extends State<SymptomForm> {
  final _formKey = GlobalKey<FormState>();
  final _bbtController = TextEditingController();
  String _cervicalMucus = 'Quruq';
  bool _hasIntercourse = false;
  bool _hasSpotting = false;
  final _notesController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Card(
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const Text(
                    'Symptomlarni Kiriting',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.pink,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _bbtController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Bazal Tana Harorati (°C)',
                      prefixIcon: const Icon(Icons.thermostat, color: Colors.pink),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Maydonni to'ldirish shart";
                      }
                      if (double.tryParse(value) == null) {
                        return "Noto'g'ri raqam";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  DropdownButtonFormField<String>(
                    value: _cervicalMucus,
                    items: ['Quruq', 'Yopishqoq', 'Qaymoqsimon', 'Tuxum oqi kabi']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (value) => setState(() => _cervicalMucus = value!),
                    decoration: InputDecoration(
                      labelText: 'Bachadon Shilliq Qavati',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SwitchListTile(
                    title: const Text('Jinsiy Aloqa Bo\'ldi'),
                    value: _hasIntercourse,
                    activeColor: Colors.pink,
                    onChanged: (value) => setState(() => _hasIntercourse = value),
                  ),
                  SwitchListTile(
                    title: const Text('Mayda Qon Ketish'),
                    value: _hasSpotting,
                    activeColor: Colors.pink,
                    onChanged: (value) => setState(() => _hasSpotting = value),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _notesController,
                    decoration: InputDecoration(
                      labelText: 'Qo\'shimcha Izohlar',
                      prefixIcon: const Icon(Icons.note, color: Colors.pink),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: _submitForm,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                      backgroundColor: Colors.pink,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: BlocBuilder<SymptomBloc, SymptomState>(
                      builder: (context, state) {
                        if (state is SymptomLoading) {
                          return const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          );
                        }
                        return const Text(
                          'Simptomlarni Saqlash',
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      // Your existing submit logic
    }
  }

  @override
  void dispose() {
    _bbtController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}