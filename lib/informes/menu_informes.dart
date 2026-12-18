import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../ventas/pantalla_ventas.dart';
import '../ventas/sale_repository.dart';
import 'pantalla_informe.dart';


class MenuInformes extends StatelessWidget {
  const MenuInformes({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    void abrir(Widget pantalla) => Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => pantalla));

    return Scaffold(
      appBar: AppBar(title: Text(t.navInformes)),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.inventory_2),
              title: Text(t.navInforme),
              subtitle: const Text('Stock, stock bajo y valor del inventario'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => abrir(const PantallaInforme()),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.bar_chart),
              title: const Text('Informe de ventas'),
              subtitle: const Text('Ventas por categoría, gráfico y totales con IVA'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => abrir(
                const PantallaVentas(repositorio: AssetSalesRepository()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}