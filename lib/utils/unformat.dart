// Remove formatação de telefone: "(11) 9999-9999" -> "1199999999"
String removePhoneFormat(String phone) {
  return phone.replaceAll(RegExp(r'[^\d]'), ''); // Remove tudo que não é número
}

// Remove formatação de CPF: "123.456.789-00" -> "12345678900"
// IMPORTANTE: Backend espera CPF sem formatação 
String removeCpfFormat(String cpf) {
  return cpf.replaceAll(RegExp(r'[^\d]'), ''); // Remove pontos e traço, deixa só números
}

// Remove formatação de CEP: "12345-678" -> "12345678"
// IMPORTANTE: Backend espera CEP sem formatação 
String removeCepFormat(String cep) {
  return cep.replaceAll(RegExp(r'[^\d]'), ''); // Remove traço, deixa só números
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