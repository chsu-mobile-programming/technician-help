import 'package:flutter/material.dart';
import '../models/user_role.dart';

/// Показывает диалог с инструкцией для указанной роли.
Future<void> showHelpDialog(BuildContext context, UserRole role) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => _HelpDialog(role: role),
  );
}

class _HelpDialog extends StatelessWidget {
  const _HelpDialog({required this.role});

  final UserRole role;

  List<_HelpSection> get _sections {
    switch (role) {
      case UserRole.teacher:
        return const [
          _HelpSection(
            icon: Icons.touch_app,
            title: 'Как вызвать техника',
            items: [
              'Выберите аудиторию на схеме (или нажмите на плашку «Аудитория», чтобы перейти в настройки).',
              'Выберите причину вызова из списка или введите свою в поле «Своя причина».',
              'Нажмите большую кнопку «Быстрый вызов».',
              'Вызов уйдёт всем техникам поблизости — ждите, пока кто-то его примет.',
            ],
          ),
          _HelpSection(
            icon: Icons.history,
            title: 'История',
            items: [
              'Кнопка с часами в правом верхнем углу открывает историю вызовов.',
              'В истории хранятся завершённые и отменённые вызовы.',
              'Историю можно очистить кнопкой с корзиной.',
            ],
          ),
          _HelpSection(
            icon: Icons.assignment,
            title: 'Мои вызовы',
            items: [
              'Кнопка в виде "планшета" с записями открывает список ваших активных вызовов.',
              'Когда техник принимает вызов, рядом появится его имя.',
              'Вызванный техник может завершить вызов — запись уйдёт из списка.',
              'Вы можете отменить вызов кнопкой с красным крестиком.',
            ],
          ),
          _HelpSection(
            icon: Icons.wifi,
            title: 'Как это работает',
            items: [
              'Приложение связывается с другими устройствами напрямую (P2P), без интернета.',
              'Нужны включённые Bluetooth и геолокация, а также разрешения при первом запуске.',
              'Радиус действия — примерно как у Bluetooth/Wi-Fi Direct (десятки метров).',
            ],
          ),
        ];
      case UserRole.technician:
        return const [
          _HelpSection(
            icon: Icons.notifications_active,
            title: 'Приём вызовов',
            items: [
              'Вызовы от преподавателей появляются автоматически, когда устройства рядом.',
              'В карточке видно аудиторию, время, преподавателя и причину.',
              'Нажмите на карточку, чтобы раскрыть подробности.',
            ],
          ),
          _HelpSection(
            icon: Icons.check_circle,
            title: 'Принятие и завершение',
            items: [
              'Нажмите зелёную кнопку с галочкой, чтобы принять вызов.',
              'После принятия кнопка станет «Завершить» (двойная галочка).',
              'Нажмите её, когда работа выполнена — вызов уйдёт в историю.',
              'Другие техники увидят, что вы взяли вызов, и не будут его принимать.',
            ],
          ),
          _HelpSection(
            icon: Icons.history,
            title: 'История',
            items: [
              'Кнопка с часами в правом верхнем углу открывает историю вызовов.',
              'В истории хранятся завершённые и отменённые вызовы.',
              'Историю можно очистить кнопкой с корзиной.',
            ],
          ),
          _HelpSection(
            icon: Icons.wifi,
            title: 'Как это работает',
            items: [
              'Приложение связывается с устройствами преподавателей напрямую (P2P), без интернета.',
              'Нужны включённые Bluetooth и геолокация, а также разрешения при первом запуске.',
              'Радиус действия — примерно как у Bluetooth/Wi-Fi Direct (десятки метров).',
            ],
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryPurple = const Color(0xFF624895);
    final roleTitle = role == UserRole.teacher ? 'Преподавателя' : 'Техника';
    
    return AlertDialog(
      backgroundColor: Colors.white,
      title: Row(
        children: [
          Icon(Icons.help_outline, color: primaryPurple),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Помощь: страница $roleTitle',
              style: TextStyle(color: primaryPurple),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final section in _sections) ...[
                Row(
                  children: [
                    Icon(section.icon, size: 20, color: primaryPurple),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        section.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: primaryPurple,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                for (final item in section.items)
                  Padding(
                    padding: const EdgeInsets.only(left: 28, bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('•  ', style: TextStyle(color: primaryPurple)),
                        Expanded(
                          child: Text(
                            item,
                            style: TextStyle(color: Colors.grey.shade800),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Понятно', style: TextStyle(color: primaryPurple)),
        ),
      ],
    );
  }
}

class _HelpSection {
  final IconData icon;
  final String title;
  final List<String> items;

  const _HelpSection({
    required this.icon,
    required this.title,
    required this.items,
  });
}