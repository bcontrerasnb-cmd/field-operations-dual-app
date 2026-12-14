import { Injectable, NgZone, Inject, PLATFORM_ID } from '@angular/core';
import { isPlatformBrowser } from '@angular/common';
import { BehaviorSubject, Observable } from 'rxjs';
import { WorkOrder, EstadoOrden } from '../models/work-order.model';

@Injectable({
  providedIn: 'root'
})
export class WorkOrderService {
  private readonly STORAGE_KEY = 'fieldops_orders_v1';

  private initialOrders: WorkOrder[] = [
    {
      id: 101,
      cliente: 'Empresa Logística S.A.',
      direccion: 'Av. Central 456, Santiago',
      servicio: 'Mantenimiento Preventivo de Servidor',
      estado: 'EnRuta',
      prioridad: 'Alta',
      tecnicoAsignado: 'Bastian Contreras',
      fechaProgramada: new Date().toISOString()
    },
    {
      id: 102,
      cliente: 'Distribuidora Maule',
      direccion: 'Calle Comercio 123, Linares',
      servicio: 'Instalación Punto de Red IoT',
      estado: 'Pendiente',
      prioridad: 'Media',
      tecnicoAsignado: 'Sin Asignar',
      fechaProgramada: new Date().toISOString()
    },
    {
      id: 103,
      cliente: 'Clínica San Gabriel',
      direccion: 'Av. Brasil 789, Santiago',
      servicio: 'Revisión Enlace Móvil N2',
      estado: 'EnProceso',
      prioridad: 'Critica',
      tecnicoAsignado: 'Carlos Mendoza',
      fechaProgramada: new Date().toISOString()
    },
    {
      id: 104,
      cliente: 'Supermercado Central',
      direccion: 'Calle Independencia 88, Linares',
      servicio: 'Reemplazo de Terminal POS',
      estado: 'Completado',
      prioridad: 'Baja',
      tecnicoAsignado: 'Bastian Contreras',
      fechaProgramada: new Date().toISOString()
    }
  ];

  private ordersSubject = new BehaviorSubject<WorkOrder[]>(this.initialOrders);
  orders$: Observable<WorkOrder[]> = this.ordersSubject.asObservable();

  constructor(
    private ngZone: NgZone,
    @Inject(PLATFORM_ID) private platformId: Object
  ) {
    if (isPlatformBrowser(this.platformId)) {
      this.loadFromStorage();

      window.addEventListener('storage', (event: StorageEvent) => {
        if (event.key === this.STORAGE_KEY && event.newValue) {
          this.ngZone.run(() => {
            try {
              const parsed: WorkOrder[] = JSON.parse(event.newValue!);
              this.ordersSubject.next(parsed);
            } catch (e) {
              console.error('Error sincronizando órdenes desde móvil:', e);
            }
          });
        }
      });
    }
  }

  private loadFromStorage(): void {
    try {
      const saved = localStorage.getItem(this.STORAGE_KEY);
      if (saved) {
        const parsed: WorkOrder[] = JSON.parse(saved);
        if (Array.isArray(parsed)) {
          this.ordersSubject.next(parsed);
          return;
        }
      }
      this.persist(this.initialOrders);
    } catch {
      this.ordersSubject.next(this.initialOrders);
    }
  }

  private persist(orders: WorkOrder[]): void {
    this.ordersSubject.next(orders);
    if (isPlatformBrowser(this.platformId)) {
      localStorage.setItem(this.STORAGE_KEY, JSON.stringify(orders));
    }
  }

  getOrders(): WorkOrder[] {
    return this.ordersSubject.getValue();
  }

  cambiarEstado(id: number, nuevoEstado: EstadoOrden, nuevoTecnico?: string): void {
    const currentOrders = this.getOrders().map(order => {
      if (order.id === id) {
        return {
          ...order,
          estado: nuevoEstado,
          tecnicoAsignado: nuevoTecnico || order.tecnicoAsignado
        };
      }
      return order;
    });
    this.persist(currentOrders);
  }

  agregarOrden(nuevaOrden: Omit<WorkOrder, 'id'>): void {
    const orders = this.getOrders();
    const nextId = orders.length > 0 ? Math.max(...orders.map(o => o.id)) + 1 : 101;
    const item: WorkOrder = { ...nuevaOrden, id: nextId };
    this.persist([item, ...orders]);
  }

  eliminarOrden(id: number): void {
    const filtered = this.getOrders().filter(o => o.id !== id);
    this.persist(filtered);
  }

  restaurarDemo(): void {
    const reset = this.initialOrders.map(o => ({ ...o, fechaProgramada: new Date().toISOString() }));
    this.persist(reset);
  }
}