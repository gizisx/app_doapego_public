// Remove formatação de telefone: "(11) 9999-9999" -> "1199999999"
String removePhoneFormat(String phone) {
  return phone.replaceAll(RegExp(r'[^\d]'), '');
}

// Formatar telefone para exibição: "11999999999" -> "(11) 99999-9999"
String formatPhoneDisplay(String phone) {
  if (phone.length == 11) {
    return '(${phone.substring(0, 2)}) ${phone.substring(2, 7)}-${phone.substring(7)}';
  } else if (phone.length == 10) {
    return '(${phone.substring(0, 2)}) ${phone.substring(2, 6)}-${phone.substring(6)}';
  }
  return phone;
}