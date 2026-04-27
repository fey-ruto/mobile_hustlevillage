class ServiceModel {
  final String  id;
  final String  title;
  final String  description;
  final String  category;
  final int     price;
  final int?    expressPrice;
  final String  deliveryStandard;
  final String? deliveryExpress;
  final String  sellerId;
  final String  sellerName;
  final String  university;
  final double  rating;
  final int     reviews;
  final String? portfolio;
  final String? imageUrl;
  final bool    active;
  final DateTime? createdAt;

  const ServiceModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    this.expressPrice,
    required this.deliveryStandard,
    this.deliveryExpress,
    required this.sellerId,
    required this.sellerName,
    required this.university,
    required this.rating,
    required this.reviews,
    this.portfolio,
    this.imageUrl,
    required this.active,
    this.createdAt,
  });

  String get formattedPrice =>
      price == 0 ? 'Price on request' : 'GH₵$price';

  String get formattedExpressPrice =>
      expressPrice != null ? 'GH₵$expressPrice' : '';

  factory ServiceModel.fromMap(Map<String, dynamic> map, String docId) {
    return ServiceModel(
      id:               docId,
      title:            map['title']            as String? ?? '',
      description:      map['description']      as String? ?? '',
      category:         map['category']         as String? ?? '',
      price:            map['price']            as int?    ?? 0,
      expressPrice:     map['expressPrice']     as int?,
      deliveryStandard: map['deliveryStandard'] as String? ?? '5-10 days',
      deliveryExpress:  map['deliveryExpress']  as String?,
      sellerId:         map['sellerId']         as String? ?? '',
      sellerName:       map['sellerName']       as String? ?? '',
      university:       map['university']       as String? ?? '',
      rating:           (map['rating']          as num?    ?? 0).toDouble(),
      reviews:          map['reviews']          as int?    ?? 0,
      portfolio:        map['portfolio']        as String?,
      imageUrl:         map['imageUrl']         as String?,
      active:           map['active']           as bool?   ?? true,
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as dynamic).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title':            title,
      'description':      description,
      'category':         category,
      'price':            price,
      'expressPrice':     expressPrice,
      'deliveryStandard': deliveryStandard,
      'deliveryExpress':  deliveryExpress,
      'sellerId':         sellerId,
      'sellerName':       sellerName,
      'university':       university,
      'rating':           rating,
      'reviews':          reviews,
      'portfolio':        portfolio,
      'imageUrl':         imageUrl,
      'active':           active,
    };
  }
}
