import 'dart:typed_data';

import 'package:archive/archive.dart';

/// Hoja de cálculo: nombre y filas. La primera fila es el encabezado (en
/// negrita). Las celdas pueden ser texto, números, fechas o null.
class XlsxSheet {
  const XlsxSheet(this.name, this.rows);
  final String name;
  final List<List<Object?>> rows;
}

/// Archivo .xlsx (Office Open XML) mínimo, sin dependencias nuevas: abre
/// en Excel, Google Sheets y LibreOffice. [headerRgb]: fondo del encabezado.
Uint8List buildXlsx(List<XlsxSheet> sheets, {String headerRgb = 'E8F5E9'}) {
  final archive = Archive();
  void add(String path, String xml) => archive.add(ArchiveFile.string(path, xml));
  const header = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n';

  add('[Content_Types].xml', '$header'
      '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
      '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
      '<Default Extension="xml" ContentType="application/xml"/>'
      '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'
      '<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>'
      '${[for (var i = 1; i <= sheets.length; i++) '<Override PartName="/xl/worksheets/sheet$i.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'].join()}'
      '</Types>');
  add('_rels/.rels', '$header'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>'
      '</Relationships>');
  final used = <String>{};
  add('xl/workbook.xml', '$header'
      '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
      'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets>'
      '${[for (var i = 0; i < sheets.length; i++) '<sheet name="${_esc(_sheetName(sheets[i].name, used))}" sheetId="${i + 1}" r:id="rId${i + 1}"/>'].join()}'
      '</sheets></workbook>');
  add('xl/_rels/workbook.xml.rels', '$header'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '${[for (var i = 1; i <= sheets.length; i++) '<Relationship Id="rId$i" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet$i.xml"/>'].join()}'
      '<Relationship Id="rId${sheets.length + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>'
      '</Relationships>');
  // Estilos: 0 normal, 1 encabezado (negrita, fondo de color), 2 fecha.
  add('xl/styles.xml', '$header'
      '<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
      '<numFmts count="1"><numFmt numFmtId="164" formatCode="yyyy-mm-dd hh:mm"/></numFmts>'
      '<fonts count="2"><font><sz val="11"/><name val="Calibri"/></font><font><b/><sz val="11"/><name val="Calibri"/></font></fonts>'
      '<fills count="3"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill>'
      '<fill><patternFill patternType="solid"><fgColor rgb="FF$headerRgb"/></patternFill></fill></fills>'
      '<borders count="1"><border/></borders>'
      '<cellStyleXfs count="1"><xf/></cellStyleXfs>'
      '<cellXfs count="3"><xf/><xf fontId="1" fillId="2" applyFont="1" applyFill="1"/>'
      '<xf numFmtId="164" applyNumberFormat="1"/></cellXfs>'
      '<cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles>'
      '</styleSheet>');
  for (var i = 0; i < sheets.length; i++) {
    add('xl/worksheets/sheet${i + 1}.xml', _sheetXml(sheets[i]));
  }
  return ZipEncoder().encodeBytes(archive);
}

String _sheetXml(XlsxSheet sheet) {
  final b = StringBuffer('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n'
      '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">');
  // Ancho de cada columna según su texto más largo.
  final widths = <int, int>{};
  for (final row in sheet.rows) {
    for (var c = 0; c < row.length; c++) {
      final len = _display(row[c]).length;
      if (len > (widths[c] ?? 0)) widths[c] = len;
    }
  }
  if (widths.isNotEmpty) {
    b.write('<cols>');
    for (final e in widths.entries) {
      final w = (e.value + 2).clamp(8, 60);
      b.write('<col min="${e.key + 1}" max="${e.key + 1}" width="$w" customWidth="1"/>');
    }
    b.write('</cols>');
  }
  b.write('<sheetData>');
  for (var r = 0; r < sheet.rows.length; r++) {
    b.write('<row r="${r + 1}">');
    final row = sheet.rows[r];
    for (var c = 0; c < row.length; c++) {
      final v = row[c];
      if (v == null) continue;
      final ref = '${columnName(c)}${r + 1}';
      final style = r == 0 ? ' s="1"' : '';
      switch (v) {
        case num():
          if (v.isFinite) b.write('<c r="$ref"$style><v>$v</v></c>');
        case DateTime():
          b.write('<c r="$ref" s="${r == 0 ? 1 : 2}"><v>${excelDate(v)}</v></c>');
        default:
          b.write('<c r="$ref" t="inlineStr"$style><is><t xml:space="preserve">${_esc('$v')}</t></is></c>');
      }
    }
    b.write('</row>');
  }
  b.write('</sheetData></worksheet>');
  return b.toString();
}

String _display(Object? v) => switch (v) {
      null => '',
      DateTime() => '0000-00-00 00:00',
      _ => '$v',
    };

/// Nombre de columna: 0 → A, 25 → Z, 26 → AA.
String columnName(int index) {
  var n = index + 1;
  final chars = <String>[];
  while (n > 0) {
    final m = (n - 1) % 26;
    chars.insert(0, String.fromCharCode(65 + m));
    n = (n - 1) ~/ 26;
  }
  return chars.join();
}

/// Fecha en el formato numérico de Excel (días desde 1899-12-30).
double excelDate(DateTime d) {
  final local = DateTime.utc(d.year, d.month, d.day, d.hour, d.minute, d.second);
  return local.difference(DateTime.utc(1899, 12, 30)).inSeconds / 86400;
}

/// Excel limita los nombres de hoja a 31 caracteres, sin : \ / ? * [ ] y
/// sin repetir.
String _sheetName(String name, Set<String> used) {
  var n = name.replaceAll(RegExp(r'[:\\/?*\[\]]'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  if (n.isEmpty) n = 'Hoja';
  if (n.length > 31) n = n.substring(0, 31);
  var candidate = n;
  for (var i = 2; used.contains(candidate.toLowerCase()); i++) {
    final suffix = ' ($i)';
    candidate = '${n.length + suffix.length > 31 ? n.substring(0, 31 - suffix.length) : n}$suffix';
  }
  used.add(candidate.toLowerCase());
  return candidate;
}

String _esc(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]'), '');
