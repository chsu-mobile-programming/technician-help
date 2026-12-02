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

  final Color primaryPurple = const Color(0xFF624895);
  final Color lightGrey = Colors.grey.shade500; 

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
      activeColor: primaryPurple,
      onChanged: (value) {
        if (value != null && value != widget.role) {
          widget.onRoleChanged(value);
        }
      },
      title: Text(
        role.title, 
        style: TextStyle(color: primaryPurple, fontWeight: FontWeight.w500) 
      ),
      subtitle: Text(
        subtitle, 
        style: TextStyle(color: lightGrey) 
      ),
      secondary: Icon(role.icon, color: primaryPurple),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Настройки'), 
        foregroundColor: primaryPurple,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Аккаунт',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryPurple),
          ),
          const SizedBox(height: 8),
          Card(
            color: Colors.white,
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: _lastNameCtrl,
                    style: TextStyle(color: primaryPurple),
                    decoration: InputDecoration(
                      labelText: 'Фамилия',
                      labelStyle: TextStyle(color: primaryPurple),
                      floatingLabelStyle: TextStyle(color: primaryPurple),
                      border: OutlineInputBorder(
                        borderSide: BorderSide(color: primaryPurple),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: lightGrey),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: primaryPurple, width: 2),
                      ),
                    ),
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => _scheduleSave(),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _firstNameCtrl,
                    style: TextStyle(color: primaryPurple),
                    decoration: InputDecoration(
                      labelText: 'Имя',
                      labelStyle: TextStyle(color: primaryPurple),
                      floatingLabelStyle: TextStyle(color: primaryPurple),
                      border: OutlineInputBorder(
                        borderSide: BorderSide(color: primaryPurple),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: lightGrey),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: primaryPurple, width: 2),
                      ),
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

          Text(
            'Аудитория по умолчанию',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryPurple),
          ),
          const SizedBox(height: 8),
          Card(
            color: Colors.white,
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: DropdownButtonFormField<String>(
                value: AppSettings.defaultOffice.value,
                style: TextStyle(color: primaryPurple),
                icon: Icon(Icons.arrow_drop_down, color: primaryPurple),
                decoration: InputDecoration(
                  labelText: 'Аудитория',
                  labelStyle: TextStyle(color: primaryPurple),
                  floatingLabelStyle: TextStyle(color: primaryPurple),
                  border: InputBorder.none,
                ),
                items: AppSettings.offices
                    .map((o) => DropdownMenuItem(
                          value: o, 
                          child: Text(o, style: TextStyle(color: primaryPurple))
                        ))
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

          Text(
            'Роль',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryPurple),
          ),
          const SizedBox(height: 8),
          Card(
            color: Colors.white,
            elevation: 2,
            child: Column(
              children: [
                _roleTile(UserRole.teacher,
                    'Доступ: страница преподавателя и настройки'),
                Divider(height: 1, color: lightGrey),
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