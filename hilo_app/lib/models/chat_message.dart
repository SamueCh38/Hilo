enum Sender { user, hilo }

class ChatMessage {
  final Sender sender;
  final String text;
  final bool canSave; // ¿se le ofrece guardar como tutorial?
  final String? suggestedTitle;
  bool saved;
  bool dismissed;

  ChatMessage({
    required this.sender,
    required this.text,
    this.canSave = false,
    this.suggestedTitle,
    this.saved = false,
    this.dismissed = false,
  });
}
