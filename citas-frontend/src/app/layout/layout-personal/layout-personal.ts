import { Component, computed, inject, OnInit, signal } from '@angular/core';
import { Router, RouterLink, RouterLinkActive, RouterOutlet } from '@angular/router';
import { AuthService } from '../../services/auth.service';
import { DoctoresService } from '../../services/doctores.service';
import { Footer } from '../footer/footer';

@Component({
  selector: 'app-layout-personal',
  imports: [RouterOutlet, RouterLink, RouterLinkActive, Footer],
  templateUrl: './layout-personal.html',
  styleUrl: './layout-personal.scss',
})
export class LayoutPersonal implements OnInit {
  auth = inject(AuthService);
  private doctoresService = inject(DoctoresService);
  private router = inject(Router);

  sidebarAbierto = signal(true);
  menuMovilAbierto = signal(false);
  nombreMedico = signal('');

  etiquetaRol = computed(() => {
    switch (this.auth.rol()) {
      case 'ADMIN':
        return 'Administrador Principal';
      case 'MEDICO':
        return this.nombreMedico() || 'Médico';
      default:
        return 'Personal';
    }
  });

  ngOnInit(): void {
    if (this.auth.rol() === 'MEDICO') {
      this.doctoresService.miPerfil().subscribe({
        next: (doc) => this.nombreMedico.set(`Dr. ${doc.nombres} ${doc.apellidos}`),
        error: () => { },
      });
    }
  }

  alternarSidebar(): void {
    if (window.innerWidth <= 900) {
      this.menuMovilAbierto.update((v) => !v);
    } else {
      this.sidebarAbierto.update((v) => !v);
    }
  }

  cerrarMenuMovil(): void {
    this.menuMovilAbierto.set(false);
  }

  salir(): void {
    this.auth.logout();
    this.router.navigate(['/login']);
  }
}
