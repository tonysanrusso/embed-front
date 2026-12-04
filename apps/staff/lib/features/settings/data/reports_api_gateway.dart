import 'dart:io';

import 'package:embed_api/embed_api.dart' as dto;

import '../../../core/api/api_client.dart';
import '../../../core/api/branch_directory.dart';
import '../domain/model/activity_entry.dart';
import '../domain/model/clinical_access.dart';
import '../domain/model/report.dart';
import '../domain/port/reports_gateway.dart';
import 'settings_guard.dart';

/// Los informes y el registro de accesos, contra la API de la app.
class ReportsApiGateway implements ReportsGateway {
  const ReportsApiGateway(this._client, this._branches);

  final ApiClient _client;
  final BranchDirectory _branches;

  /// Cuántos accesos se piden de cada vez.
  static const _pageSize = 20;

  static dto.ReportBlock _block(ReportBlock block) => switch (block) {
    ReportBlock.sales => dto.ReportBlock.SALES,
    ReportBlock.professionals => dto.ReportBlock.PROFESSIONALS,
    ReportBlock.agenda => dto.ReportBlock.AGENDA,
    ReportBlock.clients => dto.ReportBlock.CLIENTS,
    ReportBlock.compliance => dto.ReportBlock.COMPLIANCE,
    ReportBlock.cash => dto.ReportBlock.CASH,
  };

  static dto.ReportSpan _span(ReportSpan span) => switch (span) {
    ReportSpan.day => dto.ReportSpan.DAY,
    ReportSpan.week => dto.ReportSpan.WEEK,
    ReportSpan.month => dto.ReportSpan.MONTH,
    ReportSpan.range => dto.ReportSpan.RANGE,
  };

  static ReportUnit _unit(dto.ReportUnit unit) => switch (unit) {
    dto.ReportUnit.MONEY => ReportUnit.money,
    dto.ReportUnit.COUNT => ReportUnit.count,
    dto.ReportUnit.PERCENT => ReportUnit.percent,
    dto.ReportUnit.HOURS => ReportUnit.hours,
    dto.ReportUnit.TEXT => ReportUnit.text,
  };

  @override
  Future<DateTime> today() => guardSettings(() async {
    final now = (await _branches.main()).now();
    return DateTime(now.year, now.month, now.day);
  });

  @override
  Future<Report> report(ReportQuery query) => guardSettings(() async {
    final report = await _client.send(
      (api) => api.getAppReportsApi().getReport(
        block: _block(query.block),
        from: Branch.dateText(query.from),
        to: Branch.dateText(query.to),
        span: _span(query.span),
      ),
    );
    return Report(
      currency: report.currency,
      previousFrom: DateTime.parse(report.previous.from),
      previousTo: DateTime.parse(report.previous.to),
      metrics: [
        for (final metric in report.metrics)
          ReportMetric(
            label: metric.label,
            unit: _unit(metric.unit),
            value: metric.value.toDouble(),
            previous: metric.previous.toDouble(),
            headline: metric.headline,
          ),
      ],
      tables: [
        for (final table in report.tables)
          ReportTable(
            title: table.title,
            columns: [
              for (final column in table.columns)
                (label: column.label, unit: _unit(column.unit)),
            ],
            rows: table.rows,
          ),
      ],
    );
  });

  @override
  Future<String> fetchExport(ReportQuery query) => guardSettings(() async {
    final bytes = await _client.send(
      (api) => api.getAppReportsApi().exportReport(
        block: _block(query.block),
        from: Branch.dateText(query.from),
        to: Branch.dateText(query.to),
        span: _span(query.span),
      ),
    );
    final folder = await Directory.systemTemp.createTemp('embed-report-');
    final path = '${folder.path}${Platform.pathSeparator}informe.xlsx';
    await File(path).writeAsBytes(bytes);
    return path;
  });

  @override
  Future<void> discard(String path) async {
    final folder = File(path).parent;
    if (await folder.exists()) {
      await folder.delete(recursive: true);
    }
  }

  @override
  Future<ClinicalAccessPage> clinicalAccesses({required int page}) =>
      guardSettings(() async {
        final found = await _client.send(
          (api) => api.getAppClinicalApi().listClinicalAccesses(
            page: page,
            size: _pageSize,
          ),
        );
        return ClinicalAccessPage(
          accesses: [
            for (final access in found.content)
              ClinicalAccess(
                id: access.id,
                resource: switch (access.resource) {
                  dto.ClinicalResource.RECORD => ClinicalResource.record,
                  dto.ClinicalResource.DOCUMENT => ClinicalResource.document,
                  dto.ClinicalResource.QUESTIONNAIRE =>
                    ClinicalResource.questionnaire,
                  dto.ClinicalResource.NOTE => ClinicalResource.note,
                  dto.ClinicalResource.PHOTO => ClinicalResource.photo,
                },
                // Se enseña en la hora de quien mira.
                at: access.accessedAt.toLocal(),
                employeeName: access.employeeName,
                clientName: access.clientName,
              ),
          ],
          hasMore: found.page.number + 1 < found.page.totalPages,
        );
      });

  @override
  Future<ActivityPage> activity({required int page, DateTime? since}) =>
      guardSettings(() async {
        final found = await _client.send(
          (api) => api.getAppCenterApi().listActivity(
            page: page,
            size: _pageSize,
            from: since?.toUtc(),
          ),
        );
        return ActivityPage(
          entries: [
            for (final entry in found.content)
              ActivityEntry(
                id: entry.id,
                // Se enseña en la hora de quien mira.
                at: entry.occurredAt.toLocal(),
                actor: switch (entry.actorType) {
                  dto.ActivityActor.EMPLOYEE => ActivityActor.employee,
                  dto.ActivityActor.PLATFORM_USER => ActivityActor.platform,
                  dto.ActivityActor.SYSTEM => ActivityActor.system,
                },
                actorName: entry.actorName,
                action: entry.action,
              ),
          ],
          hasMore: found.page.number + 1 < found.page.totalPages,
        );
      });
}
