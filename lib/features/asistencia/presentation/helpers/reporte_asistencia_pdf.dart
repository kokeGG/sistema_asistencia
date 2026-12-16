import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../domain/domain.dart';

/// Encabezados del reporte (mismas columnas que exporta la web).
const columnasReporte = [
  'Centro de costo',
  'Nómina',
  'Estatus nómina',
  'Autorizado',
  'Estatus trabajador',
  'Incidencia',
  'Empleado',
  'Asistencia',
  'Comentario',
  'Fecha asistencia',
  'Fecha salida',
];

/// Una fila del reporte por empleado.
List<String> filaReporte(AsistenciaEmpleado e) => [
  e.centroCosto,
  e.nominaId.toString(),
  e.nominaActiva ? 'Activa' : 'Inactiva',
  e.autorizado ? 'Sí' : 'No',
  e.trabajadorVigente ? 'Vigente' : 'Suspendido',
  e.incidenciaTexto,
  e.nombreCompleto,
  e.asistenciaTexto,
  e.comentario,
  e.fechaAsistencia,
  e.fechaSalida,
];

/// "Reporte de asistencia" en PDF horizontal, como el botón PDF de la web.
Future<Uint8List> generarReporteAsistencia({
  required String empresa,
  required Nomina? nomina,
  required DateTime fecha,
  required List<AsistenciaEmpleado> empleados,
}) {
  final dia = DateFormat('dd/MM/yyyy');
  final doc = pw.Document(title: 'Reporte de asistencia');

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.letter.landscape,
      margin: const pw.EdgeInsets.all(24),
      header: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Reporte de asistencia',
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),
          pw.Text(empresa, style: const pw.TextStyle(fontSize: 10)),
          pw.Text(
            [
              if (nomina != null)
                'Nómina: ${nomina.descripcion} '
                    '(${dia.format(nomina.fechaInicio)} al ${dia.format(nomina.fechaFin)})',
              'Fecha asistencia: ${dia.format(fecha)}',
            ].join('   ·   '),
            style: const pw.TextStyle(fontSize: 9),
          ),
          pw.SizedBox(height: 8),
        ],
      ),
      footer: (context) => pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text(
          'Página ${context.pageNumber} de ${context.pagesCount}',
          style: const pw.TextStyle(fontSize: 8),
        ),
      ),
      build: (_) => [
        pw.TableHelper.fromTextArray(
          headers: columnasReporte,
          data: empleados.map(filaReporte).toList(),
          headerStyle: pw.TextStyle(
            fontSize: 7,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.white,
          ),
          headerDecoration: const pw.BoxDecoration(
            color: PdfColors.blueGrey700,
          ),
          cellStyle: const pw.TextStyle(fontSize: 7),
          cellAlignment: pw.Alignment.centerLeft,
          oddRowDecoration: const pw.BoxDecoration(color: PdfColors.grey100),
          columnWidths: {
            0: const pw.FlexColumnWidth(1.6),
            6: const pw.FlexColumnWidth(2.4),
            8: const pw.FlexColumnWidth(1.6),
            9: const pw.FlexColumnWidth(1.4),
            10: const pw.FlexColumnWidth(1.4),
          },
        ),
      ],
    ),
  );
  return doc.save();
}
