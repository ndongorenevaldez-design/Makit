class Investment {
  final String id;
  final String title;
  final String imageUrl;
  final double amount;
  final double rateOfReturn;
  final int durationMonths;
  final String description;
  final String ownerId;

  Investment({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.amount,
    required this.rateOfReturn,
    required this.durationMonths,
    required this.description,
    required this.ownerId,
  });

  factory Investment.fromMap(Map<String, dynamic> map) {
    return Investment(
      id: map['id'] as String,
      title: map['title'] as String,
      imageUrl: map['imageUrl'] as String,
      amount: (map['amount'] as num).toDouble(),
      rateOfReturn: (map['rateOfReturn'] as num).toDouble(),
      durationMonths: map['durationMonths'] as int,
      description: map['description'] as String,
      ownerId: map['ownerId'] as String,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'imageUrl': imageUrl,
        'amount': amount,
        'rateOfReturn': rateOfReturn,
        'durationMonths': durationMonths,
        'description': description,
        'ownerId': ownerId,
      };
}
