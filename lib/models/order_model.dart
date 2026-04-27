class OrderModel {
  final String  id;
  final String  serviceId;
  final String  serviceName;
  final String  sellerId;
  final String  sellerName;
  final String  buyerId;
  final String  buyerName;
  final int     amount;
  final int     serviceFee;
  final int     total;
  final String  package;
  final String  delivery;
  final String  status;
  final String  paymentMethod;
  final String? txnId;
  final DateTime? createdAt;

  const OrderModel({
    required this.id,
    required this.serviceId,
    required this.serviceName,
    required this.sellerId,
    required this.sellerName,
    required this.buyerId,
    required this.buyerName,
    required this.amount,
    required this.serviceFee,
    required this.total,
    required this.package,
    required this.delivery,
    required this.status,
    required this.paymentMethod,
    this.txnId,
    this.createdAt,
  });

  String get formattedTotal    => 'GH₵${total.toStringAsFixed(0)}';
  String get formattedAmount   => 'GH₵${amount.toStringAsFixed(0)}';

  bool get isPending    => status == 'pending';
  bool get isInProgress => status == 'in_progress';
  bool get isCompleted  => status == 'completed';
  bool get isCancelled  => status == 'cancelled';

  factory OrderModel.fromMap(Map<String, dynamic> map, String docId) {
    return OrderModel(
      id:            docId,
      serviceId:     map['serviceId']     as String? ?? '',
      serviceName:   map['serviceName']   as String? ?? '',
      sellerId:      map['sellerId']      as String? ?? '',
      sellerName:    map['sellerName']    as String? ?? '',
      buyerId:       map['buyerId']       as String? ?? '',
      buyerName:     map['buyerName']     as String? ?? '',
      amount:        map['amount']        as int?    ?? 0,
      serviceFee:    map['serviceFee']    as int?    ?? 0,
      total:         map['total']         as int?    ?? 0,
      package:       map['package']       as String? ?? 'Standard',
      delivery:      map['delivery']      as String? ?? '5-10 days',
      status:        map['status']        as String? ?? 'pending',
      paymentMethod: map['paymentMethod'] as String? ?? '',
      txnId:         map['txnId']         as String?,
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as dynamic).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'serviceId':     serviceId,
      'serviceName':   serviceName,
      'sellerId':      sellerId,
      'sellerName':    sellerName,
      'buyerId':       buyerId,
      'buyerName':     buyerName,
      'amount':        amount,
      'serviceFee':    serviceFee,
      'total':         total,
      'package':       package,
      'delivery':      delivery,
      'status':        status,
      'paymentMethod': paymentMethod,
      'txnId':         txnId,
    };
  }
}