import 'package:flutter/material.dart';

void main() {
  runApp(const FieldOpsApp());
}

class FieldOpsApp extends StatelessWidget {
  const FieldOpsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Field Ops Mobile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1D4ED8),
          brightness: Brightness.light,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      ),
      home: const WorkOrdersScreen(),
    );
  }
}

class WorkOrder {
  final int id;
  final String cliente;
  final String direccion;
  final String servicio;
  String estado;
  final String prioridad;
  final String tecnicoAsignado;

  WorkOrder({
    required this.id,
    required this.cliente,
    required this.direccion,
    required this.servicio,
    required this.estado,
    required this.prioridad,
    required this.tecnicoAsignado,
  });
}

class WorkOrdersScreen extends StatefulWidget {
  const WorkOrdersScreen({super.key});

  @override
  State<WorkOrdersScreen> createState() => _WorkOrdersScreenState();
}

class _WorkOrdersScreenState extends State<WorkOrdersScreen> {
  final List<WorkOrder> _ordenes = [
    WorkOrder(
      id: 101,
      cliente: 'Empresa Logística S.A.',
      direccion: 'Av. Central 456, Santiago',
      servicio: 'Mantenimiento Preventivo de Servidor',
      estado: 'EnRuta',
      prioridad: 'Alta',
      tecnicoAsignado: 'Bastian Contreras',
    ),
    WorkOrder(
      id: 103,
      cliente: 'Clínica San Gabriel',
      direccion: 'Av. Brasil 789, Santiago',
      servicio: 'Revisión Enlace Móvil N2',
      estado: 'EnProceso',
      prioridad: 'Crítica',
      tecnicoAsignado: 'Bastian Contreras',
    ),
    WorkOrder(
      id: 104,
      cliente: 'Supermercado Central',
      direccion: 'Calle Independencia 88, Linares',
      servicio: 'Reemplazo de Terminal POS',
      estado: 'Pendiente',
      prioridad: 'Media',
      tecnicoAsignado: 'Bastian Contreras',
    ),
  ];

  void _avanzarEstado(WorkOrder orden) {
    setState(() {
      if (orden.estado == 'Pendiente') {
        orden.estado = 'EnRuta';
      } else if (orden.estado == 'EnRuta') {
        orden.estado = 'EnProceso';
      } else if (orden.estado == 'EnProceso') {
        orden.estado = 'Completado';
      }
    });
  }

  Color _getPriorityBg(String prioridad) {
    switch (prioridad) {
      case 'Crítica':
        return const Color(0xFFFEE2E2);
      case 'Alta':
        return const Color(0xFFFEF3C7);
      case 'Media':
        return const Color(0xFFE0F2FE);
      default:
        return const Color(0xFFF1F5F9);
    }
  }

  Color _getPriorityText(String prioridad) {
    switch (prioridad) {
      case 'Crítica':
        return const Color(0xFFB91C1C);
      case 'Alta':
        return const Color(0xFFB45309);
      case 'Media':
        return const Color(0xFF0369A1);
      default:
        return const Color(0xFF475569);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pendientes = _ordenes.where((o) => o.estado != 'Completado').length;
    final completadas = _ordenes.where((o) => o.estado == 'Completado').length;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE2E8F0), height: 1),
        ),
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFF1D4ED8),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.engineering_rounded, color: Colors.white, size: 19),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Field Ops Mobile',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: Color(0xFF0F172A),
                  ),
                ),
                Text(
                  'Bastian Contreras • En turno',
                  style: TextStyle(fontSize: 11, color: Color(0xFF059669), fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync_rounded, color: Color(0xFF475569), size: 20),
            onPressed: () => setState(() {}),
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // Tarjeta resumen superior clara
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMiniStat('Asignadas', '$pendientes', const Color(0xFF1D4ED8)),
                Container(width: 1, height: 28, color: const Color(0xFFE2E8F0)),
                _buildMiniStat('Completadas', '$completadas', const Color(0xFF059669)),
              ],
            ),
          ),

          // Lista de órdenes
          ..._ordenes.map((o) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0F172A).withValues(alpha: 0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '#${o.id}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                              color: Color(0xFF1D4ED8),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: _getPriorityBg(o.prioridad),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              o.prioridad,
                              style: TextStyle(
                                color: _getPriorityText(o.prioridad),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        o.cliente,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, size: 14, color: Color(0xFF64748B)),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              o.direccion,
                              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20, color: Color(0xFFF1F5F9)),
                      Text(
                        o.servicio,
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                          color: Color(0xFF334155),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              o.estado,
                              style: const TextStyle(
                                color: Color(0xFF1D4ED8),
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          if (o.estado != 'Completado')
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF1D4ED8),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              onPressed: () => _avanzarEstado(o),
                              icon: const Icon(Icons.arrow_forward_rounded, size: 15),
                              label: Text(
                                o.estado == 'Pendiente'
                                    ? 'Iniciar Ruta'
                                    : o.estado == 'EnRuta'
                                        ? 'Ejecutar'
                                        : 'Finalizar',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                              ),
                            )
                          else
                            const Row(
                              children: [
                                Icon(Icons.check_circle_rounded, color: Color(0xFF059669), size: 17),
                                SizedBox(width: 4),
                                Text(
                                  'Finalizada',
                                  style: TextStyle(
                                    color: Color(0xFF059669),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
        Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w500)),
      ],
    );
  }
}