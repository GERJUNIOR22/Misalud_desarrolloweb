import { Component, inject, OnInit, signal } from '@angular/core';
import { DecimalPipe, Location } from '@angular/common';
import { HttpErrorResponse } from '@angular/common/http';
import { FormControl, FormGroup, ReactiveFormsModule, Validators } from '@angular/forms';
import { RouterLink } from '@angular/router';
import { ConsultaEstado, ReservaPublicaResponse } from '../../models/publico';
import { PublicoService } from '../../services/publico.service';
import { mensajeDeError } from '../../utils/errores';

type Modo = 'codigo' | 'dni';

// Consulta de una cita con codigo + DNI, o solo con DNI si se olvido el codigo.
// Tambien es la pantalla de confirmacion al reservar.
@Component({
  selector: 'app-mi-cita',
  imports: [ReactiveFormsModule, RouterLink, DecimalPipe],
  templateUrl: './mi-cita.html',
  styleUrl: './mi-cita.scss',
})
export class MiCita implements OnInit {
  private publico = inject(PublicoService);
  private ubicacion = inject(Location);

  modo = signal<Modo>('codigo');

  formulario = new FormGroup({
    codigo: new FormControl('', {
      nonNullable: true,
      validators: [Validators.required, Validators.pattern(/^CIT-\d{5}$/i)],
    }),
    dni: new FormControl('', {
      nonNullable: true,
      validators: [Validators.required, Validators.pattern(/^\d{8}$/)],
    }),
  });

  reserva = signal<ReservaPublicaResponse | null>(null);
  lista = signal<ReservaPublicaResponse[]>([]); // resultados de la busqueda solo con DNI
  cargando = signal(false);
  respondiendo = signal(false);
  error = signal('');
  avisoRespuesta = signal('');
  esNueva = signal(false); // true cuando se llega justo despues de reservar

  ngOnInit(): void {
    // Si se llega desde la portada o desde la reserva, el codigo y el DNI vienen en el "state"
    const estado = (this.ubicacion.getState() ?? {}) as ConsultaEstado;
    if (estado.codigo && estado.dni) {
      this.formulario.setValue({ codigo: estado.codigo, dni: estado.dni });
      this.esNueva.set(!!estado.nueva);
      this.buscar();
    } else if (estado.dni) {
      // Llego solo con DNI (no recordaba el codigo): se listan sus citas
      this.modo.set('dni');
      this.formulario.controls.dni.setValue(estado.dni);
      this.buscarPorDni();
    }
  }

  cambiarModo(modo: Modo): void {
    this.modo.set(modo);
    this.error.set('');
    this.lista.set([]);
    this.formulario.controls.codigo.setValue('');
    this.formulario.markAsUntouched();
  }

  consultar(): void {
    const codigo = this.formulario.controls.codigo;
    const dni = this.formulario.controls.dni;

    if (this.modo() === 'dni') {
      if (dni.invalid) {
        dni.markAsTouched();
        return;
      }
      this.buscarPorDni();
      return;
    }

    if (this.formulario.invalid) {
      this.formulario.markAllAsTouched();
      return;
    }
    this.esNueva.set(false);
    this.buscar();
  }

  // Elegir una cita de la lista de resultados
  verCita(r: ReservaPublicaResponse): void {
    this.esNueva.set(false);
    this.avisoRespuesta.set('');
    this.error.set('');
    this.reserva.set(r);
  }

  // Volver desde el detalle a la lista (o al formulario si fue busqueda por codigo)
  volverALista(): void {
    this.avisoRespuesta.set('');
    this.error.set('');
    this.reserva.set(null);
  }

  responderReprogramacion(aceptar: boolean): void {
    const r = this.reserva();
    if (!r) return;

    this.respondiendo.set(true);
    this.error.set('');
    this.avisoRespuesta.set('');

    this.publico.responderReprogramacion(r.codigoCita, r.dniPaciente, aceptar).subscribe({
      next: (actualizada) => {
        this.reserva.set(actualizada);
        this.lista.update((items) =>
          items.map((item) => (item.codigoCita === actualizada.codigoCita ? actualizada : item)),
        );
        this.respondiendo.set(false);
        this.avisoRespuesta.set(
          aceptar
            ? '¡Gracias! Confirmaste el nuevo horario de tu cita.'
            : 'La cita fue cancelada. Si deseas otro horario, puedes reservar o comunicarte con la clínica.',
        );
      },
      error: (err: HttpErrorResponse) => {
        this.respondiendo.set(false);
        this.error.set(mensajeDeError(err, 'No se pudo registrar tu respuesta. Intenta de nuevo.'));
      },
    });
  }

  private buscarPorDni(): void {
    const dni = this.formulario.controls.dni.value.trim();

    this.cargando.set(true);
    this.error.set('');
    this.reserva.set(null);
    this.lista.set([]);

    this.publico.consultarPorDni(dni).subscribe({
      next: (datos) => {
        this.cargando.set(false);
        if (datos.length === 1) {
          this.reserva.set(datos[0]); // una sola cita: se muestra directo
        } else {
          this.lista.set(datos);
        }
      },
      error: (err: HttpErrorResponse) => {
        this.error.set(mensajeDeError(err, 'No se pudo consultar. Intente de nuevo.'));
        this.cargando.set(false);
      },
    });
  }

  private buscar(): void {
    const { codigo, dni } = this.formulario.getRawValue();

    this.cargando.set(true);
    this.error.set('');
    this.reserva.set(null);

    this.publico.consultar(codigo.trim().toUpperCase(), dni.trim()).subscribe({
      next: (datos) => {
        this.reserva.set(datos);
        this.cargando.set(false);
      },
      error: (err: HttpErrorResponse) => {
        // Ej: "No se encontro una cita con ese codigo y DNI"
        this.error.set(mensajeDeError(err, 'No se pudo consultar la cita. Intente de nuevo.'));
        this.cargando.set(false);
      },
    });
  }
}
