import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Contact inquiry endpoint persisted in PostgreSQL.
class ContactEndpoint extends Endpoint {
  Future<ContactSubmission> submitContact(
    Session session,
    String name,
    String email,
    String subject,
    String message,
  ) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();
    final cleanMsg = message.trim();
    if (cleanName.length < 2 || cleanMsg.length < 10 || !cleanEmail.contains('@')) {
      throw Exception('Valid name, email, and message (>= 10 chars) are required');
    }

    return ContactSubmission.db.insertRow(
      session,
      ContactSubmission(
        name: cleanName,
        email: cleanEmail,
        subject: subject.trim().isEmpty ? 'General Inquiry' : subject.trim(),
        message: cleanMsg,
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }
}
