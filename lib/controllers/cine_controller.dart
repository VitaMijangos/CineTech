import '../models/pelicula.dart';
import '../models/ticket.dart';
import '../models/asiento.dart';

class CineController {
  static const double cargoServicio = 25.50;

  final List<Pelicula> cartelera = [
    Pelicula(
      id: 1,
      titulo: 'Avengers: Secret Wars',
      clasificacion: '+12',
      precioBase: 75.00,
      sinopsis:
          'Los héroes más poderosos deben reunirse nuevamente para enfrentar '
          'una amenaza que pone en riesgo la estabilidad del multiverso.',
      imagen: 'assets/images/avengers.jpg',
    ),

    Pelicula(
      id: 2,
      titulo: 'Spirited Away',
      clasificacion: 'ATP',
      precioBase: 120.00,
      sinopsis:
          'Chihiro entra accidentalmente en un mundo habitado por espíritus. '
          'Para rescatar a sus padres deberá trabajar en una misteriosa casa '
          'de baños y aprender a ser valiente.',
      imagen: 'assets/images/spirited_away.jpg',
    ),
    Pelicula(
      id: 3,
      titulo: 'El Conjuro',
      clasificacion: '+18',
      precioBase: 140.00,
      sinopsis:
          'Una familia comienza a experimentar fenómenos paranormales dentro '
          'de su nueva casa y solicita la ayuda de dos investigadores expertos '
          'en sucesos sobrenaturales.',
      imagen: 'assets/images/el_conjuro.jpg',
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

  final List<Asiento> asientos = [
    const Asiento(codigo: 'A1'),
    const Asiento(codigo: 'A2'),
    const Asiento(codigo: 'A3', ocupado: true),
    const Asiento(codigo: 'A4'),
    const Asiento(codigo: 'A5'),
    const Asiento(codigo: 'A6'),

    const Asiento(codigo: 'B1'),
    const Asiento(codigo: 'B2'),
    const Asiento(codigo: 'B3'),
    const Asiento(codigo: 'B4'),
    const Asiento(codigo: 'B5', ocupado: true),
    const Asiento(codigo: 'B6'),

    const Asiento(codigo: 'C1'),
    const Asiento(codigo: 'C2'),
    const Asiento(codigo: 'C3'),
    const Asiento(codigo: 'C4'),
    const Asiento(codigo: 'C5'),
    const Asiento(codigo: 'C6'),

    const Asiento(codigo: 'D1'),
    const Asiento(codigo: 'D2', ocupado: true),
    const Asiento(codigo: 'D3'),
    const Asiento(codigo: 'D4'),
    const Asiento(codigo: 'D5'),
    const Asiento(codigo: 'D6'),

    const Asiento(codigo: 'E1'),
    const Asiento(codigo: 'E2'),
    const Asiento(codigo: 'E3'),
    const Asiento(codigo: 'E4'),
    const Asiento(codigo: 'E5'),
    const Asiento(codigo: 'E6'),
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

  String? validarAsientos({
    required int totalBoletos,
    required int totalAsientosSeleccionados,
  }) {
    if (totalAsientosSeleccionados < totalBoletos) {
      return 'Debes seleccionar $totalBoletos asiento(s).';
    }

    if (totalAsientosSeleccionados > totalBoletos) {
      return 'Solo puedes seleccionar $totalBoletos asiento(s).';
    }

    return null;
  }

  Ticket calcularCompra({
    required Pelicula pelicula,
    required int generales,
    required int estudiantes,
    required int terceraEdad,
    required String dia,
    required List<String> asientos,
  }) {
    {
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
        asientos: asientos,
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
}
