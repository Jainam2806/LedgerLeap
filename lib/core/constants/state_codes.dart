/// GST state codes (first two digits of a GSTIN) mapped to state names.
/// Source: standard GST state-code list published by GSTN.
class StateCodes {
  StateCodes._();

  static const Map<String, String> codeToName = {
    '01': 'Jammu & Kashmir',
    '02': 'Himachal Pradesh',
    '03': 'Punjab',
    '04': 'Chandigarh',
    '05': 'Uttarakhand',
    '06': 'Haryana',
    '07': 'Delhi',
    '08': 'Rajasthan',
    '09': 'Uttar Pradesh',
    '10': 'Bihar',
    '11': 'Sikkim',
    '12': 'Arunachal Pradesh',
    '13': 'Nagaland',
    '14': 'Manipur',
    '15': 'Mizoram',
    '16': 'Tripura',
    '17': 'Meghalaya',
    '18': 'Assam',
    '19': 'West Bengal',
    '20': 'Jharkhand',
    '21': 'Odisha',
    '22': 'Chhattisgarh',
    '23': 'Madhya Pradesh',
    '24': 'Gujarat',
    '26': 'Dadra & Nagar Haveli and Daman & Diu',
    '27': 'Maharashtra',
    '29': 'Karnataka',
    '30': 'Goa',
    '31': 'Lakshadweep',
    '32': 'Kerala',
    '33': 'Tamil Nadu',
    '34': 'Puducherry',
    '35': 'Andaman & Nicobar Islands',
    '36': 'Telangana',
    '37': 'Andhra Pradesh',
    '38': 'Ladakh',
    '96': 'Foreign Country',
    '97': 'Other Territory',
  };

  /// Codes treated as outside India for tax purposes (always IGST).
  static const Set<String> exportCodes = {'96', '97'};

  static String? nameOf(String code) => codeToName[code];

  static bool isValid(String code) => codeToName.containsKey(code);

  /// Sorted list for dropdowns: [MapEntry(code, name)].
  static List<MapEntry<String, String>> get entries =>
      codeToName.entries.toList()..sort((a, b) => a.value.compareTo(b.value));
}
