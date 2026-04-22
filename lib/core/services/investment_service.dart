import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:makit/features/investments/models/investment_model.dart';

class InvestmentService {
  final CollectionReference _investmentCollection =
      FirebaseFirestore.instance.collection('investments');

  Future<void> addInvestment(Investment investment) async {
    await _investmentCollection.add(investment.toMap());
  }

  Stream<List<Investment>> streamInvestmentsByFarmer(String ownerId) {
    return _investmentCollection
        .where('ownerId', isEqualTo: ownerId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              data['id'] = doc.id; // add document id to map
              return Investment.fromMap(data);
            }).toList());
  }

  Future<void> updateInvestment(Investment investment) async {
    await _investmentCollection.doc(investment.id).update(investment.toMap());
  }

  Future<void> deleteInvestment(String id) async {
    await _investmentCollection.doc(id).delete();
  }
}
