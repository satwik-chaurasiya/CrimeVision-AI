import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/case_access.dart';
import '../services/fusion_mapper.dart';
import '../services/python_worker_client.dart';

/// Generates forensic PDF intelligence reports for authorized cases.
class ReportEndpoint extends Endpoint {
  /// Generate and return PDF report bytes for an authorized case.
  Future<ByteData> generatePdfReport(Session session, String caseUid) async {
    final record = await CaseAccess.authorizeCase(session, caseUid);
    final evidence = await EvidenceItem.db.find(
      session,
      where: (t) => t.caseUid.equals(caseUid),
      orderBy: (t) => t.createdAt,
    );
    final bundle = FusionMapper.toPythonBundle(
      caseRecord: record,
      evidence: evidence,
    );

    final worker = PythonWorkerClient.forSession(session);
    final pdfBytes = await worker.generatePdfReport(bundle);
    return ByteData.sublistView(pdfBytes);
  }
}
