import 'package:flutter/material.dart';
import '../data/app_settings.dart';
import '../services/call_manager_service.dart';
import '../services/p2p_service.dart';
import '../models/call_request.dart';
import '../models/user_role.dart';
import '../pages/help_page.dart';
import '../models/history_call.dart';
import '../services/history_manager_service.dart';

class TeacherPage extends StatefulWidget {
  const TeacherPage({super.key, this.onGoToSettings});
  final VoidCallback? onGoToSettings;

  @override
  State<TeacherPage> createState() => _TeacherPageState();
}

class _TeacherPageState extends State<TeacherPage> {
  int _selected = -1;
  int _selectedCallButton = 0;
  String _selectedOffice = AppSettings.defaultOffice.value;

  static const List<String> _commonReasons = [
    'Проектор не работает', 'Нет интернета', 'Не работает компьютер',
    'Проблема со звуком', 'Не работает доска',
  ];

  String? _selectedReason;
  late final TextEditingController _customReasonCtrl;

  @override
  void initState() {
    super.initState();
    _customReasonCtrl = TextEditingController();
  
    _selectedOffice = ''; 
    _selected = -1;
    
    P2PService().initForRole(UserRole.teacher);
  }

  @override
  void dispose() {
    _customReasonCtrl.dispose();
    super.dispose();
  }

  void _select(int index) {
    setState(() {
      _selected = index;
      _selectedOffice = index >= 0 ? AppSettings.offices[index] : '';
    });
  }

  String get _reasonText {
    final custom = _customReasonCtrl.text.trim();
    if (custom.isNotEmpty) return custom;
    if (_selectedReason != null && _selectedReason != 'Другое') return _selectedReason!;
    return '';
  }

  void _call() {
    setState(() => _selectedCallButton = 1);
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) setState(() => _selectedCallButton = 0);
    });

    final office = _selectedOffice.isNotEmpty 
        ? _selectedOffice 
        : AppSettings.defaultOffice.value;
        
    final teacherName = '${AppSettings.lastName.value} ${AppSettings.firstName.value}'.trim();
    final reason = _reasonText;
    final callId = DateTime.now().millisecondsSinceEpoch.toString();

    if (office.isNotEmpty && teacherName.isNotEmpty) {
      CallManager.addCall(callId, office, teacherName, reason);
      P2PService().sendCall(office, reason, callId);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Вызов из ауд. $office отправлен')),
      );
    } else {
      // Если вызов не отправился, показываем ошибку
      String errorMsg = 'Не удалось отправить вызов. ';
      if (teacherName.isEmpty) {
        errorMsg += 'Укажите ваше имя в настройках.';
      } else if (office.isEmpty) {
        errorMsg += 'Выберите аудиторию.';
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMsg),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showActiveCalls() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return ValueListenableBuilder<List<CallRequest>>(
          valueListenable: CallManager.calls,
          builder: (context, calls, _) {
            if (calls.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: Text('Нет активных вызовов', style: TextStyle(color: Color(0xFF999999)))),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: calls.length,
              itemBuilder: (context, index) {
                final call = calls[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text('Ауд. ${call.office}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                                  const SizedBox(width: 8),
                                  if (call.isAnswered)
                                    Text('(Принят: ${call.answeredBy})', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold))
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text('Причина: ${call.reason.isEmpty ? "не указана" : call.reason}', maxLines: 2, overflow: TextOverflow.ellipsis),
                              Text('Время: ${call.time}', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.cancel, color: Colors.red),
                          onPressed: () {
                            HistoryManager.addToHistory(HistoryCall(
                              id: call.id,
                              office: call.office,
                              time: call.time,
                              teacherName: call.teacherName,
                              reason: call.reason,
                              status: 'Отменен преподавателем',
                            ));
                            CallManager.removeCall(call.id);
                            P2PService().cancelCall(call.id);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

   void _showHistory() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return ValueListenableBuilder<List<HistoryCall>>(
          valueListenable: HistoryManager.history,
          builder: (context, historyList, _) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'История вызовов',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF624895)),
                        ),
                        if (historyList.isNotEmpty)
                          IconButton(
                            icon: const Icon(Icons.delete_sweep, color: Colors.red),
                            tooltip: 'Очистить историю',
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (dialogCtx) => AlertDialog(
                                  title: const Text('Очистить историю?'),
                                  content: const Text('Все записи будут безвозвратно удалены.'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(dialogCtx),
                                      child: const Text('Отмена'),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        HistoryManager.clearHistory();
                                        Navigator.pop(dialogCtx);
                                      },
                                      child: const Text('Очистить', style: TextStyle(color: Colors.red)),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: Colors.grey.shade300),
                  Expanded(
                    child: historyList.isEmpty
                        ? const Center(child: Text('История пуста', style: TextStyle(color: Color(0xFF999999))))
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: historyList.length,
                            itemBuilder: (context, index) {
                              final call = historyList[index];
                              return Card(
                                color: Colors.white,
                                margin: const EdgeInsets.only(bottom: 8),
                                shape: RoundedRectangleBorder(
                                  side: BorderSide(color: const Color(0xFF624895).withOpacity(0.3)), 
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: ListTile(
                                  title: Text(
                                    'Ауд. ${call.office}',
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF624895)),
                                  ),
                                  subtitle: Text(
                                    'Причина: ${call.reason.isEmpty ? "не указана" : call.reason}\n'
                                    'Время: ${call.time}\n'
                                    'Статус: ${call.status}',
                                    style: TextStyle(color: Colors.grey.shade700),
                                  ),
                                  isThreeLine: true,
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildToggleButton(int index) {
    final bool isSelected = _selected == index;
    return GestureDetector(
      onTap: () => isSelected ? _select(-1) : _select(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        width: 50, height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF624895) : Colors.transparent,
          border: Border.all(
            color: isSelected ? const Color(0xFF624895) : const Color(0xFF624895).withOpacity(0.7),
            width: 2,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          AppSettings.offices[index],
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.white : const Color(0xFF624895),
          ),
        ),
      ),
    );
  }

  // Widget _buildToggleButtonDisable(int index) {
  //   return GestureDetector(
  //     onTap: null,
  //     child: Container(
  //       width: 50, height: 40,
  //       alignment: Alignment.center,
  //       decoration: BoxDecoration(
  //         color: Colors.grey.shade100,
  //         border: Border.all(color: Colors.grey.shade300, width: 1.2),
  //         borderRadius: BorderRadius.circular(8),
  //       ),
  //       child: Text(
  //         AppSettings.offices[index],
  //         style: TextStyle(fontSize: 14, color: Colors.grey.shade400),
  //       ),
  //     ),
  //   );
  // }

  Widget _buildCallButton() {
    final bool isSelected = _selectedCallButton == 1;
    return GestureDetector(
      onTap: _call,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 50),
        width: 150, height: 150,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : const Color(0xFF624895),
          border: isSelected ? Border.all(color: const Color(0xFF624895), width: 2) : null,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Text(
          "Вызов",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w500,
            color: isSelected ? const Color(0xFF624895) : Colors.white,
          ),
        ),
      ),
    );
  }

  // Widget _buildCallsListButton() {
  //   return GestureDetector(
  //     onTap: _showActiveCalls,
  //     child: Container(
  //       width: 150,
  //       height: 45,
  //       alignment: Alignment.center,
  //       decoration: BoxDecoration(
  //         color: Colors.white,
  //         border: Border.all(color: Colors.grey.shade300, width: 1.2),
  //         borderRadius: BorderRadius.circular(10),
  //       ),
  //       child: const Text(
  //         "Мои вызовы",
  //         style: TextStyle(
  //           fontSize: 14,
  //           fontWeight: FontWeight.w500,
  //           color: Colors.black54,
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Widget _buildOfficeButton(String defaultText) {
    return ValueListenableBuilder<String>(
      valueListenable: AppSettings.defaultOffice,
      builder: (context, defaultOffice, _) {
        // Проверяем, что _selectedOffice не пустой и реально существует в списке аудиторий
        final bool isManuallySelected = _selectedOffice.isNotEmpty && AppSettings.offices.contains(_selectedOffice);
        final displayText = isManuallySelected ? _selectedOffice : defaultOffice;
        
        return GestureDetector(
          onTap: () => widget.onGoToSettings?.call(),
          child: Container(
            width: 250, 
            height: 90,
            padding: const EdgeInsets.only(left: 4, bottom: 10),
            alignment: Alignment.bottomLeft,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  // Теперь надпись будет корректно меняться
                  isManuallySelected ? "Аудитория" : "Аудитория по-умолчанию:",
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade400),
                ),
                const SizedBox(height: 2),
                Text(
                  displayText,
                  style: const TextStyle(
                    fontSize: 28, 
                    color: Color(0xFF624895),
                    fontWeight: FontWeight.w500
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

     Widget _buildCombinedReasonField() {
    return Container(
      width: 330,
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300, width: 1.0),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          // Левая часть: поле ввода
          Expanded(
            child: TextField(
              controller: _customReasonCtrl,
              maxLines: 1,
              style: const TextStyle(fontSize: 14, color: Colors.black87),
              decoration: InputDecoration(
                isDense: true,
                hintText: 'Выберите или введите причину',
                hintStyle: TextStyle(fontSize: 14, color: Colors.grey.shade400),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                border: InputBorder.none,
                focusedBorder: InputBorder.none,
                enabledBorder: InputBorder.none,
              ),
              onChanged: (text) {
                if (_selectedReason != null && text != _selectedReason) {
                  setState(() {
                    _selectedReason = null;
                  });
                }
              },
            ),
          ),
          
          // Правая часть: иконка выпадающего списка
          PopupMenuButton<String>(
            icon: Icon(Icons.arrow_drop_down, color: Colors.grey.shade400),
            tooltip: 'Выбрать из списка',
            onSelected: (value) {
              setState(() {
                _selectedReason = value;
                _customReasonCtrl.text = value;
              });
            },
            itemBuilder: (BuildContext context) {
              return _commonReasons.map((String reason) {
                return PopupMenuItem<String>(
                  value: reason,
                  child: Text(reason),
                );
              }).toList();
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> stack = [];
    
    // 1. ВЕРХНИЙ РЯД - 201-205 штук
    for (int i = 0; i < 5; i++) {
      stack.add(Positioned(top: 50, left: 10 + 65.0 * i, child: _buildToggleButton(4 - i)));
    }
    
    // 2. СРЕДНИЙ БЛОК - 212 по центру
    stack.add(Positioned(top: 100, left: 140, child: _buildToggleButton(5)));
    
    // 3. ЛЕВАЯ ЧАСТЬ (Аудитория по умолчанию)
    stack.add(Positioned(top: 340, left: 10, child: _buildOfficeButton("")));
    
    // 4. ПРАВЫЙ СТОЛБЕЦ - 213-221
    for (int i = 0; i < 10; i++) {
      stack.add(Positioned(top: 100 + 50.0 * i, left: 270, child: _buildToggleButton(6 + i)));
    }

    // 5. ЦЕНТРАЛЬНЫЙ БЛОК - 227-230
    for (int i = 0; i < 4; i++) {
      stack.add(Positioned(top: 150 + 50.0 * i, left: 205, child: _buildToggleButton(24 - i)));
    }
    
    // 6. ЦЕНТРАЛЬНЫЙ БЛОК - 222-226 (заблокированные)
    //for (int i = 0; i < 5; i++) {
      //stack.add(Positioned(top: 350 + 50.0 * i, left: 205, child: _buildToggleButtonDisable(20 - i)));
    //}

    // 7. КНОПКА ВЫЗОВ
    stack.add(Positioned(top: 430, left: 10, child: _buildCallButton()));

   // 8. ПОЛЕ ВВОДА И ВЫБОРА ПРИЧИНЫ
    stack.add(Positioned(top: 650, left: 10, child: _buildCombinedReasonField()));

    Container baseLayout = Container(
      width: 340, height: 740, color: Colors.transparent,
      child: Stack(children: stack),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.contain,
                      alignment: Alignment.center,
                      child: baseLayout,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Кнопки в правом верхнем углу
         Positioned(
            top: 8,
            right: 8,
            child: SafeArea(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Новая кнопка "Мои вызовы"
                  IconButton(
                    icon: const Icon(Icons.assignment, color: Color(0xFF624895)),
                    tooltip: 'Мои вызовы',
                    onPressed: _showActiveCalls,
                  ),
                  // Кнопка "История"
                  IconButton(
                    icon: const Icon(Icons.history, color: Color(0xFF624895)),
                    tooltip: 'История вызовов',
                    onPressed: _showHistory,
                  ),
                  // Кнопка "Помощь"
                  IconButton(
                    icon: const Icon(Icons.help_outline, color: Color(0xFF624895)),
                    tooltip: 'Как это работает',
                    onPressed: () => showHelpDialog(context, UserRole.teacher),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}