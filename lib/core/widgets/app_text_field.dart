import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:prestamos_app/core/localization/locale_provider.dart';
import 'package:prestamos_app/core/theme/app_typography.dart';
import 'package:prestamos_app/core/utils/currency_utils.dart';
import 'package:prestamos_app/core/widgets/widgets.dart';

/// Reusable text field component with variants
class AppTextField extends StatelessWidget {
  /// Crea un [AppTextField] altamente configurable.
  const AppTextField({
    super.key,
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.controller,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.maxLines = 1,
    this.maxLength,
    this.prefixIcon,
    this.suffix,
    this.onChanged,
    this.onTap,
    this.validator,
    this.inputFormatters,
    this.focusNode,
    this.textInputAction,
    this.onSubmitted,
    this.prefixText,
  });

  /// Etiqueta que flota sobre el campo.
  final String? label;

  /// Texto de sugerencia dentro del campo.
  final String? hint;

  /// Texto de ayuda debajo del campo.
  final String? helperText;

  /// Texto de error (si hay una validaciÃƒÂ³n fallida).
  final String? errorText;

  /// Controlador para gestionar el texto.
  final TextEditingController? controller;

  /// Tipo de teclado que se muestra.
  final TextInputType keyboardType;

  /// Indica si el texto debe ocultarse (ej: contraseÃƒÂ±as).
  final bool obscureText;

  /// Indica si el campo estÃƒÂ¡ habilitado.
  final bool enabled;

  /// Indica si el campo es de solo lectura.
  final bool readOnly;

  /// Cantidad mÃƒÂ¡xima de lÃƒÂ­neas (null para multilÃƒÂ­nea ilimitado).
  final int? maxLines;

  /// Cantidad mÃƒÂ¡xima de caracteres permitidos.
  final int? maxLength;

  /// Icono opcional al inicio del campo.
  final IconData? prefixIcon;

  /// Widget opcional al final del campo.
  final Widget? suffix;

  /// FunciÃƒÂ³n llamada cuando cambia el texto.
  final ValueChanged<String>? onChanged;

  /// FunciÃƒÂ³n llamada al tocar el campo.
  final VoidCallback? onTap;

  /// FunciÃƒÂ³n de validaciÃƒÂ³n del formulario.
  final FormFieldValidator<String>? validator;

  /// Lista de formateadores de entrada (ej: mÃƒÂ¡scaras).
  final List<TextInputFormatter>? inputFormatters;

  /// Nodo de enfoque para gestionar el foco manualmente.
  final FocusNode? focusNode;

  /// AcciÃƒÂ³n a ejecutar en el teclado (ej: done, search).
  final TextInputAction? textInputAction;

  /// FunciÃƒÂ³n llamada al presionar "acciÃƒÂ³n" en el teclado.
  final ValueChanged<String>? onSubmitted;

  /// Prefijo textual estÃƒÂ¡tico (ej: "$ ").
  final String? prefixText;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          AppText(
            label!,
            style: AppTypography.labelMedium.copyWith(
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
        ],
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          enabled: enabled,
          readOnly: readOnly,
          maxLines: maxLines,
          maxLength: maxLength,
          onChanged: onChanged,
          onTap: onTap,
          validator: validator,
          inputFormatters: inputFormatters,
          focusNode: focusNode,
          textInputAction: textInputAction,
          onFieldSubmitted: onSubmitted,
          style: AppTypography.bodyMedium.copyWith(
            color: colorScheme.onSurface,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
            helperText: helperText,
            errorText: errorText,
            prefixText: prefixText,
            prefixStyle: TextStyle(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.bold,
            ),
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon, color: colorScheme.onSurfaceVariant)
                : null,
            suffix: suffix,
            counterText: '',
          ),
        ),
      ],
    );
  }
}

/// Money input field with currency formatting
class AppMoneyField extends StatelessWidget {
  /// Crea un [AppMoneyField] optimizado para entradas monetarias.
  const AppMoneyField({
    super.key,
    this.label,
    this.hint,
    this.errorText,
    this.controller,
    this.enabled = true,
    this.onChanged,
    this.validator,
    this.currencyCode = 'NIO',
    this.currencySymbol,
  });

  /// Etiqueta del campo.
  final String? label;

  /// Sugerencia de valor (ej: "0.00").
  final String? hint;

  /// Texto de error externo.
  final String? errorText;

  /// Controlador del texto.
  final TextEditingController? controller;

  /// Estado del campo.
  final bool enabled;

  /// Callback de cambio de valor.
  final ValueChanged<String>? onChanged;

  /// Validador de formulario.
  final FormFieldValidator<String>? validator;

  /// SÃƒÂ­mbolo de moneda a mostrar como prefijo (ej: "$").
  final String currencyCode;

  /// SÃƒÂ­mbolo explÃƒÂ­cito; si se omite se resuelve desde [currencyCode].
  final String? currencySymbol;

  @override
  Widget build(BuildContext context) {
    final resolvedCurrencySymbol =
        currencySymbol ?? CurrencyUtils.getCurrencySymbol(currencyCode);
    return AppTextField(
      label: label,
      hint: hint ?? S.of(context).zeroAmountHint,
      errorText: errorText,
      controller: controller,
      enabled: enabled,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: onChanged,
      validator: validator,
      prefixText: '$resolvedCurrencySymbol ',
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
      ],
    );
  }
}

/// Search input field
class AppSearchField extends StatelessWidget {
  /// Crea un [AppSearchField] con botÃƒÂ³n de limpieza incluido.
  const AppSearchField({
    super.key,
    this.hint,
    this.controller,
    this.onChanged,
    this.onClear,
  });

  /// Texto de sugerencia (por defecto "Buscar...").
  final String? hint;

  /// Controlador del texto de bÃƒÂºsqueda.
  final TextEditingController? controller;

  /// Callback cuando el texto de bÃƒÂºsqueda cambia.
  final ValueChanged<String>? onChanged;

  /// Callback cuando se presiona el botÃƒÂ³n de limpiar "X".
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: AppTypography.bodyMedium.copyWith(color: colorScheme.onSurface),
      decoration: InputDecoration(
        hintText: hint ?? S.of(context).searchHint,
        hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
        prefixIcon: Icon(Icons.search, color: colorScheme.onSurfaceVariant),
        suffixIcon: controller?.text.isNotEmpty ?? false
            ? IconButton(
                icon: Icon(Icons.clear, color: colorScheme.onSurfaceVariant),
                onPressed: () {
                  controller?.clear();
                  onClear?.call();
                },
              )
            : null,
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
    );
  }
}
