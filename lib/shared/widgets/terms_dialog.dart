import 'package:flutter/material.dart';

import '../../core/localization/app_strings.dart';

/// Terms and Conditions (MOB-05). Same sections as the Landing Page and the web.
const termsSections = <String>[
  'Al usar NursePulse aceptas estos Términos y Condiciones.',
  'NursePulse apoya la gestión de información clínica y la coordinación de turnos; no reemplaza el criterio clínico ni brinda diagnósticos.',
  'Debes mantener la confidencialidad de tus credenciales e ingresar información exacta.',
  'Los datos de pacientes deben tratarse conforme a la Ley N.° 29733 de Protección de Datos Personales.',
  'Consultas: contacto@nursepulse.pe.',
];

Future<void> showTermsDialog(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    key: const ValueKey('terms-dialog'),
    title: Text(context.tr('Términos y Condiciones')),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final section in termsSections)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(context.tr(section)),
            ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(context.tr('Cerrar')),
      ),
    ],
  ),
);
