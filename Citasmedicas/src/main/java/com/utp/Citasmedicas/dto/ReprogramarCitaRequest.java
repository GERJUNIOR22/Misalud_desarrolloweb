package com.utp.Citasmedicas.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.time.LocalDate;
import java.time.LocalTime;

public class ReprogramarCitaRequest {

    @NotNull(message = "La nueva fecha es obligatoria")
    private LocalDate fecha;

    @NotNull(message = "La nueva hora es obligatoria")
    private LocalTime hora;

    @Size(max = 300, message = "La observacion no puede superar 300 caracteres")
    private String observacion;

    public LocalDate getFecha() { return fecha; }
    public void setFecha(LocalDate fecha) { this.fecha = fecha; }

    public LocalTime getHora() { return hora; }
    public void setHora(LocalTime hora) { this.hora = hora; }

    public String getObservacion() { return observacion; }
    public void setObservacion(String observacion) { this.observacion = observacion; }
}
