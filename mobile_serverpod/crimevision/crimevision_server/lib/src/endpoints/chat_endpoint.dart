import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/case_access.dart';
import '../services/fusion_mapper.dart';
import '../services/python_worker_client.dart';

/// Grounded persistent AI forensic chat endpoint for investigators.
class ChatEndpoint extends Endpoint {
  static const _allowedModes = {'all', 'video', 'image', 'audio'};

  /// Return persistent chat history for an authorized case.
  Future<List<ChatMessage>> getHistory(
    Session session,
    String caseUid,
  ) async {
    await CaseAccess.authorizeCase(session, caseUid);
    return ChatMessage.db.find(
      session,
      where: (t) => t.caseUid.equals(caseUid),
      orderBy: (t) => t.id,
    );
  }

  /// Submit a forensic question grounded in case evidence and persist both turns.
  Future<ChatReplyDto> sendMessage(
    Session session,
    String caseUid,
    String message, {
    String mode = 'all',
  }) async {
    final record = await CaseAccess.authorizeCase(session, caseUid);
    final cleanMsg = message.trim();
    if (cleanMsg.isEmpty) {
      throw Exception('Message text is required');
    }
    if (cleanMsg.length > 2000) {
      throw Exception('Message text exceeds 2000 characters');
    }
    final cleanMode = _allowedModes.contains(mode) ? mode : 'all';

    await ChatMessage.db.insertRow(
      session,
      ChatMessage(
        caseUid: caseUid,
        role: 'user',
        content: cleanMsg,
        citations: const [],
        createdAt: DateTime.now().toUtc(),
      ),
    );

    final evidence = await EvidenceItem.db.find(
      session,
      where: (t) => t.caseUid.equals(caseUid),
      orderBy: (t) => t.createdAt,
    );
    final historyRows = await getHistory(session, caseUid);
    final bundle = FusionMapper.toPythonBundle(
      caseRecord: record,
      evidence: evidence,
    );

    final worker = PythonWorkerClient.forSession(session);
    final res = await worker.askChat(
      bundle: bundle,
      message: cleanMsg,
      mode: cleanMode,
      history: historyRows
          .map((m) => {'role': m.role, 'content': m.content})
          .toList(),
    );

    final replyText = res['content']?.toString() ??
        'Information not found in case evidence.';
    final citations = (res['citations'] as List? ?? [])
        .map((e) => e.toString())
        .toList();

    final assistantMsg = await ChatMessage.db.insertRow(
      session,
      ChatMessage(
        caseUid: caseUid,
        role: 'assistant',
        content: replyText,
        citations: citations,
        createdAt: DateTime.now().toUtc(),
      ),
    );

    final updatedHistory = await getHistory(session, caseUid);
    return ChatReplyDto(reply: assistantMsg, history: updatedHistory);
  }

  /// Clear all chat turns for an authorized case.
  Future<bool> clearHistory(Session session, String caseUid) async {
    await CaseAccess.authorizeCase(session, caseUid);
    await ChatMessage.db.deleteWhere(
      session,
      where: (t) => t.caseUid.equals(caseUid),
    );
    return true;
  }
}
