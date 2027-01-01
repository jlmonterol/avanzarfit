import 'package:material_ui/material_ui.dart';

/// Pestaña cuyo texto se achica para caber completo, en vez de
/// difuminarse al final cuando la pantalla es angosta o la letra grande.
Tab fitTab(String text, {Key? key}) => Tab(
  key: key,
  child: FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(text, maxLines: 1, softWrap: false),
  ),
);
