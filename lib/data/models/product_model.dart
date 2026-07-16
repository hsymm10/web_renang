class ProductModel {
  final int? id;
  final String nama;
  final String kategori;
  final double hargaBeli;
  final double hargaJual;
  final int stok;
  final String? foto;

  ProductModel({
    this.id,
    required this.nama,
    required this.kategori,
    required this.hargaBeli,
    required this.hargaJual,
    required this.stok,
    this.foto,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'kategori': kategori,
      'hargaBeli': hargaBeli,
      'hargaJual': hargaJual,
      'stok': stok,
      'foto': foto,
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'],
      nama: map['nama'] ?? '',
      kategori: map['kategori'] ?? '',
      hargaBeli: (map['hargaBeli'] ?? 0).toDouble(),
      hargaJual: (map['hargaJual'] ?? 0).toDouble(),
      stok: map['stok'] ?? 0,
      foto: map['foto'],
    );
  }

  ProductModel copyWith({
    int? id,
    String? nama,
    String? kategori,
    double? hargaBeli,
    double? hargaJual,
    int? stok,
    String? foto,
  }) {
    return ProductModel(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      kategori: kategori ?? this.kategori,
      hargaBeli: hargaBeli ?? this.hargaBeli,
      hargaJual: hargaJual ?? this.hargaJual,
      stok: stok ?? this.stok,
      foto: foto ?? this.foto,
    );
  }
}

class SaleModel {
  final int? id;
  final int productId;
  final String productName;
  final int jumlah;
  final double totalHarga;
  final DateTime tanggal;

  SaleModel({
    this.id,
    required this.productId,
    required this.productName,
    required this.jumlah,
    required this.totalHarga,
    required this.tanggal,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productId': productId,
      'productName': productName,
      'jumlah': jumlah,
      'totalHarga': totalHarga,
      'tanggal': tanggal.toIso8601String(),
    };
  }

  factory SaleModel.fromMap(Map<String, dynamic> map) {
    return SaleModel(
      id: map['id'],
      productId: map['productId'] ?? 0,
      productName: map['productName'] ?? '',
      jumlah: map['jumlah'] ?? 0,
      totalHarga: (map['totalHarga'] ?? 0).toDouble(),
      tanggal: map['tanggal'] != null
          ? DateTime.parse(map['tanggal'])
          : DateTime.now(),
    );
  }
}
