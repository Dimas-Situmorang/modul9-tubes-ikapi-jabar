import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'db/database_helper.dart';
import 'helpers/hive_helper.dart';
import 'helpers/preference_helper.dart';
import 'models/favorite_book.dart';
import 'models/order_record.dart';
import 'state/theme_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveHelper.instance.init();
  final preferences = PreferenceHelper();
  final darkMode = await preferences.readDarkMode();
  runApp(
    BlocProvider(
      create: (_) => ThemeCubit(darkMode, preferences),
      child: const IkapiApp(),
    ),
  );
}

class IkapiApp extends StatelessWidget {
  const IkapiApp({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<ThemeCubit, ThemeMode>(
    builder: (context, mode) => MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'IKAPI Jawa Barat',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff27664d)),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff27664d),
          brightness: Brightness.dark,
        ),
      ),
      themeMode: mode,
      home: const StoreHome(),
    ),
  );
}

class StoreHome extends StatefulWidget {
  const StoreHome({super.key});
  @override
  State<StoreHome> createState() => _StoreHomeState();
}

class _StoreHomeState extends State<StoreHome> {
  int _tab = 0;

  Future<void> _order(BookProduct book) async {
    await DatabaseHelper.instance.create(
      OrderRecord(
        judul: book.judul,
        totalItem: 1,
        waktu: DateTime.now().toIso8601String(),
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pesanan tersimpan di riwayat.')),
    );
    setState(() => _tab = 2);
  }

  @override
  Widget build(BuildContext context) {
    const titles = ['IKAPI Jawa Barat', 'Buku Favorit', 'Riwayat Pesanan'];
    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_tab]),
        actions: [
          IconButton(
            tooltip: 'Ganti tema',
            onPressed: () => context.read<ThemeCubit>().toggle(),
            icon: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
        ],
      ),
      body: _tab == 0
          ? CatalogPage(onOrder: _order)
          : (_tab == 1 ? const FavoritesPage() : const OrderHistoryPage()),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (value) => setState(() => _tab = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            label: 'Katalog',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            label: 'Favorit',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Pesanan',
          ),
        ],
      ),
    );
  }
}

class BookProduct {
  const BookProduct({
    required this.id,
    required this.judul,
    required this.penerbit,
    required this.harga,
  });
  final String id;
  final String judul;
  final String penerbit;
  final int harga;

  FavoriteBook toFavorite() =>
      FavoriteBook(id: id, judul: judul, penerbit: penerbit, harga: harga);
}

const catalog = <BookProduct>[
  BookProduct(
    id: 'cerita-priangan',
    judul: 'Cerita dari Priangan',
    penerbit: 'Pustaka Sunda',
    harga: 78000,
  ),
  BookProduct(
    id: 'ruang-kota',
    judul: 'Ruang Kota Berkelanjutan',
    penerbit: 'Aksara Kota',
    harga: 92000,
  ),
  BookProduct(
    id: 'kisah-tatar-sunda',
    judul: 'Kisah di Tatar Sunda',
    penerbit: 'Pustaka Sunda',
    harga: 68000,
  ),
];

String rupiah(int value) {
  final formatted = value.toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
    (match) => '${match[1]}.',
  );
  return 'Rp$formatted';
}

class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key, required this.onOrder});
  final ValueChanged<BookProduct> onOrder;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: HiveHelper.instance.box.listenable(),
    builder: (context, box, _) {
      final favoriteIds = box.keys.map((key) => key.toString()).toSet();
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Katalog Buku',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const Text('Pilihan buku dari penerbit anggota IKAPI Jawa Barat'),
          const SizedBox(height: 12),
          for (final book in catalog)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(child: Icon(Icons.menu_book)),
                      title: Text(book.judul),
                      subtitle: Text('${book.penerbit}\n${rupiah(book.harga)}'),
                      isThreeLine: true,
                      trailing: IconButton(
                        tooltip: favoriteIds.contains(book.id)
                            ? 'Hapus dari favorit'
                            : 'Simpan ke favorit',
                        onPressed: () async {
                          if (favoriteIds.contains(book.id)) {
                            await HiveHelper.instance.remove(book.id);
                          } else {
                            await HiveHelper.instance.save(book.toFavorite());
                          }
                        },
                        icon: Icon(
                          favoriteIds.contains(book.id)
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: favoriteIds.contains(book.id)
                              ? Colors.red
                              : null,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => onOrder(book),
                        icon: const Icon(Icons.shopping_bag_outlined),
                        label: const Text('Pesan buku'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
}

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: HiveHelper.instance.box.listenable(),
    builder: (context, box, _) {
      final books = HiveHelper.instance.readAll();
      if (books.isEmpty) {
        return const Center(
          child: Text('Belum ada buku favorit. Pilih ikon hati di katalog.'),
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: books.length,
        itemBuilder: (context, index) {
          final book = books[index];
          return Dismissible(
            key: ValueKey(book.id),
            direction: DismissDirection.endToStart,
            background: Container(
              color: Colors.red.shade100,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              child: const Icon(Icons.delete_outline),
            ),
            onDismissed: (_) => HiveHelper.instance.remove(book.id),
            child: Card(
              child: ListTile(
                leading: const Icon(Icons.favorite, color: Colors.red),
                title: Text(book.judul),
                subtitle: Text(book.penerbit),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(rupiah(book.harga)),
                    IconButton(
                      tooltip: 'Hapus dari favorit',
                      onPressed: () => HiveHelper.instance.remove(book.id),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

class OrderHistoryPage extends StatefulWidget {
  const OrderHistoryPage({super.key});
  @override
  State<OrderHistoryPage> createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends State<OrderHistoryPage> {
  late Future<List<OrderRecord>> _rows;

  @override
  void initState() {
    super.initState();
    _rows = DatabaseHelper.instance.readAll();
  }

  void _reload() {
    final future = DatabaseHelper.instance.readAll();
    setState(() {
      _rows = future;
    });
  }

  Future<void> _edit(OrderRecord row) async {
    final input = TextEditingController(text: '${row.totalItem}');
    final count = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ubah jumlah pesanan'),
        content: TextField(
          controller: input,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Jumlah'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, int.tryParse(input.text)),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (count == null || count < 1) return;
    await DatabaseHelper.instance.updateCount(row.id!, count);
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<OrderRecord>>(
    future: _rows,
    builder: (context, snapshot) {
      if (!snapshot.hasData)
        return const Center(child: CircularProgressIndicator());
      final rows = snapshot.data!;
      if (rows.isEmpty) return const Center(child: Text('Belum ada pesanan.'));
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: rows.length,
        itemBuilder: (context, index) {
          final row = rows[index];
          return Dismissible(
            key: ValueKey(row.id),
            direction: DismissDirection.endToStart,
            background: Container(
              color: Colors.red.shade100,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              child: const Icon(Icons.delete_outline),
            ),
            onDismissed: (_) async {
              await DatabaseHelper.instance.delete(row.id!);
              _reload();
            },
            child: Card(
              child: ListTile(
                onTap: () => _edit(row),
                leading: const Icon(Icons.receipt_long_outlined),
                title: Text(row.judul),
                subtitle: Text(
                  row.waktu.replaceFirst('T', ' ').substring(0, 19),
                ),
                trailing: Text('${row.totalItem} item'),
              ),
            ),
          );
        },
      );
    },
  );
}
