import { Component, OnInit, ChangeDetectorRef } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { DomSanitizer, SafeResourceUrl } from '@angular/platform-browser';
import { WorkOrderService } from './services/work-order.service';
import { WorkOrder, EstadoOrden } from './models/work-order.model';

@Component({
  selector: 'app-root',
  standalone: true,
  imports: [CommonModule, FormsModule],
  template: `
    <!-- Barra Superior Clara -->
    <nav class="enterprise-navbar">
      <div class="container-fluid d-flex flex-wrap justify-content-between align-items-center gap-3">
        <div class="d-flex align-items-center gap-3">
          <div class="brand-mark">
            <i class="bi bi-layers-half"></i>
          </div>
          <div>
            <div class="d-flex align-items-center gap-2">
              <span class="brand-heading fw-bold fs-5 text-dark">FieldOps Suite</span>
              <span class="badge bg-success-subtle text-success border border-success-subtle rounded-pill px-2 py-1" style="font-size: 0.7rem;">
                <i class="bi bi-broadcast me-1"></i>Sync en Vivo
              </span>
            </div>
            <div class="text-muted" style="font-size: 0.78rem;">
              Central de Despacho (Angular) + App de Terreno (Flutter)
            </div>
          </div>
        </div>

        <!-- Botones de Demo Dual y Creación -->
        <div class="d-flex flex-wrap align-items-center gap-2">
          <button
            class="btn btn-outline-secondary btn-sm px-2"
            (click)="restaurarDemo()"
            title="Restaurar órdenes de ejemplo">
            <i class="bi bi-arrow-counterclockwise"></i>
          </button>

          <button
            class="btn btn-sm px-3 fw-semibold"
            [ngClass]="showMobileDemo ? 'btn-primary' : 'btn-outline-primary'"
            (click)="toggleMobileDemo()">
            <i class="bi bi-phone me-1"></i>
            {{ showMobileDemo ? 'Ocultar Demo Móvil' : 'Probar App Móvil Aquí' }}
          </button>

          <a
            href="./mobile/"
            target="_blank"
            rel="noopener"
            class="btn btn-outline-secondary btn-sm px-3 fw-medium">
            <i class="bi bi-box-arrow-up-right me-1"></i> App Móvil Fullscreen
          </a>

          <button class="btn btn-primary btn-sm px-3 fw-semibold shadow-sm" (click)="openNewOrderModal()">
            <i class="bi bi-plus-lg me-1"></i> Nueva Orden
          </button>
        </div>
      </div>
    </nav>

    <!-- Contenedor Principal -->
    <div class="container-fluid px-4 py-4">
      <!-- KPIs de Operación -->
      <div class="row g-3 mb-4">
        <div class="col-6 col-xl-3" *ngFor="let state of estados">
          <div class="kpi-card d-flex justify-content-between align-items-center">
            <div>
              <div class="text-muted fw-semibold text-uppercase" style="font-size: 0.72rem; letter-spacing: 0.04em;">
                {{ getEstadoLabel(state) }}
              </div>
              <div class="brand-heading fw-bold fs-2 text-dark mt-1">{{ contarPorEstado(state) }}</div>
            </div>
            <div class="kpi-icon-box" [ngClass]="getKpiIconBg(state)">
              <i class="bi" [ngClass]="getIconClass(state)"></i>
            </div>
          </div>
        </div>
      </div>

      <!-- Layout Principal: Tabla + Simulador Móvil Lado a Lado -->
      <div class="row g-4 align-items-start">
        <!-- Columna Izquierda: Consola de Despacho -->
        <div [ngClass]="showMobileDemo ? 'col-12 col-xl-8' : 'col-12'">
          <div class="surface-panel">
            <!-- Filtros y Búsqueda -->
            <div class="p-3 p-md-4 border-bottom bg-white d-flex flex-wrap justify-content-between align-items-center gap-3">
              <div>
                <h5 class="brand-heading fw-bold mb-0 text-dark">Órdenes de Trabajo en Terreno</h5>
                <small class="text-muted">Los cambios se reflejan instantáneamente en la app móvil</small>
              </div>

              <div class="d-flex flex-wrap gap-2">
                <div class="input-group input-group-sm" style="width: 230px;">
                  <span class="input-group-text bg-light border-end-0"><i class="bi bi-search text-muted"></i></span>
                  <input
                    type="text"
                    class="form-control bg-light border-start-0"
                    placeholder="Buscar cliente o técnico..."
                    [(ngModel)]="searchTerm" />
                </div>

                <select class="form-select form-select-sm bg-light" style="width: 155px;" [(ngModel)]="filterEstado">
                  <option value="Todos">Todos los estados</option>
                  <option value="Pendiente">Pendiente</option>
                  <option value="EnRuta">En Ruta</option>
                  <option value="EnProceso">En Proceso</option>
                  <option value="Completado">Completado</option>
                </select>
              </div>
            </div>

            <!-- Tabla -->
            <div class="table-responsive">
              <table class="table table-enterprise mb-0">
                <thead>
                  <tr>
                    <th>Orden</th>
                    <th>Cliente y Ubicación</th>
                    <th>Servicio Técnico</th>
                    <th>Prioridad</th>
                    <th>Estado</th>
                    <th>Técnico</th>
                    <th class="text-end">Acciones</th>
                  </tr>
                </thead>
                <tbody>
                  <tr *ngFor="let o of ordenesFiltradas">
                    <td class="fw-bold text-primary">#{{ o.id }}</td>
                    <td>
                      <div class="fw-semibold text-dark">{{ o.cliente }}</div>
                      <div class="small text-muted"><i class="bi bi-geo-alt me-1"></i>{{ o.direccion }}</div>
                    </td>
                    <td class="text-secondary fw-medium">{{ o.servicio }}</td>
                    <td>
                      <span class="badge rounded-pill px-2 py-1" [ngClass]="getPriorityBadge(o.prioridad)">
                        {{ o.prioridad }}
                      </span>
                    </td>
                    <td>
                      <span class="pill-status" [ngClass]="getStatusPillClass(o.estado)">
                        <span class="pill-dot"></span>
                        {{ getEstadoLabel(o.estado) }}
                      </span>
                    </td>
                    <td>
                      <div class="d-flex align-items-center gap-2">
                        <span class="badge rounded-circle bg-light text-dark border p-2">
                          <i class="bi bi-person-fill"></i>
                        </span>
                        <span class="fw-medium text-dark small">{{ o.tecnicoAsignado }}</span>
                      </div>
                    </td>
                    <td class="text-end">
                      <div class="d-inline-flex gap-1">
                        <button
                          class="btn btn-sm btn-outline-primary"
                          (click)="openDispatchModal(o)"
                          *ngIf="o.estado === 'Pendiente'"
                          title="Asignar técnico y despachar">
                          <i class="bi bi-send me-1"></i>Despachar
                        </button>
                        <button
                          class="btn btn-sm btn-outline-info"
                          (click)="avanzarEstado(o)"
                          *ngIf="o.estado === 'EnRuta'"
                          title="Marcar en ejecución">
                          Iniciar
                        </button>
                        <button
                          class="btn btn-sm btn-outline-success"
                          (click)="marcarCompletado(o.id)"
                          *ngIf="o.estado !== 'Completado'"
                          title="Finalizar orden">
                          <i class="bi bi-check2-lg"></i> Finalizar
                        </button>
                        <button
                          class="btn btn-sm btn-outline-danger"
                          (click)="eliminarOrden(o.id)"
                          title="Eliminar orden">
                          <i class="bi bi-trash3"></i>
                        </button>
                      </div>
                    </td>
                  </tr>
                  <tr *ngIf="ordenesFiltradas.length === 0">
                    <td colspan="7" class="text-center py-5 text-muted">
                      No se encontraron órdenes con los filtros seleccionados.
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>
          </div>
        </div>

        <!-- Columna Derecha: App Móvil Flutter Integrada en el Index -->
        <div class="col-12 col-xl-4" *ngIf="showMobileDemo">
          <div class="mobile-demo-panel">
            <div class="d-flex justify-content-between align-items-center mb-3">
              <div>
                <span class="badge bg-success-subtle text-success border border-success-subtle mb-1">
                  <i class="bi bi-arrow-left-right me-1"></i>Sincronización Bidireccional
                </span>
                <h6 class="brand-heading fw-bold mb-0 text-dark">Vista del Técnico en Terreno</h6>
              </div>
              <a href="./mobile/" target="_blank" rel="noopener" class="btn btn-light btn-sm border" title="Abrir en pantalla completa">
                <i class="bi bi-arrows-fullscreen"></i>
              </a>
            </div>

            <div class="phone-bezel">
              <div class="phone-notch">
                <div class="phone-speaker"></div>
              </div>
              <iframe
                [src]="mobileAppUrl"
                class="phone-iframe"
                title="Demo App Móvil Field Ops">
              </iframe>
            </div>

            <p class="text-center text-muted small mt-3 mb-0">
              Crea una orden en la tabla o avanza un estado en el móvil para ver la sincronización en tiempo real.
            </p>
          </div>
        </div>
      </div>
    </div>

    <!-- Modal Nueva Orden -->
    <div class="light-modal-backdrop" *ngIf="isNewModalOpen" (click)="isNewModalOpen = false">
      <div class="light-modal-card" (click)="$event.stopPropagation()">
        <div class="p-3 px-4 border-bottom d-flex justify-content-between align-items-center bg-light">
          <h6 class="brand-heading fw-bold mb-0"><i class="bi bi-plus-circle-fill text-primary me-2"></i>Nueva Orden de Trabajo</h6>
          <button class="btn-close btn-sm" (click)="isNewModalOpen = false"></button>
        </div>
        <div class="p-4">
          <div class="mb-3">
            <label class="form-label small fw-semibold text-secondary">Cliente / Empresa *</label>
            <input type="text" class="form-control" [(ngModel)]="newOrder.cliente" placeholder="Ej: Agroindustrial Maule Ltda." />
          </div>
          <div class="mb-3">
            <label class="form-label small fw-semibold text-secondary">Dirección en Terreno *</label>
            <input type="text" class="form-control" [(ngModel)]="newOrder.direccion" placeholder="Ej: Av. León Bustos 540, Linares" />
          </div>
          <div class="mb-3">
            <label class="form-label small fw-semibold text-secondary">Servicio Solicitado *</label>
            <input type="text" class="form-control" [(ngModel)]="newOrder.servicio" placeholder="Ej: Configuración Router Industrial" />
          </div>
          <div class="row g-2">
            <div class="col-6">
              <label class="form-label small fw-semibold text-secondary">Prioridad</label>
              <select class="form-select" [(ngModel)]="newOrder.prioridad">
                <option value="Baja">Baja</option>
                <option value="Media">Media</option>
                <option value="Alta">Alta</option>
                <option value="Critica">Crítica</option>
              </select>
            </div>
            <div class="col-6">
              <label class="form-label small fw-semibold text-secondary">Técnico Inicial</label>
              <select class="form-select" [(ngModel)]="newOrder.tecnicoAsignado">
                <option value="Sin Asignar">Sin Asignar</option>
                <option value="Bastian Contreras">Bastian Contreras</option>
                <option value="Carlos Mendoza">Carlos Mendoza</option>
                <option value="Andrea Rojas">Andrea Rojas</option>
              </select>
            </div>
          </div>
        </div>
        <div class="p-3 px-4 border-top bg-light d-flex justify-content-end gap-2">
          <button class="btn btn-outline-secondary btn-sm px-3" (click)="isNewModalOpen = false">Cancelar</button>
          <button
            class="btn btn-primary btn-sm px-4 fw-semibold"
            (click)="crearOrden()"
            [disabled]="!newOrder.cliente.trim() || !newOrder.servicio.trim()">
            Crear Orden
          </button>
        </div>
      </div>
    </div>

    <!-- Modal Despachar Técnico -->
    <div class="light-modal-backdrop" *ngIf="isDispatchModalOpen" (click)="isDispatchModalOpen = false">
      <div class="light-modal-card" style="max-width: 400px;" (click)="$event.stopPropagation()">
        <div class="p-3 px-4 border-bottom d-flex justify-content-between align-items-center bg-light">
          <h6 class="brand-heading fw-bold mb-0"><i class="bi bi-truck text-primary me-2"></i>Despachar Orden #{{ selectedOrder?.id }}</h6>
          <button class="btn-close btn-sm" (click)="isDispatchModalOpen = false"></button>
        </div>
        <div class="p-4">
          <p class="small text-muted mb-3">Selecciona el especialista de terreno que atenderá a <strong>{{ selectedOrder?.cliente }}</strong>:</p>
          <select class="form-select" [(ngModel)]="selectedTechnician">
            <option value="Bastian Contreras">Bastian Contreras (Nivel 2)</option>
            <option value="Carlos Mendoza">Carlos Mendoza (Infraestructura)</option>
            <option value="Andrea Rojas">Andrea Rojas (Redes & IoT)</option>
          </select>
        </div>
        <div class="p-3 px-4 border-top bg-light d-flex justify-content-end gap-2">
          <button class="btn btn-outline-secondary btn-sm px-3" (click)="isDispatchModalOpen = false">Cancelar</button>
          <button class="btn btn-primary btn-sm px-4 fw-semibold" (click)="confirmarDespacho()">Confirmar Envío</button>
        </div>
      </div>
    </div>
  `
})
export class AppComponent implements OnInit {
  ordenes: WorkOrder[] = [];
  estados: EstadoOrden[] = ['Pendiente', 'EnRuta', 'EnProceso', 'Completado'];
  searchTerm = '';
  filterEstado = 'Todos';

  // Demo Dual integrada
  showMobileDemo = true;
  mobileAppUrl: SafeResourceUrl;

  // Modales
  isNewModalOpen = false;
  newOrder: Omit<WorkOrder, 'id'> = {
    cliente: '',
    direccion: '',
    servicio: '',
    estado: 'Pendiente',
    prioridad: 'Media',
    tecnicoAsignado: 'Sin Asignar',
    fechaProgramada: new Date().toISOString()
  };

  isDispatchModalOpen = false;
  selectedOrder: WorkOrder | null = null;
  selectedTechnician = 'Bastian Contreras';

  constructor(
    private workOrderService: WorkOrderService,
    private sanitizer: DomSanitizer,
    private cdr: ChangeDetectorRef
  ) {
    this.mobileAppUrl = this.sanitizer.bypassSecurityTrustResourceUrl('./mobile/');
  }

  ngOnInit(): void {
    this.workOrderService.orders$.subscribe(data => {
      this.ordenes = data;
      this.cdr.detectChanges();
    });
  }

  get ordenesFiltradas(): WorkOrder[] {
    return this.ordenes.filter(o => {
      const matchesEstado = this.filterEstado === 'Todos' || o.estado === this.filterEstado;
      const term = this.searchTerm.toLowerCase().trim();
      const matchesSearch = !term ||
        o.cliente.toLowerCase().includes(term) ||
        o.servicio.toLowerCase().includes(term) ||
        o.tecnicoAsignado.toLowerCase().includes(term);
      return matchesEstado && matchesSearch;
    });
  }

  toggleMobileDemo(): void {
    this.showMobileDemo = !this.showMobileDemo;
  }

  restaurarDemo(): void {
    this.workOrderService.restaurarDemo();
  }

  contarPorEstado(estado: EstadoOrden): number {
    return this.ordenes.filter(o => o.estado === estado).length;
  }

  getEstadoLabel(estado: EstadoOrden): string {
    switch (estado) {
      case 'Pendiente': return 'Pendiente';
      case 'EnRuta': return 'En Ruta';
      case 'EnProceso': return 'En Proceso';
      case 'Completado': return 'Completado';
    }
  }

  getKpiIconBg(estado: EstadoOrden): string {
    switch (estado) {
      case 'Pendiente': return 'bg-secondary-subtle text-secondary';
      case 'EnRuta': return 'bg-warning-subtle text-warning-emphasis';
      case 'EnProceso': return 'bg-primary-subtle text-primary';
      case 'Completado': return 'bg-success-subtle text-success';
    }
  }

  getIconClass(estado: EstadoOrden): string {
    switch (estado) {
      case 'Pendiente': return 'bi-clock-history';
      case 'EnRuta': return 'bi-truck';
      case 'EnProceso': return 'bi-gear-wide-connected';
      case 'Completado': return 'bi-check-circle-fill';
    }
  }

  getStatusPillClass(estado: EstadoOrden): string {
    switch (estado) {
      case 'Pendiente': return 'status-pendiente';
      case 'EnRuta': return 'status-enruta';
      case 'EnProceso': return 'status-enproceso';
      case 'Completado': return 'status-completado';
    }
  }

  getPriorityBadge(prioridad: string): string {
    switch (prioridad) {
      case 'Critica': return 'bg-danger-subtle text-danger border border-danger-subtle';
      case 'Alta': return 'bg-warning-subtle text-warning-emphasis border border-warning-subtle';
      case 'Media': return 'bg-info-subtle text-info-emphasis border border-info-subtle';
      default: return 'bg-light text-secondary border';
    }
  }

  openNewOrderModal(): void {
    this.newOrder = {
      cliente: '',
      direccion: '',
      servicio: '',
      estado: 'Pendiente',
      prioridad: 'Media',
      tecnicoAsignado: 'Sin Asignar',
      fechaProgramada: new Date().toISOString()
    };
    this.isNewModalOpen = true;
  }

  crearOrden(): void {
    if (!this.newOrder.cliente.trim() || !this.newOrder.servicio.trim()) return;
    const estadoInicial: EstadoOrden = this.newOrder.tecnicoAsignado !== 'Sin Asignar' ? 'EnRuta' : 'Pendiente';
    this.workOrderService.agregarOrden({
      ...this.newOrder,
      estado: estadoInicial,
      fechaProgramada: new Date().toISOString()
    });
    this.isNewModalOpen = false;
  }

  openDispatchModal(order: WorkOrder): void {
    this.selectedOrder = order;
    this.selectedTechnician = 'Bastian Contreras';
    this.isDispatchModalOpen = true;
  }

  confirmarDespacho(): void {
    if (!this.selectedOrder) return;
    this.workOrderService.cambiarEstado(this.selectedOrder.id, 'EnRuta', this.selectedTechnician);
    this.isDispatchModalOpen = false;
  }

  avanzarEstado(order: WorkOrder): void {
    this.workOrderService.cambiarEstado(order.id, 'EnProceso');
  }

  marcarCompletado(id: number): void {
    this.workOrderService.cambiarEstado(id, 'Completado');
  }

  eliminarOrden(id: number): void {
    this.workOrderService.eliminarOrden(id);
  }
}