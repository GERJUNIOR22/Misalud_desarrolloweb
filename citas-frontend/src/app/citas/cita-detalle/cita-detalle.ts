import { Component, computed, inject, OnInit, signal } from '@angular/core';
import { HttpErrorResponse } from '@angular/common/http';
import { FormControl, ReactiveFormsModule, Validators } from '@angular/forms';
import { ActivatedRoute, RouterLink } from '@angular/router';
import {
  accionesPosibles,
  Cita,
  ETIQUETA_ACCION,
  EstadoCita,
  PARTICIPIO_ESTADO,
} from '../../models/cita';
import { Horario } from '../../models/doctor';
import { AuthService } from '../../services/auth.service';
import { CitasService } from '../../services/citas.service';
import { mensajeDeError } from '../../utils/errores';

// Vista de DETALLE: /citas/:codigo  (ruta con parametro)
@Component({
  selector: 'app-cita-detalle',
  imports: [RouterLink, ReactiveFormsModule],
  templateUrl: './cita-detalle.html',
  styleUrl: './cita-detalle.scss',
})
export class CitaDetalle implements OnInit {
  private route = inject(ActivatedRoute);
  private servicio = inject(CitasService);
  private auth = inject(AuthService);

  // Lee el parametro ":codigo" de la URL con ActivatedRoute
  codigo = this.route.snapshot.paramMap.get('codigo');

  cita = signal<Cita | null>(null);
  cargando = signal(false);
  error = signal('');
  mensaje = signal('');

  // Reprogramacion
  reprogramando = signal(false);
  cargandoHorarios = signal(false);
  guardandoReprogramacion = signal(false);
  horarios = signal<Horario[]>([]);
  horaSeleccionada = signal('');
  readonly hoy = new Date().toISOString().slice(0, 10);

  nuevaFecha = new FormControl(this.hoy, {
    nonNullable: true,
    validators: [Validators.required],
  });

  // Observacion opcional que el medico/admin deja al cambiar el estado o reprogramar
  observacion = new FormControl('', {
    nonNullable: true,
    validators: [Validators.maxLength(300)],
  });

  // Tanto el ADMIN como el MEDICO pueden cancelar una cita activa (ej. por imprevisto del doctor)
  puedeCancelar = computed(() => {
    const estado = this.cita()?.estado;
    const rol = this.auth.rol();
    return (rol === 'ADMIN' || rol === 'MEDICO') && (estado === 'PENDIENTE' || estado === 'CONFIRMADA');
  });

  // Se puede reprogramar cualquier cita que no haya sido COMPLETADA (especialmente CANCELADA o RECHAZADA)
  puedeReprogramar = computed(() => {
    const estado = this.cita()?.estado;
    const rol = this.auth.rol();
    return (rol === 'ADMIN' || rol === 'MEDICO') && !!estado && estado !== 'COMPLETADA';
  });

  fueCanceladaORechazada = computed(() => {
    const estado = this.cita()?.estado;
    return estado === 'CANCELADA' || estado === 'RECHAZADA';
  });

  // El MEDICO y el ADMIN gestionan la cita: Confirmar, Rechazar o Completar segun su estado
  acciones = computed(() => {
    const rol = this.auth.rol();
    return rol === 'MEDICO' || rol === 'ADMIN' ? accionesPosibles(this.cita()?.estado) : [];
  });

  etiqueta(estado: EstadoCita): string {
    return ETIQUETA_ACCION[estado] ?? estado;
  }

  ngOnInit(): void {
    if (!this.codigo) {
      this.error.set('No se indico el codigo de la cita.');
      return;
    }

    this.cargando.set(true);
    this.servicio.buscar(this.codigo).subscribe({
      next: (cita) => {
        this.cita.set(cita);
        this.cargando.set(false);
      },
      error: (err: HttpErrorResponse) => {
        this.error.set(mensajeDeError(err, 'No se pudo cargar la cita.'));
        this.cargando.set(false);
      },
    });
  }

  cancelar(): void {
    this.cambiarEstado('CANCELADA');
  }

  // PUT /api/citas/{codigo}/estado  con la observacion opcional
  cambiarEstado(estado: EstadoCita): void {
    if (!this.codigo) return;

    if (this.observacion.invalid) {
      this.observacion.markAsTouched();
      return;
    }

    this.error.set('');
    this.mensaje.set('');
    const texto = this.observacion.value.trim();

    this.servicio.cambiarEstado(this.codigo, estado, texto || undefined).subscribe({
      next: (actualizada) => {
        this.cita.set(actualizada);
        this.observacion.reset('');
        this.mensaje.set(`La cita ${actualizada.codigo} ${PARTICIPIO_ESTADO[estado]}.`);
      },
      error: (err: HttpErrorResponse) => {
        this.error.set(mensajeDeError(err, 'No se pudo cambiar el estado de la cita.'));
      },
    });
  }

  abrirReprogramacion(): void {
    this.error.set('');
    this.mensaje.set('');
    this.reprogramando.set(true);
    this.horaSeleccionada.set('');
    const fechaBase = this.cita()?.fecha && this.cita()!.fecha >= this.hoy ? this.cita()!.fecha : this.hoy;
    this.nuevaFecha.setValue(fechaBase);
    this.cargarDisponibilidad();
  }

  cerrarReprogramacion(): void {
    this.reprogramando.set(false);
    this.horaSeleccionada.set('');
    this.horarios.set([]);
  }

  cargarDisponibilidad(): void {
    const c = this.cita();
    const fecha = this.nuevaFecha.value;
    if (!c || !fecha) return;

    this.cargandoHorarios.set(true);
    this.horaSeleccionada.set('');
    this.servicio.disponibilidad(c.doctor.colegiatura, fecha).subscribe({
      next: (slots) => {
        this.horarios.set(slots);
        this.cargandoHorarios.set(false);
      },
      error: (err: HttpErrorResponse) => {
        this.error.set(mensajeDeError(err, 'No se pudo cargar la disponibilidad del doctor.'));
        this.cargandoHorarios.set(false);
      },
    });
  }

  confirmarReprogramacion(): void {
    if (!this.codigo || !this.nuevaFecha.value || !this.horaSeleccionada()) {
      this.error.set('Seleccione la nueva fecha y un horario disponible.');
      return;
    }
    if (this.observacion.invalid) {
      this.observacion.markAsTouched();
      return;
    }

    this.error.set('');
    this.mensaje.set('');
    this.guardandoReprogramacion.set(true);
    const texto = this.observacion.value.trim();

    this.servicio
      .reprogramar(this.codigo, this.nuevaFecha.value, this.horaSeleccionada(), texto || undefined)
      .subscribe({
        next: (actualizada) => {
          this.cita.set(actualizada);
          this.guardandoReprogramacion.set(false);
          this.reprogramando.set(false);
          this.horaSeleccionada.set('');
          this.observacion.reset('');
          this.mensaje.set(
            `La cita ${actualizada.codigo} fue reprogramada para el ${actualizada.fecha} a las ${actualizada.hora.slice(0, 5)}.`
          );
        },
        error: (err: HttpErrorResponse) => {
          this.guardandoReprogramacion.set(false);
          this.error.set(mensajeDeError(err, 'No se pudo reprogramar la cita.'));
        },
      });
  }
}
