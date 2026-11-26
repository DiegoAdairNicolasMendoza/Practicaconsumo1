import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../controllers/libro_controller.dart';
import '../widgets/libro_tile.dart';

/// Lista de libros (GET). Escucha al controller con context.watch.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<LibroController>();
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    Widget cuerpo;
    if (c.loading) {
      cuerpo = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              'Cargando catálogo...',
              style: textTheme.bodyMedium
                  ?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      );
    } else if (c.error != null) {
      cuerpo = _EstadoMensaje(
        icono: Icons.wifi_off_rounded,
        colorIcono: colorScheme.error,
        fondoIcono: colorScheme.errorContainer,
        titulo: 'No se pudo conectar con el catálogo',
        mensaje: c.error!,
        accion: FilledButton.icon(
          onPressed: c.cargar,
          icon: const Icon(Icons.refresh),
          label: const Text('Reintentar'),
        ),
      );
    } else if (c.items.isEmpty) {
      cuerpo = _EstadoMensaje(
        icono: Icons.menu_book_outlined,
        colorIcono: colorScheme.primary,
        fondoIcono: colorScheme.primaryContainer,
        titulo: 'No hay libros registrados aún',
        mensaje: 'Agrega el primero con el botón "Nuevo".',
      );
    }
    //El contador
    else {
      final disponibles = c.items.where((l) => l.disponible).length;
      final prestados = c.items.length - disponibles;

      cuerpo = RefreshIndicator(
        onRefresh: c.cargar,
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          // +2: tarjeta de resumen y encabezado de sección
          itemCount: c.items.length + 2,
          itemBuilder: (_, i) {
            if (i == 0) {
//se manda a dibujar el widget de resumen con el conteo de libros --------------------
              return _ResumenCard(
                total: c.items.length,
                disponibles: disponibles,
                prestados: prestados,
              );
            }
            if (i == 1) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
                child: Text(
                  'Catálogo disponible',
                  style: textTheme.titleSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              );
            }
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),

              //cards cajas redondeadas

              child: Card(
                elevation: 0,
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                color: colorScheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: colorScheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: LibroTile(libro: c.items[i - 2]),
                ),
              ),
            );
          },
        ),
      );
    }

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: colorScheme.surfaceTint,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.auto_stories,
                  size: 20, color: colorScheme.onPrimaryContainer),
            ),
            const SizedBox(width: 12),
            Text(
              'Biblioteca ITT - Prueba',
              style:
                  textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Recargar (GET)',
            icon: const Icon(Icons.refresh),
            onPressed: c.cargar,
          ),
          const SizedBox(width: 4),
        ],
      ),

//cenetra todo ------------------------------------

      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: cuerpo,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/nuevo'),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo (POST)'),
      ),
    );
  }
}

/// Tarjeta superior con el conteo de libros (solo presentación).
class _ResumenCard extends StatelessWidget {
  const _ResumenCard({
    required this.total,
    required this.disponibles,
    required this.prestados,
  });

  final int total;
  final int disponibles;
  final int prestados;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

//widget con degradado--------------------------------------------

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colorScheme.primary, colorScheme.tertiary],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.library_books, color: colorScheme.onPrimary),
              const SizedBox(width: 8),
              Text(
                'Tu catálogo',
                style: textTheme.titleMedium?.copyWith(
                  color: colorScheme.onPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _Dato(valor: '$total', etiqueta: 'Libros'),
              _Dato(valor: '$disponibles', etiqueta: 'Disponibles'),
              _Dato(valor: '$prestados', etiqueta: 'Prestados'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({required this.valor, required this.etiqueta});
  final String valor;
  final String etiqueta;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            valor,
            style: textTheme.headlineMedium?.copyWith(
              color: colorScheme.onPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            etiqueta,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onPrimary.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}

/// Estado vacío / de error con icono, título, mensaje y acción opcional.
class _EstadoMensaje extends StatelessWidget {
  const _EstadoMensaje({
    required this.icono,
    required this.colorIcono,
    required this.fondoIcono,
    required this.titulo,
    required this.mensaje,
    this.accion,
  });

  final IconData icono;
  final Color colorIcono;
  final Color fondoIcono;
  final String titulo;
  final String mensaje;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Card(
          elevation: 0,
          color: colorScheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: colorScheme.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: fondoIcono,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icono, size: 40, color: colorIcono),
                ),
                const SizedBox(height: 16),
                Text(
                  titulo,
                  textAlign: TextAlign.center,
                  style: textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  mensaje,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium
                      ?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
                if (accion != null) ...[
                  const SizedBox(height: 20),
                  accion!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
