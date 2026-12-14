import 'dart:convert';
import 'dart:js_interop';
import 'package:flutter/material.dart';

@JS('localStorage.getItem')
external JSString? _lsGetItem(JSString key);

@JS('localStorage.setItem')
external void _lsSetItem(JSString key, JSString value);

@JS('window.addEventListener')
external void _windowAddEventListener(JSString type, JSFunction listener);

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
  final String fechaProgramada;

  WorkOrder({
    required this.id,
    required this.cliente,
    required this.direccion,
    required this.servicio,
    required this.estado,
    required this.prioridad,
    required this.tecnicoAsignado,
    required this.fechaProgramada,
  });

  factory WorkOrder.fromJson(Map<String, dynamic> json) {
    return WorkOrder(
      id: (json['id'] as num).toInt(),
      cliente: (json['cliente'] ?? '').toString(),
      direccion: (json['direccion'] ?? '').toString(),
      servicio: (json['servicio'] ?? '').toString(),
      estado: (json['estado'] ?? 'Pendiente').toString(),
      prioridad: (json['prioridad'] ?? 'Media').toString(),
      tecnicoAsignado: (json['tecnicoAsignado'] ?? 'Sin Asignar').toString(),
      fechaProgramada: (json['fechaProgramada'] ?? DateTime.now().toIso8601String()).toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cliente': cliente,
      'direccion': direccion,
      'servicio': servicio,
      'estado': estado,
      'prioridad': prioridad,
      'tecnicoAsignado': tecnicoAsignado,
      'fechaProgramada': fechaProgramada,
    };
  }
}

class WorkOrdersScreen extends StatefulWidget {
  const WorkOrdersScreen({super.key});

  @override
  State<WorkOrdersScreen> createState() => _WorkOrdersScreenState();
}

class _WorkOrdersScreenState extends State<WorkOrdersScreen> {
  static const String _storageKey = 'fieldops_orders_v1';
  List<WorkOrder> _ordenes = [];
  bool _soloMisOrdenes = false;

  @override
  void initState() {
    super.initState();
    _cargarDesdeStorage();
    _windowAddEventListener('storage'.toJS, _onStorageEvent.toJS);
  }

  void _onStorageEvent(JSAny event) {
    if (mounted) {
      _cargarDesdeStorage();
    }
  }

  void _cargarDesdeStorage() {
    try {
      final raw = _lsGetItem(_storageKey.toJS)?.toDart;
      if (raw != null && raw.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(raw);
        setState(() {
          _ordenes = decoded
              .map((item) => WorkOrder.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        });
        return;
      }
    } catch (_) {}

    // Datos iniciales si se abre el móvil antes que el panel Admin
    final defaults = [
      WorkOrder(
        id: 101,
        cliente: 'Empresa Logística S.A.',
        direccion: 'Av. Central 456, Santiago',
        servicio: 'Mantenimiento Preventivo de Servidor',
        estado: 'EnRuta',
        prioridad: 'Alta',
        tecnicoAsignado: 'Bastian Contreras',
        fechaProgramada: DateTime.now().toIso8601String(),
      ),
      WorkOrder(
        id: 102,
        cliente: 'Distribuidora Maule',
        direccion: 'Calle Comercio 123, Linares',
        servicio: 'Instalación Punto de Red IoT',
        estado: 'Pendiente',
        prioridad: 'Media',
        tecnicoAsignado: 'Sin Asignar',
        fechaProgramada: DateTime.now().toIso8601String(),
      ),
      WorkOrder(
        id: 103,
        cliente: 'Clínica San Gabriel',
        direccion: 'Av. Brasil 789, Santiago',
        servicio: 'Revisión Enlace Móvil N2',
        estado: 'EnProceso',
        prioridad: 'Critica',
        tecnicoAsignado: 'Carlos Mendoza',
        fechaProgramada: DateTime.now().toIso8601String(),
      ),
      WorkOrder(
        id: 104,
        cliente: 'Supermercado Central',
        direccion: 'Calle Independencia 88, Linares',
        servicio: 'Reemplazo de Terminal POS',
        estado: 'Completado',
        prioridad: 'Baja',
        tecnicoAsignado: 'Bastian Contreras',
        fechaProgramada: DateTime.now().toIso8601String(),
      ),
    ];

    setState(() {
      _ordenes = defaults;
    });
    _guardarEnStorage(defaults);
  }

  void _guardarEnStorage(List<WorkOrder> lista) {
    final jsonStr = jsonEncode(lista.map((o) => o.toJson()).toList());
    _lsSetItem(_storageKey.toJS, jsonStr.toJS);
  }

  void _avanzarEstado(WorkOrder orden) {
    String nuevoEstado = orden.estado;
    if (orden.estado == 'Pendiente') {
      nuevoEstado = 'EnRuta';
    } else if (orden.estado == 'EnRuta') {
      nuevoEstado = 'EnProceso';
    } else if (orden.estado == 'EnProceso') {
      nuevoEstado = 'Completado';
    }

    // Leer el último estado desde storage para evitar sobrescribir ediciones recientes
    _cargarDesdeStorage();
    setState(() {
      for (final item in _ordenes) {
        if (item.id == orden.id) {
          item.estado = nuevoEstado;
        }
      }
    });
    _guardarEnStorage(_ordenes);

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Orden #${orden.id} actualizada a $nuevoEstado'),
        duration: const Duration(milliseconds: 1400),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF0F172A),
      ),
    );
  }

  Color _getPriorityBg(String prioridad) {
    switch (prioridad) {
      case 'Critica':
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
      case 'Critica':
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

  String _formatPriority(String prioridad) {
    return prioridad == 'Critica' ? 'Crítica' : prioridad;
  }

  @override
  Widget build(BuildContext context) {
    final visibleOrders = _soloMisOrdenes
        ? _ordenes.where((o) => o.tecnicoAsignado == 'Bastian Contreras').toList()
        : _ordenes;

    final activas = visibleOrders.where((o) => o.estado != 'Completado').length;
    final completadas = visibleOrders.where((o) => o.estado == 'Completado').length;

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
                  'Sincronizado en vivo',
                  style: TextStyle(fontSize: 11, color: Color(0xFF059669), fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync_rounded, color: Color(0xFF475569), size: 20),
            tooltip: 'Sincronizar ahora',
            onPressed: _cargarDesdeStorage,
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // Resumen + Selector de vista
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildMiniStat('En Curso', '$activas', const Color(0xFF1D4ED8)),
                    Container(width: 1, height: 28, color: const Color(0xFFE2E8F0)),
                    _buildMiniStat('Completadas', '$completadas', const Color(0xFF059669)),
                  ],
                ),
                const Divider(height: 18, color: Color(0xFFF1F5F9)),
                Row(
                  children: [
                    Expanded(
                      child: _buildFilterPill(
                        label: 'Todas (${_ordenes.length})',
                        selected: !_soloMisOrdenes,
                        onTap: () => setState(() => _soloMisOrdenes = false),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildFilterPill(
                        label: 'Mi Turno (Bastian)',
                        selected: _soloMisOrdenes,
                        onTap: () => setState(() => _soloMisOrdenes = true),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          if (visibleOrders.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Text(
                'No hay órdenes asignadas en esta vista.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
              ),
            ),

          // Lista de órdenes sincronizadas
          ...visibleOrders.map((o) => Container(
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
                            '#${o.id} • ${o.tecnicoAsignado}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 11.5,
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
                              _formatPriority(o.prioridad),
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

  Widget _buildFilterPill({required String label, required bool selected, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? const Color(0xFF1D4ED8) : const Color(0xFFE2E8F0),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: selected ? const Color(0xFF1D4ED8) : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }
}