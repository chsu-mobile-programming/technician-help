import 'dart:async';
import 'package:flutter/material.dart';
import '../models/user_role.dart';
import '../models/app_settings.dart';

class SettingsPage extends StatefulWidget {
  SettingsPage({
    super.key,
    required this.role,
    required this.onRoleChanged,
  });

  final UserRole role;
  final ValueChanged<UserRole> onRoleChanged;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final TextEditingController _firstNameCtrl;
  late final TextEditingController _lastNameCtrl;

  Timer? _saveDebounce;

  @override
  void initState() {
    super.initState();
    _firstNameCtrl = TextEditingController(text: AppSettings.firstName.value);
    _lastNameCtrl = TextEditingController(text: AppSettings.lastName.value);
  }

  @override
  void dispose() {
    _saveDebounce?.cancel();
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    super.dispose();
  }

  /// Сохраняет имя/фамилию на диск. Вызывается с debounce при вводе.
  Future<void> _saveAccount() async {
    final firstName = _firstNameCtrl.text.trim();
    final lastName = _lastNameCtrl.text.trim();

    // Ничего не сохраняем, если данные не изменились
    if (firstName == AppSettings.firstName.value &&
        lastName == AppSettings.lastName.value) {
      return;
    }

    AppSettings.firstName.value = firstName;
    AppSettings.lastName.value = lastName;
    await AppSettings.save();
  }

  /// Debounce: откладываем запись, чтобы не писать на диск на каждый символ.
  void _scheduleSave() {
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 400), _saveAccount);
  }

  Widget _roleTile(UserRole role, String subtitle) {
    return RadioListTile<UserRole>(
      value: role,
      groupValue: widget.role,
      onChanged: (value) {
        if (value != null && value != widget.role) {
          widget.onRoleChanged(value);
        }
      },
      title: Text(role.title),
      subtitle: Text(subtitle),
      secondary: Icon(role.icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Настройки')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Аккаунт',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: _lastNameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Фамилия',
                      border: OutlineInputBorder(),
                    ),
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => _scheduleSave(),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _firstNameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Имя',
                      border: OutlineInputBorder(),
                    ),
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => _scheduleSave(),
                    onSubmitted: (_) => _saveAccount(),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            'Аудитория по умолчанию',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: DropdownButtonFormField<String>(
                value: AppSettings.defaultOffice.value,
                decoration: const InputDecoration(
                  labelText: 'Аудитория',
                  border: InputBorder.none,
                ),
                items: AppSettings.offices
                    .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                    .toList(),
                onChanged: (value) async {
                  if (value == null) return;
                  AppSettings.defaultOffice.value = value;
                  await AppSettings.save();
                },
              ),
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            'Роль',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                _roleTile(UserRole.teacher,
                    'Доступ: страница преподавателя и настройки'),
                const Divider(height: 1),
                _roleTile(UserRole.technician,
                    'Доступ: страница техника и настройки'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}