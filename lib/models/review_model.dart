class ReviewModel {
  final String  id;
  final String  serviceId;
  final String  orderId;
  final String  reviewerId;
  final String  reviewerName;
  final int     rating;
  final String  comment;
  final DateTime? createdAt;

  const ReviewModel({
    required this.id,
    required this.serviceId,
    required this.orderId,
    required this.reviewerId,
    required this.reviewerName,
    required this.rating,
    required this.comment,
    this.createdAt,
  });

  factory ReviewModel.fromMap(Map<String, dynamic> map, String docId) {
    return ReviewModel(
      id:           docId,
      serviceId:    map['serviceId']    as String? ?? '',
      orderId:      map['orderId']      as String? ?? '',
      reviewerId:   map['reviewerId']   as String? ?? '',
      reviewerName: map['reviewerName'] as String? ?? '',
      rating:       map['rating']       as int?    ?? 5,
      comment:      map['comment']      as String? ?? '',
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as dynamic).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'serviceId':    serviceId,
      'orderId':      orderId,
      'reviewerId':   reviewerId,
      'reviewerName': reviewerName,
      'rating':       rating,
      'comment':      comment,
    };
  }
}