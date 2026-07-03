class Branch {
  final int id;
  final String name;
  final String? ssid;
  final String? bssid;
  final String? address;

  const Branch({
    required this.id,
    required this.name,
    this.ssid,
    this.bssid,
    this.address,
  });

  factory Branch.fromJson(Map<String, dynamic> j) => Branch(
    id:      j['id'],
    name:    j['name'] ?? '',
    ssid:    j['ssid'],
    bssid:   j['bssid'],
    address: j['address'],
  );
}
