import 'package:flutter/material.dart';

void main() {
  runApp(const SmartWalletProApp());
}

class WalletTransaction {
  final String id;
  final String title;
  final String category;
  final double amount;
  final bool isIncome;
  final DateTime date;

  WalletTransaction({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.isIncome,
    required this.date,
  });
}

class SmartWalletProApp extends StatelessWidget {
  const SmartWalletProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'المحفظة والميزانية الذكية',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF09090D),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF10B981),
          brightness: Brightness.dark,
          primary: const Color(0xFFF4F1E8),
          secondary: const Color(0xFF10B981),
          surface: const Color(0xFF12131A),
        ),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: SmartWalletHomeScreen(),
      ),
    );
  }
}

class SmartWalletHomeScreen extends StatefulWidget {
  const SmartWalletHomeScreen({super.key});

  @override
  State<SmartWalletHomeScreen> createState() => _SmartWalletHomeScreenState();
}

class _SmartWalletHomeScreenState extends State<SmartWalletHomeScreen> {
  final List<WalletTransaction> _items = [
    WalletTransaction(id: '1', title: 'دفعة مشروع تطوير تطبيقات', category: 'دخل', amount: 2400.0, isIncome: true, date: DateTime.now()),
    WalletTransaction(id: '2', title: 'اشتراك الخوادم السحابية', category: 'فواتير', amount: 65.0, isIncome: false, date: DateTime.now()),
    WalletTransaction(id: '3', title: 'تسوق ومستلزمات أسبوعية', category: 'تسوق', amount: 210.0, isIncome: false, date: DateTime.now()),
    WalletTransaction(id: '4', title: 'عائد استثمار شهري', category: 'استثمار', amount: 520.0, isIncome: true, date: DateTime.now()),
  ];

  void _addTransactionDialog() {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    bool isIncome = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF14151E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: Padding(
                padding: EdgeInsets.only(
                  right: 20,
                  left: 20,
                  top: 20,
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('تسجيل عملية مالية جديدة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('مصروف -')),
                            selected: !isIncome,
                            selectedColor: Colors.redAccent.withOpacity(0.2),
                            onSelected: (_) => setSheetState(() => isIncome = false),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('دخل +')),
                            selected: isIncome,
                            selectedColor: Colors.greenAccent.withOpacity(0.2),
                            onSelected: (_) => setSheetState(() => isIncome = true),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: titleCtrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        hintText: 'وصف العملية...',
                        filled: true,
                        fillColor: Color(0xFF1E1F2B),
                        border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12)), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: amountCtrl,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        hintText: 'المبلغ بالدولار...',
                        filled: true,
                        fillColor: Color(0xFF1E1F2B),
                        border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12)), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: isIncome ? const Color(0xFF10B981) : Colors.redAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        onPressed: () {
                          final title = titleCtrl.text.trim();
                          final amount = double.tryParse(amountCtrl.text.trim()) ?? 0;
                          if (title.isNotEmpty && amount > 0) {
                            setState(() {
                              _items.insert(0, WalletTransaction(id: DateTime.now().toString(), title: title, category: isIncome ? 'دخل' : 'مصروف', amount: amount, isIncome: isIncome, date: DateTime.now()));
                            });
                            Navigator.pop(ctx);
                          }
                        },
                        child: const Text('حفظ العملية', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalIncome = _items.where((i) => i.isIncome).fold<double>(0, (s, i) => s + i.amount);
    final totalExpense = _items.where((i) => !i.isIncome).fold<double>(0, (s, i) => s + i.amount);
    final balance = totalIncome - totalExpense;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF09090D),
        elevation: 0,
        title: const Text('المحفظة والميزانية الذكية', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addTransactionDialog,
        backgroundColor: const Color(0xFFF4F1E8),
        foregroundColor: const Color(0xFF09090D),
        icon: const Icon(Icons.add_circle_outline),
        label: const Text('إضافة عملية', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF11221D), Color(0xFF10131C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFF10B981).withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('الرصيد الصافي المتاح', style: TextStyle(color: Color(0xFFA6A39B), fontSize: 14)),
                const SizedBox(height: 8),
                Text('\$${balance.toStringAsFixed(2)}', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1.2)),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStatItem('الدخل', totalIncome, const Color(0xFF10B981), Icons.arrow_upward),
                    Container(width: 1, height: 40, color: Colors.white10),
                    _buildStatItem('المصروفات', totalExpense, const Color(0xFFF43F5E), Icons.arrow_downward),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Text('آخر العمليات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 16),
          ..._items.map((tx) => _buildTransactionCard(tx)).toList(),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, double amount, Color color, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 4),
        Text('\$${amount.toStringAsFixed(0)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
      ],
    );
  }

  Widget _buildTransactionCard(WalletTransaction tx) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF13141C),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF252736)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: tx.isIncome ? const Color(0xFF10B981).withOpacity(0.1) : const Color(0xFFF43F5E).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(tx.isIncome ? Icons.account_balance_wallet : Icons.shopping_cart, color: tx.isIncome ? const Color(0xFF10B981) : const Color(0xFFF43F5E)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tx.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white)),
                Text(tx.category, style: const TextStyle(color: Color(0xFF8E8B82), fontSize: 12)),
              ],
            ),
          ),
          Text(
            '${tx.isIncome ? '+' : '-'}\$${tx.amount.toStringAsFixed(2)}',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: tx.isIncome ? const Color(0xFF10B981) : const Color(0xFFF43F5E)),
          ),
        ],
      ),
    );
  }
}
