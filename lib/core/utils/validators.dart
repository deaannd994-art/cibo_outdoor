/// Validator formulir berbahasa Indonesia.
class AppValidators {
  AppValidators._();

  static String? requiredField(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi.';
    }
    return null;
  }

  static String? emailOrPhone(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Masukkan email atau nomor HP terdaftar.';
    }
    final isEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed);
    final isPhone = RegExp(r'^(\+62|62|0)8[0-9]{7,13}$')
        .hasMatch(trimmed.replaceAll(RegExp(r'[\s\-]'), ''));
    if (!isEmail && !isPhone) {
      return 'Format email atau nomor HP belum valid. Contoh: nama@email.com';
    }
    return null;
  }

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Email wajib diisi.';
    final isEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed);
    if (!isEmail) {
      return 'Format email belum lengkap. Contoh: nama@email.com';
    }
    return null;
  }

  static String? phone(String? value) {
    final trimmed = (value ?? '').replaceAll(RegExp(r'[\s\-]'), '');
    if (trimmed.isEmpty) return 'Nomor WhatsApp wajib diisi.';
    if (!RegExp(r'^(\+62|62|0)8[0-9]{7,13}$').hasMatch(trimmed)) {
      return 'Masukkan nomor WhatsApp Indonesia yang valid.';
    }
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Kata sandi wajib diisi.';
    if (v.length < 6) return 'Kata sandi minimal 6 karakter.';
    return null;
  }

  static String? positiveInt(String? value, String label) {
    final cleaned = (value ?? '').replaceAll('.', '').trim();
    final parsed = int.tryParse(cleaned);
    if (parsed == null || parsed <= 0) {
      return '$label harus berupa angka lebih dari 0.';
    }
    return null;
  }
}
