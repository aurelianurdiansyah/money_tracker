import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../widgets/header_dashboard.dart';
import '../widgets/summary_card.dart';
import '../widgets/transaction_tile.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  final List<Transaction> transactions = [
    Transaction(
      id: 1,
      title: 'Uang Saku',
      category: 'Pemasukan',
      amount: 2000000,
      type: 'income',
      date: DateTime(2026, 12, 1),
    ),
    Transaction(
      id: 2,
      title: 'Belanja Bulanan',
      category: 'Belanja',
      amount: 300000,
      type: 'expense',
      date: DateTime(2026, 12, 2),
    ),
    Transaction(
      id: 3,
      title: 'Makan Siang',
      category: 'Makanan',
      amount: 50000,
      type: 'expense',
      date: DateTime(2026, 12, 3),
    ),
    Transaction(
      id: 4,
      title: 'Freelance',
      category: 'Pekerjaan',
      amount: 500000,
      type: 'income',
      date: DateTime(2026, 12, 4),
    ),
    Transaction(
      id: 5,
      title: 'Transportasi',
      category: 'Transportasi',
      amount: 35000,
      type: 'expense',
      date: DateTime(2026, 12, 5),
    ),
  ];

  double get totalIncome {
    return transactions
        .where((item) => item.isIncome)
        .fold(0, (sum, item) => sum + item.amount);
  }

  double get totalExpense {
    return transactions
        .where((item) => !item.isIncome)
        .fold(0, (sum, item) => sum + item.amount);
  }

  double get balance => totalIncome - totalExpense;

  String formatRupiah(double amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  void addTransaction() {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    final categoryController = TextEditingController();

    String type = 'income';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              title: const Text('Tambah Transaksi'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      value: type,
                      decoration: const InputDecoration(
                        labelText: 'Jenis Transaksi',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'income',
                          child: Text('Pemasukan'),
                        ),
                        DropdownMenuItem(
                          value: 'expense',
                          child: Text('Pengeluaran'),
                        ),
                      ],
                      onChanged: (value) {
                        setDialogState(() {
                          type = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Transaksi',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: categoryController,
                      decoration: const InputDecoration(
                        labelText: 'Kategori',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Nominal',
                        prefixText: 'Rp ',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Batal'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFE879A9),
                  ),
                  onPressed: () {
                    final title = titleController.text.trim();
                    final category = categoryController.text.trim();
                    final amount = double.tryParse(
                      amountController.text,
                    );

                    if (title.isEmpty ||
                        category.isEmpty ||
                        amount == null ||
                        amount <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Lengkapi data dengan benar'),
                        ),
                      );
                      return;
                    }

                    setState(() {
                      transactions.insert(
                        0,
                        Transaction(
                          id: DateTime.now().millisecondsSinceEpoch,
                          title: title,
                          category: category,
                          amount: amount,
                          type: type,
                          date: DateTime.now(),
                        ),
                      );
                    });

                    Navigator.pop(dialogContext);
                    titleController.dispose();
                    amountController.dispose();
                    categoryController.dispose();
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      dashboardPage(),
      analyticsPage(),
      transactionPage(),
      profilePage(),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: selectedIndex,
          children: pages,
        ),
      ),
      floatingActionButton: selectedIndex == 0 || selectedIndex == 2
          ? FloatingActionButton(
              backgroundColor: const Color(0xFFE879A9),
              foregroundColor: Colors.white,
              onPressed: addTransaction,
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFFCE4EF),
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Analitik',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Transaksi',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget dashboardPage() {
    final recentTransactions = transactions.take(5).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 85),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HeaderDashboard(
            title: 'Money Tracker',
            subtitle: 'Kelola keuanganmu dengan lebih baik ♡',
          ),
          const SizedBox(height: 22),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFE879A9),
                  Color(0xFFAD4778),
                ],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Saldo Saat Ini',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 8),
                FittedBox(
                  child: Text(
                    formatRupiah(balance),
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Keuangan lebih teratur, hidup lebih tenang.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              SummaryCard(
                title: 'Pemasukan',
                amount: formatRupiah(totalIncome),
                subtitle: '${transactions.where((e) => e.isIncome).length} transaksi',
                icon: Icons.arrow_downward,
                color: const Color(0xFF55A985),
              ),
              const SizedBox(width: 12),
              SummaryCard(
                title: 'Pengeluaran',
                amount: formatRupiah(totalExpense),
                subtitle: '${transactions.where((e) => !e.isIncome).length} transaksi',
                icon: Icons.arrow_upward,
                color: const Color(0xFFE87979),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Transaksi Terbaru',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF493743),
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    selectedIndex = 2;
                  });
                },
                child: const Text(
                  'Lihat Semua',
                  style: TextStyle(color: Color(0xFFAD4778)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (recentTransactions.isEmpty)
            const Center(child: Text('Belum ada transaksi'))
          else
            ...recentTransactions.map(
              (item) => TransactionTile(transaction: item),
            ),
        ],
      ),
    );
  }

  Widget analyticsPage() {
    final incomePercentage = totalIncome + totalExpense == 0
        ? 0.0
        : totalIncome / (totalIncome + totalExpense);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Analitik Keuangan',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: Color(0xFF493743),
            ),
          ),
          const SizedBox(height: 20),
          SummaryCard(
            title: 'Total Pemasukan',
            amount: formatRupiah(totalIncome),
            subtitle: 'Seluruh pemasukan',
            icon: Icons.trending_up,
            color: const Color(0xFF55A985),
          ),
          const SizedBox(height: 12),
          SummaryCard(
            title: 'Total Pengeluaran',
            amount: formatRupiah(totalExpense),
            subtitle: 'Seluruh pengeluaran',
            icon: Icons.trending_down,
            color: const Color(0xFFE87979),
          ),
          const SizedBox(height: 24),
          const Text(
            'Perbandingan Pemasukan',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Color(0xFF493743),
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: incomePercentage,
              minHeight: 14,
              backgroundColor: const Color(0xFFF5DCE8),
              color: const Color(0xFFE879A9),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${(incomePercentage * 100).toStringAsFixed(1)}% dari total arus uang adalah pemasukan.',
            style: const TextStyle(color: Color(0xFF806D79)),
          ),
        ],
      ),
    );
  }

  Widget transactionPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Text(
            'Daftar Transaksi',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: Color(0xFF493743),
            ),
          ),
        ),
        Expanded(
          child: transactions.isEmpty
              ? const Center(child: Text('Belum ada transaksi'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 85),
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    return TransactionTile(
                      transaction: transactions[index],
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget profilePage() {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.all(25),
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFF5DCE8)),
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 42,
              backgroundColor: Color(0xFFFCE4EF),
              child: Icon(
                Icons.person,
                size: 48,
                color: Color(0xFFAD4778),
              ),
            ),
            SizedBox(height: 16),
            Text(
              'Aurelia Nurdiansyah Putri',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF493743),
              ),
            ),
            SizedBox(height: 6),
            Text(
              '5053251006',
              style: TextStyle(color: Color(0xFFAD4778)),
            ),
            SizedBox(height: 5),
            Text(
              'Teknik Informatika',
              style: TextStyle(color: Color(0xFF806D79)),
            ),
            Text(
              'Rekayasa Perangkat Lunak',
              style: TextStyle(color: Color(0xFF806D79)),
            ),
          ],
        ),
      ),
    );
  }
}