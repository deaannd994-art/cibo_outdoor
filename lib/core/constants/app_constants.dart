/// Konstanta informasi toko, pembayaran, dan kredensial uji coba Cibo Outdoor.
class AppConstants {
  AppConstants._();

  static const String appName = 'Cibo Outdoor';
  static const String tagline = 'Sewa Perlengkapan Gunung & Kemah';
  static const String storeCity = 'Kuningan';
  static const String storeAddress =
      'Jl. Cirendang-Cigugur, Kec. Cigugur, Kabupaten Kuningan';
  static const String storeHours = 'Buka setiap hari • 06.00–21.00 WIB';
  static const String storePickupRule =
      'Bawa identitas asli (KTP, Kartu Pelajar, Kartu Mahasiswa, SIM, atau identitas resmi lainnya) saat pengambilan. Identitas dikembalikan setelah alat dikembalikan.';

  // Pembayaran
  static const String bankName = 'Transfer Bank BRI';
  static const String bankAccountNumber = '4315987654329182';
  static const String bankAccountHolder = 'a.n. Cibo Outdoor';
  static const String qrisMerchantName = 'QRIS Cibo Outdoor';
  static const String qrisNmid = 'NMID: ID1026043159876';
  static const int defaultDeposit = 100000;

  // Kredensial demo (terdokumentasi untuk pengujian)
  static const String demoUserEmail = 'bagas.pratama@gmail.com';
  static const String demoUserPassword = 'password123';
  static const String demoAdminEmail = 'staf.kuningan@cibo.id';
  static const String demoAdminPassword = 'admin123';
  static const String demoAdminName = 'Petugas Shift Pagi';
  static const String demoAdminId = 'staf.kuningan';

  // Kategori produk
  static const List<String> productCategories = <String>[
    'Tenda',
    'Carrier',
    'Sleeping Bag',
    'Kompor',
    'Sepatu',
    'Jaket',
    'Aksesori',
  ];

  // Jenis identitas resmi
  static const List<String> identityTypes = <String>[
    'KTP',
    'Kartu Pelajar',
    'Kartu Mahasiswa',
    'SIM',
    'Lainnya',
  ];
}
