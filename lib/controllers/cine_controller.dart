import '../models/pelicula.dart';
import '../models/ticket.dart';

class CineController {
  static const double cargoServicio = 25.50;

  final List<Pelicula> cartelera = [
    Pelicula(
      id: 1,
      titulo: 'Avengers: Secret Wars',
      clasificacion: '+12',
      precioBase: 75.00,
    ),
    Pelicula(
      id: 2,
      titulo: 'Spirited Away',
      clasificacion: 'ATP',
      precioBase: 120.00,
    ),
    Pelicula(
      id: 3,
      titulo: 'El conjuro',
      clasificacion: '+18',
      precioBase: 140.00,
    ),
  ];

  final List<String> dias = [
    'Lunes',
    'Martes',
    'Miércoles',
    'Jueves',
    'Viernes',
    'Sábado',
    'Domingo',
  ];

  String? validarCantidades({
    required String generalesTexto,
    required String estudiantesTexto,
    required String terceraEdadTexto,
  }) {
    final int? generales = int.tryParse(generalesTexto);
    final int? estudiantes = int.tryParse(estudiantesTexto);
    final int? terceraEdad = int.tryParse(terceraEdadTexto);

    if (generales == null || estudiantes == null || terceraEdad == null) {
      return 'Ingresa únicamente números enteros.';
    }

    if (generales < 0 || estudiantes < 0 || terceraEdad < 0) {
      return 'No se permiten cantidades negativas.';
    }

    final int total = generales + estudiantes + terceraEdad;

    if (total == 0) {
      return 'Debes comprar al menos un boleto.';
    }

    if (total > 10) {
      return 'No puedes comprar más de 10 boletos.';
    }

    return null;
  }

  Ticket calcularCompra({
    required Pelicula pelicula,
    required int generales,
    required int estudiantes,
    required int terceraEdad,
    required String dia,
  }) {
    final double precioGeneralSinDescuento = generales * pelicula.precioBase;

    final double precioEstudianteSinDescuento =
        estudiantes * pelicula.precioBase;

    final double precioTerceraEdadSinDescuento =
        terceraEdad * pelicula.precioBase;

    final double subtotalGeneral = precioGeneralSinDescuento;

    final double subtotalEstudiante = precioEstudianteSinDescuento * 0.80;

    final double subtotalTerceraEdad = precioTerceraEdadSinDescuento * 0.50;

    final double totalNeto =
        subtotalGeneral + subtotalEstudiante + subtotalTerceraEdad;

    double descuentoMiercoles = 0;

    if (dia == 'Miércoles') {
      descuentoMiercoles = totalNeto * 0.10;
    }

    final double descuentoEstudiantes =
        precioEstudianteSinDescuento - subtotalEstudiante;

    final double descuentoTerceraEdad =
        precioTerceraEdadSinDescuento - subtotalTerceraEdad;

    final double descuentoTotal =
        descuentoEstudiantes + descuentoTerceraEdad + descuentoMiercoles;

    final double totalFinal = totalNeto - descuentoMiercoles + cargoServicio;

    return Ticket(
      pelicula: pelicula,
      boletosGenerales: generales,
      boletosEstudiante: estudiantes,
      boletosTerceraEdad: terceraEdad,
      dia: dia,
      subtotalGeneral: subtotalGeneral,
      subtotalEstudiante: subtotalEstudiante,
      subtotalTerceraEdad: subtotalTerceraEdad,
      descuentoMiercoles: descuentoMiercoles,
      descuentoTotal: descuentoTotal,
      cargoServicio: cargoServicio,
      totalFinal: totalFinal,
    );
  }
}
