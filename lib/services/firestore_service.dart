import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/service_model.dart';
import '../models/order_model.dart';
import '../models/message_model.dart';
import '../models/review_model.dart';

class FirestoreService {
  final _db = FirebaseFirestore.instance;

  // ── Collections ───────────────────────────────────────────────────────────
  CollectionReference get _users    => _db.collection('users');
  CollectionReference get _services => _db.collection('services');
  CollectionReference get _orders   => _db.collection('orders');
  CollectionReference get _messages => _db.collection('messages');
  CollectionReference get _reviews  => _db.collection('reviews');

  // ════════════════════════════════════════════════════════════════════════════
  // USERS
  // ════════════════════════════════════════════════════════════════════════════

  // Get single user
  Future<UserModel?> getUser(String uid) async {
    final doc = await _users.doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromMap(doc.data() as Map<String, dynamic>);
  }

  // Stream single user
  Stream<UserModel?> streamUser(String uid) {
    return _users.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromMap(doc.data() as Map<String, dynamic>);
    });
  }

  // Get all users (admin)
  Stream<List<UserModel>> streamAllUsers() {
    return _users
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => UserModel.fromMap(
                  doc.data() as Map<String, dynamic>,
                ))
            .toList());
  }

  // Get hustlers only
  Stream<List<UserModel>> streamHustlers() {
    return _users
        .where('role', isEqualTo: 'hustler')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => UserModel.fromMap(
                  doc.data() as Map<String, dynamic>,
                ))
            .toList());
  }

  // Update user
  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _users.doc(uid).update(data);
  }

  // Ban user
  Future<void> banUser(String uid) async {
    await _users.doc(uid).update({'status': 'banned'});
  }

  // Verify user
  Future<void> verifyUser(String uid) async {
    await _users.doc(uid).update({'verified': true});
  }

  // ════════════════════════════════════════════════════════════════════════════
  // SERVICES
  // ════════════════════════════════════════════════════════════════════════════

  // Stream all active services
  Stream<List<ServiceModel>> streamServices({String? category}) {
    Query query = _services.where('active', isEqualTo: true);
    if (category != null && category != 'All') {
      query = query.where('category', isEqualTo: category);
    }
    return query.snapshots().map((snap) {
      final list = snap.docs
          .map((doc) => ServiceModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
      list.sort((a, b) =>
          (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
      return list;
    });
  }

  // Get single service
  Future<ServiceModel?> getService(String serviceId) async {
    final doc = await _services.doc(serviceId).get();
    if (!doc.exists) return null;
    return ServiceModel.fromMap(
      doc.data() as Map<String, dynamic>,
      doc.id,
    );
  }

  // Stream services by seller
  Stream<List<ServiceModel>> streamSellerServices(String sellerId) {
    return _services
        .where('sellerId', isEqualTo: sellerId)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => ServiceModel.fromMap(
                  doc.data() as Map<String, dynamic>,
                  doc.id,
                ))
            .toList());
  }

  // Add service
  Future<String> addService(ServiceModel service) async {
    final ref = await _services.add({
      ...service.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    if (service.sellerId.isNotEmpty) {
      await _users.doc(service.sellerId).update({
        'services': FieldValue.increment(1),
      });
    }
    return ref.id;
  }

  // Update service
  Future<void> updateService(
    String serviceId,
    Map<String, dynamic> data,
  ) async {
    await _services.doc(serviceId).update(data);
  }

  // Delete service
  Future<void> deleteService(String serviceId) async {
    await _services.doc(serviceId).update({'active': false});
  }

  // ════════════════════════════════════════════════════════════════════════════
  // ORDERS
  // ════════════════════════════════════════════════════════════════════════════

  // Create order
  Future<String> createOrder(OrderModel order) async {
    final ref = await _orders.add({
      ...order.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  // Stream buyer orders
  Stream<List<OrderModel>> streamBuyerOrders(String buyerId) {
    return _orders
        .where('buyerId', isEqualTo: buyerId)
        .snapshots()
        .map((snap) {
          final list = snap.docs
              .map((doc) => OrderModel.fromMap(
                    doc.data() as Map<String, dynamic>,
                    doc.id,
                  ))
              .toList();
          list.sort((a, b) =>
              (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
          return list;
        });
  }

  // Stream seller orders
  Stream<List<OrderModel>> streamSellerOrders(String sellerId) {
    return _orders
        .where('sellerId', isEqualTo: sellerId)
        .snapshots()
        .map((snap) {
          final list = snap.docs
              .map((doc) => OrderModel.fromMap(
                    doc.data() as Map<String, dynamic>,
                    doc.id,
                  ))
              .toList();
          list.sort((a, b) =>
              (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
          return list;
        });
  }

  // Update order status — also bumps seller stats when completed
  Future<void> updateOrderStatus(String orderId, String status) async {
    await _orders.doc(orderId).update({'status': status});

    if (status == 'completed') {
      final snap = await _orders.doc(orderId).get();
      final data = snap.data() as Map<String, dynamic>?;
      if (data != null) {
        final sellerId = data['sellerId'] as String? ?? '';
        final total    = data['total']    as int?    ?? 0;
        if (sellerId.isNotEmpty) {
          await _users.doc(sellerId).update({
            'completed': FieldValue.increment(1),
            'earned':    FieldValue.increment(total),
          });
        }
      }
    }
  }

  // ════════════════════════════════════════════════════════════════════════════
  // MESSAGES
  // ════════════════════════════════════════════════════════════════════════════

  // Stream messages for a conversation
  Stream<List<MessageModel>> streamMessages(String conversationId) {
    return _messages
        .where('conversationId', isEqualTo: conversationId)
        .snapshots()
        .map((snap) {
          final list = snap.docs
              .map((doc) => MessageModel.fromMap(
                    doc.data() as Map<String, dynamic>,
                    doc.id,
                  ))
              .toList();
          list.sort((a, b) =>
              (a.createdAt ?? DateTime(0)).compareTo(b.createdAt ?? DateTime(0)));
          return list;
        });
  }

  // Send message
  Future<void> sendMessage(MessageModel message) async {
    await _messages.add({
      ...message.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Mark messages as read
  Future<void> markMessagesRead(String conversationId, String userId) async {
    final snap = await _messages
        .where('conversationId', isEqualTo: conversationId)
        .where('senderId', isNotEqualTo: userId)
        .where('read', isEqualTo: false)
        .get();

    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {'read': true});
    }
    await batch.commit();
  }

  // ════════════════════════════════════════════════════════════════════════════
  // REVIEWS
  // ════════════════════════════════════════════════════════════════════════════

  // Stream reviews for a service
  Stream<List<ReviewModel>> streamReviews(String serviceId) {
    return _reviews
        .where('serviceId', isEqualTo: serviceId)
        .snapshots()
        .map((snap) {
          final list = snap.docs
              .map((doc) => ReviewModel.fromMap(
                    doc.data() as Map<String, dynamic>,
                    doc.id,
                  ))
              .toList();
          list.sort((a, b) =>
              (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
          return list;
        });
  }

  // Returns true if this buyer already reviewed this specific order
  Future<bool> hasReviewed(String orderId, String reviewerId) async {
    final snap = await _reviews
        .where('orderId',    isEqualTo: orderId)
        .where('reviewerId', isEqualTo: reviewerId)
        .limit(1)
        .get();
    return snap.docs.isNotEmpty;
  }

  // Add review — updates service rating and seller's user document
  Future<void> addReview(ReviewModel review) async {
    await _reviews.add({
      ...review.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    final reviewsSnap = await _reviews
        .where('serviceId', isEqualTo: review.serviceId)
        .get();

    final totalRating = reviewsSnap.docs.fold<double>(
      0,
      (acc, doc) =>
          acc + ((doc.data() as Map<String, dynamic>)['rating'] as num).toDouble(),
    );

    final avgRating   = totalRating / reviewsSnap.docs.length;
    final reviewCount = reviewsSnap.docs.length;

    await _services.doc(review.serviceId).update({
      'rating':  avgRating,
      'reviews': reviewCount,
    });

    // Mirror rating onto the seller's user document
    final serviceSnap = await _services.doc(review.serviceId).get();
    final sellerId =
        (serviceSnap.data() as Map<String, dynamic>?)?['sellerId'] as String? ?? '';
    if (sellerId.isNotEmpty) {
      await _users.doc(sellerId).update({
        'rating':  avgRating,
        'reviews': reviewCount,
      });
    }
  }

  // ════════════════════════════════════════════════════════════════════════════
  // CONVERSATIONS
  // ════════════════════════════════════════════════════════════════════════════

  Stream<List<Map<String, dynamic>>> streamConversations(String userId) {
    return _db
        .collection('conversations')
        .where('participants', arrayContains: userId)
        .snapshots()
        .map((snap) {
          final list = snap.docs
              .map((doc) => {'id': doc.id, ...doc.data()})
              .toList();
          list.sort((a, b) {
            final aTs = a['lastMessageAt'];
            final bTs = b['lastMessageAt'];
            if (aTs == null && bTs == null) return 0;
            if (aTs == null) return 1;
            if (bTs == null) return -1;
            return (bTs as Timestamp).compareTo(aTs as Timestamp);
          });
          return list;
        });
  }

  Future<String> createOrUpdateConversation({
    required String buyerId,
    required String buyerName,
    required String sellerId,
    required String sellerName,
    required String lastMessage,
  }) async {
    final convId = '${buyerId}_$sellerId';
    await _db.collection('conversations').doc(convId).set({
      'id':            convId,
      'participants':  [buyerId, sellerId],
      'buyerId':       buyerId,
      'buyerName':     buyerName,
      'sellerId':      sellerId,
      'sellerName':    sellerName,
      'lastMessage':   lastMessage,
      'lastMessageAt': FieldValue.serverTimestamp(),
      'unreadCount':   0,
    }, SetOptions(merge: true));
    return convId;
  }

  // ════════════════════════════════════════════════════════════════════════════
  // ADMIN
  // ════════════════════════════════════════════════════════════════════════════

  // Get platform stats
  Future<Map<String, dynamic>> getPlatformStats() async {
    final hustlers = await _users
        .where('role', isEqualTo: 'hustler')
        .count()
        .get();
    final buyers = await _users
        .where('role', isEqualTo: 'buyer')
        .count()
        .get();
    final services = await _services
        .where('active', isEqualTo: true)
        .count()
        .get();

    // Compute avg rating across all rated services
    final ratedSnap = await _services
        .where('active', isEqualTo: true)
        .where('reviews', isGreaterThan: 0)
        .get();
    double avgRating = 0.0;
    if (ratedSnap.docs.isNotEmpty) {
      final sum = ratedSnap.docs.fold<double>(
        0,
        (acc, doc) =>
            acc +
            ((doc.data() as Map<String, dynamic>)['rating'] as num? ?? 0)
                .toDouble(),
      );
      avgRating = sum / ratedSnap.docs.length;
    }

    return {
      'totalHustlers': hustlers.count ?? 0,
      'totalBuyers':   buyers.count   ?? 0,
      'totalServices': services.count ?? 0,
      'avgRating':     avgRating,
    };
  }
}