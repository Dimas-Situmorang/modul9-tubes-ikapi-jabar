import 'package:hive_flutter/hive_flutter.dart';

import '../models/favorite_book.dart';

class HiveHelper {
  HiveHelper._();
  static final HiveHelper instance = HiveHelper._();
  static const String boxName = 'bukuFavoritBox';
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(1))
      Hive.registerAdapter(FavoriteBookAdapter());
    if (!Hive.isBoxOpen(boxName)) await Hive.openBox<FavoriteBook>(boxName);
    _initialized = true;
  }

  Box<FavoriteBook> get box => Hive.box<FavoriteBook>(boxName);
  Future<void> save(FavoriteBook book) => box.put(book.id, book);
  Future<void> remove(String id) => box.delete(id);

  List<FavoriteBook> readAll() {
    final values = box.values.toList()
      ..sort((a, b) => a.judul.compareTo(b.judul));
    return values;
  }
}
