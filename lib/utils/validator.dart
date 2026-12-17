import '../variant.dart';

String? validatePatientName(String? v) {
  if (v == null || v.trim().isEmpty) {
    return 'Enter the patient name';
  }
  return null;
}

String? validatePhone(String? v) {
  if (v == null || v.trim().isEmpty) {
    return 'Enter a phone number';
  }
  final phone = v.trim();
  final isElevenDigits = RegExp(r'^\d{11}$').hasMatch(phone);
  if (!isElevenDigits || !phone.startsWith(phonePrefix)) {
    return 'Phone must be 11 digits starting with $phonePrefix';
  }
  return null;
}

String? validateDate(String? v) {
  if (v == null || !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(v.trim())) {
    return 'Choose a date';
  }
  return null;
}

String? validateTime(String? v) {
  if (v == null || !RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(v.trim())) {
    return 'Choose a time';
  }
  return null;
}