import { inject, Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { API_URL } from '../config/api';
import { Horario } from '../models/doctor';
import { DatosDni } from '../models/paciente';
import {
  DoctorPublico,
  EspecialidadPublica,
  ReservaPublicaRequest,
  ReservaPublicaResponse,
} from '../models/publico';

@Injectable({ providedIn: 'root' })
export class PublicoService {
  private http = inject(HttpClient);
  private api = `${API_URL}/api/publico`;

  especialidades() {
    return this.http.get<EspecialidadPublica[]>(`${this.api}/especialidades`);
  }

  doctores(idEspecialidad: number) {
    return this.http.get<DoctorPublico[]>(`${this.api}/doctores`, {
      params: { idEspecialidad },
    });
  }

  disponibilidad(colegiatura: string, fecha: string) {
    return this.http.get<Horario[]>(`${this.api}/disponibilidad`, { params: { colegiatura, fecha } });
  }

  consultarDni(dni: string) {
    return this.http.get<DatosDni>(`${this.api}/consulta-dni/${encodeURIComponent(dni)}`);
  }

  reservar(datos: ReservaPublicaRequest) {
    return this.http.post<ReservaPublicaResponse>(`${this.api}/reservas`, datos);
  }

  consultarPorDni(dni: string) {
    return this.http.get<ReservaPublicaResponse[]>(`${this.api}/citas`, { params: { dni } });
  }

  consultar(codigo: string, dni: string) {
    return this.http.get<ReservaPublicaResponse>(`${this.api}/citas/${encodeURIComponent(codigo)}`, {
      params: { dni },
    });
  }

  // Paciente confirma o rechaza una cita reprogramada
  responderReprogramacion(codigo: string, dni: string, aceptar: boolean) {
    return this.http.put<ReservaPublicaResponse>(
      `${this.api}/citas/${encodeURIComponent(codigo)}/reprogramacion`,
      null,
      { params: { dni, aceptar } },
    );
  }
}
