/// UAE banks for payout suggestions. Logos come from each bank's site icon.
class UaeBank {
  const UaeBank(this.name, this.domain);

  final String name;
  final String domain;

  String get logoUrl =>
      'https://www.google.com/s2/favicons?domain=$domain&sz=64';
}

const List<UaeBank> kUaeBanks = [
  UaeBank('Emirates NBD', 'emiratesnbd.com'),
  UaeBank('First Abu Dhabi Bank (FAB)', 'bankfab.com'),
  UaeBank('Abu Dhabi Commercial Bank (ADCB)', 'adcb.com'),
  UaeBank('Dubai Islamic Bank', 'dib.ae'),
  UaeBank('Mashreq', 'mashreq.com'),
  UaeBank('Abu Dhabi Islamic Bank (ADIB)', 'adib.ae'),
  UaeBank('Commercial Bank of Dubai (CBD)', 'cbd.ae'),
  UaeBank('RAKBANK', 'rakbank.ae'),
  UaeBank('Emirates Islamic', 'emiratesislamic.ae'),
  UaeBank('Ajman Bank', 'ajmanbank.ae'),
  UaeBank('Sharjah Islamic Bank', 'sib.ae'),
  UaeBank('National Bank of Fujairah (NBF)', 'nbf.ae'),
  UaeBank('United Arab Bank', 'uab.ae'),
  UaeBank('Commercial Bank International (CBI)', 'cbiuae.com'),
  UaeBank('Al Hilal Bank', 'alhilalbank.ae'),
  UaeBank('National Bank of Umm Al Qaiwain', 'nbq.ae'),
  UaeBank('Invest Bank', 'investbank.ae'),
  UaeBank('Al Masraf', 'almasraf.ae'),
  UaeBank('HSBC UAE', 'hsbc.ae'),
  UaeBank('Citibank UAE', 'citibank.ae'),
  UaeBank('Standard Chartered UAE', 'sc.com'),
  UaeBank('Wio Bank', 'wio.io'),
  UaeBank('Liv. by Emirates NBD', 'liv.me'),
  UaeBank('Mbank', 'mbank.ae'),
];

/// ISO 13616 IBAN check (mod-97). UAE: AE + 21 digits.
bool isValidIban(String raw) {
  final iban = raw.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
  if (!RegExp(r'^[A-Z]{2}\d{2}[A-Z0-9]{11,30}$').hasMatch(iban)) return false;
  if (iban.startsWith('AE') && !RegExp(r'^AE\d{21}$').hasMatch(iban)) {
    return false;
  }
  final moved = iban.substring(4) + iban.substring(0, 4);
  var rem = 0;
  for (final c in moved.codeUnits) {
    final v = c >= 65 ? (c - 55).toString() : String.fromCharCode(c);
    for (final d in v.codeUnits) {
      rem = (rem * 10 + (d - 48)) % 97;
    }
  }
  return rem == 1;
}

/// Emirates ID: 15 digits starting with 784.
bool isValidEmiratesId(String raw) =>
    RegExp(r'^784\d{12}$').hasMatch(raw.replaceAll(RegExp(r'\D'), ''));
