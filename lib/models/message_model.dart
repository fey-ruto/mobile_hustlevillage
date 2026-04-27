class MessageModel {
  final String  id;
  final String  conversationId;
  final String  senderId;
  final String  senderName;
  final String  text;
  final String  type;
  final bool    read;
  final DateTime? createdAt;

  const MessageModel({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.type,
    required this.read,
    this.createdAt,
  });

  bool get isText    => type == 'text';
  bool get isImage   => type == 'image';
  bool get isService => type == 'service';

  factory MessageModel.fromMap(Map<String, dynamic> map, String docId) {
    return MessageModel(
      id:             docId,
      conversationId: map['conversationId'] as String? ?? '',
      senderId:       map['senderId']       as String? ?? '',
      senderName:     map['senderName']     as String? ?? '',
      text:           map['text']           as String? ?? '',
      type:           map['type']           as String? ?? 'text',
      read:           map['read']           as bool?   ?? false,
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as dynamic).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'conversationId': conversationId,
      'senderId':       senderId,
      'senderName':     senderName,
      'text':           text,
      'type':           type,
      'read':           read,
    };
  }
}