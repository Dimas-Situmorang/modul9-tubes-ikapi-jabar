import 'package:hive/hive.dart';

part 'favorite_book.g.dart';

@HiveType(typeId: 1)
class FavoriteBook extends HiveObject {
  FavoriteBook({
    required this.id,
    required this.judul,
    required this.penerbit,
    required this.harga,
  });

  @HiveField(0)
  late String id;
  @HiveField(1)
  late String judul;
  @HiveField(2)
  late String penerbit;
  @HiveField(3)
  late int harga;
}
