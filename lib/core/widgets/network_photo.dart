import 'package:flutter/material.dart';

/// Photo distante décodée à la taille affichée, pour ménager la mémoire.
class NetworkPhoto extends StatelessWidget {
  const NetworkPhoto(this.url, {super.key, this.semanticLabel});

  final String? url;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: colors.primaryContainer,
      child: Center(
        child: Icon(Icons.image_outlined, color: colors.onPrimaryContainer),
      ),
    );
    final source = url;
    if (source == null) return placeholder;
    return LayoutBuilder(
      builder: (context, constraints) => Image.network(
        source,
        semanticLabel: semanticLabel,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        cacheWidth: constraints.hasBoundedWidth && constraints.maxWidth > 0
            ? (constraints.maxWidth * MediaQuery.devicePixelRatioOf(context))
                  .round()
            : null,
        errorBuilder: (_, _, _) => placeholder,
      ),
    );
  }
}
