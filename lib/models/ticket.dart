import 'pelicula.dart';

class Ticket {
  final Pelicula pelicula;
  final int boletosGenerales;
  final int boletosEstudiante;
  final int boletosTerceraEdad;
  final String dia;

  final List<String> asientos;

  final double subtotalGeneral;
  final double subtotalEstudiante;
  final double subtotalTerceraEdad;

  final double descuentoMiercoles;
  final double descuentoTotal;
  final double cargoServicio;
  final double totalFinal;

  Ticket({
    required this.pelicula,
    required this.boletosGenerales,
    required this.boletosEstudiante,
    required this.boletosTerceraEdad,
    required this.dia,
    required this.asientos,
    required this.subtotalGeneral,
    required this.subtotalEstudiante,
    required this.subtotalTerceraEdad,
    required this.descuentoMiercoles,
    required this.descuentoTotal,
    required this.cargoServicio,
    required this.totalFinal,
  });

  int get totalBoletos {
    return boletosGenerales + boletosEstudiante + boletosTerceraEdad;
  }
}
