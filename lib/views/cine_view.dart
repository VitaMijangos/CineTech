import 'package:flutter/material.dart';

import '../controllers/cine_controller.dart';
import '../models/asiento.dart';
import '../models/pelicula.dart';
import '../models/ticket.dart';

class CineView extends StatefulWidget {
  const CineView({super.key});

  @override
  State<CineView> createState() => _CineViewState();
}

class _CineViewState extends State<CineView> {
  final CineController controller = CineController();

  final TextEditingController generalesController = TextEditingController(
    text: '0',
  );

  final TextEditingController estudiantesController = TextEditingController(
    text: '0',
  );

  final TextEditingController terceraEdadController = TextEditingController(
    text: '0',
  );

  Pelicula? peliculaSeleccionada;
  String diaSeleccionado = 'Lunes';
  Ticket? ticket;

  final Set<String> asientosSeleccionados = {};

  @override
  void initState() {
    super.initState();
    peliculaSeleccionada = controller.cartelera.first;
  }

  @override
  void dispose() {
    generalesController.dispose();
    estudiantesController.dispose();
    terceraEdadController.dispose();
    super.dispose();
  }

  int obtenerTotalBoletos() {
    final int generales = int.tryParse(generalesController.text.trim()) ?? 0;

    final int estudiantes =
        int.tryParse(estudiantesController.text.trim()) ?? 0;

    final int terceraEdad =
        int.tryParse(terceraEdadController.text.trim()) ?? 0;

    return generales + estudiantes + terceraEdad;
  }

  void seleccionarAsiento(Asiento asiento) {
    if (asiento.ocupado) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Este asiento ya está ocupado.')),
      );
      return;
    }

    final int totalBoletos = obtenerTotalBoletos();

    if (totalBoletos == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Primero indica la cantidad de boletos.')),
      );
      return;
    }

    if (asientosSeleccionados.contains(asiento.codigo)) {
      setState(() {
        asientosSeleccionados.remove(asiento.codigo);
        ticket = null;
      });
      return;
    }

    if (asientosSeleccionados.length >= totalBoletos) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Solo puedes seleccionar $totalBoletos asiento(s).'),
          backgroundColor: Colors.red.shade900,
        ),
      );
      return;
    }

    setState(() {
      asientosSeleccionados.add(asiento.codigo);
      ticket = null;
    });
  }

  void calcularCompra() {
    final String? error = controller.validarCantidades(
      generalesTexto: generalesController.text.trim(),
      estudiantesTexto: estudiantesController.text.trim(),
      terceraEdadTexto: terceraEdadController.text.trim(),
    );

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red.shade900),
      );
      return;
    }

    final int generales = int.parse(generalesController.text.trim());

    final int estudiantes = int.parse(estudiantesController.text.trim());

    final int terceraEdad = int.parse(terceraEdadController.text.trim());

    final int totalBoletos = generales + estudiantes + terceraEdad;

    final String? errorAsientos = controller.validarAsientos(
      totalBoletos: totalBoletos,
      totalAsientosSeleccionados: asientosSeleccionados.length,
    );

    if (errorAsientos != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorAsientos),
          backgroundColor: Colors.red.shade900,
        ),
      );
      return;
    }

    final List<String> asientosOrdenados = asientosSeleccionados.toList()
      ..sort();

    final Ticket nuevoTicket = controller.calcularCompra(
      pelicula: peliculaSeleccionada!,
      generales: generales,
      estudiantes: estudiantes,
      terceraEdad: terceraEdad,
      dia: diaSeleccionado,
      asientos: asientosOrdenados,
    );

    setState(() {
      ticket = nuevoTicket;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Compra calculada correctamente.')),
    );
  }

  void limpiarCompra() {
    setState(() {
      generalesController.text = '0';
      estudiantesController.text = '0';
      terceraEdadController.text = '0';

      peliculaSeleccionada = controller.cartelera.first;

      diaSeleccionado = 'Lunes';

      asientosSeleccionados.clear();

      ticket = null;
    });
  }

  Widget campoCantidad({
    required String titulo,
    required TextEditingController textController,
    required IconData icono,
  }) {
    return TextField(
      controller: textController,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: titulo,
        prefixIcon: Icon(icono, color: const Color(0xFFB71C1C)),
      ),
      onChanged: (_) {
        setState(() {
          asientosSeleccionados.clear();
          ticket = null;
        });
      },
    );
  }

  Widget construirCartelera() {
    return SizedBox(
      height: 270,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: controller.cartelera.length,
        separatorBuilder: (_, __) {
          return const SizedBox(width: 16);
        },
        itemBuilder: (context, index) {
          final Pelicula pelicula = controller.cartelera[index];

          final bool seleccionada = peliculaSeleccionada?.id == pelicula.id;

          return GestureDetector(
            onTap: () {
              setState(() {
                peliculaSeleccionada = pelicula;
                asientosSeleccionados.clear();
                ticket = null;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 170,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: seleccionada
                      ? const Color(0xFFB71C1C)
                      : Colors.transparent,
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Image.asset(
                      pelicula.imagen,
                      fit: BoxFit.cover,
                      errorBuilder:
                          (
                            BuildContext context,
                            Object error,
                            StackTrace? stackTrace,
                          ) {
                            return Container(
                              color: Colors.grey.shade300,
                              child: const Center(
                                child: Icon(
                                  Icons.broken_image_outlined,
                                  size: 45,
                                  color: Colors.grey,
                                ),
                              ),
                            );
                          },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      children: [
                        Text(
                          pelicula.titulo,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '\$${pelicula.precioBase.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Color(0xFFB71C1C),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget construirDetallePelicula(Pelicula pelicula) {
    return Card(
      elevation: 8,
      shadowColor: Colors.red.shade200,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 340,
            child: Image.asset(
              pelicula.imagen,
              fit: BoxFit.cover,
              errorBuilder:
                  (BuildContext context, Object error, StackTrace? stackTrace) {
                    return Container(
                      color: Colors.grey.shade300,
                      child: const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.broken_image_outlined,
                              size: 60,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 8),
                            Text('No se encontró la imagen'),
                          ],
                        ),
                      ),
                    );
                  },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pelicula.titulo,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF212121),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEBEE),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Clasificación ${pelicula.clasificacion}',
                        style: const TextStyle(
                          color: Color(0xFFB71C1C),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '\$${pelicula.precioBase.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const Text(
                  'Sinopsis',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFB71C1C),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  pelicula.sinopsis,
                  textAlign: TextAlign.justify,
                  style: const TextStyle(
                    height: 1.5,
                    fontSize: 15,
                    color: Color(0xFF424242),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget construirLeyenda({
    required Color color,
    required Color borde,
    required String texto,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: borde, width: 2),
          ),
        ),
        const SizedBox(width: 6),
        Text(texto),
      ],
    );
  }

  Widget construirSeleccionAsientos() {
    final int totalBoletos = obtenerTotalBoletos();

    return Card(
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Selecciona tus asientos',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              totalBoletos == 0
                  ? 'Primero selecciona la cantidad de boletos.'
                  : 'Selecciona $totalBoletos asiento(s). '
                        'Elegidos: ${asientosSeleccionados.length}',
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 20),
            Container(
              height: 36,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFB71C1C), Color(0xFFE53935)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.center,
              child: const Text(
                'PANTALLA',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4,
                ),
              ),
            ),
            const SizedBox(height: 28),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.asientos.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 6,
                crossAxisSpacing: 10,
                mainAxisSpacing: 12,
                childAspectRatio: 1.15,
              ),
              itemBuilder: (context, index) {
                final Asiento asiento = controller.asientos[index];

                final bool seleccionado = asientosSeleccionados.contains(
                  asiento.codigo,
                );

                Color colorAsiento;

                if (asiento.ocupado) {
                  colorAsiento = Colors.grey.shade500;
                } else if (seleccionado) {
                  colorAsiento = const Color(0xFFB71C1C);
                } else {
                  colorAsiento = Colors.white;
                }

                return InkWell(
                  onTap: () => seleccionarAsiento(asiento),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    decoration: BoxDecoration(
                      color: colorAsiento,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: asiento.ocupado
                            ? Colors.grey
                            : const Color(0xFFB71C1C),
                        width: 2,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.event_seat,
                          size: 25,
                          color: asiento.ocupado || seleccionado
                              ? Colors.white
                              : const Color(0xFFB71C1C),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          asiento.codigo,
                          style: TextStyle(
                            color: asiento.ocupado || seleccionado
                                ? Colors.white
                                : const Color(0xFF212121),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 22),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 18,
              runSpacing: 10,
              children: [
                construirLeyenda(
                  color: Colors.white,
                  borde: const Color(0xFFB71C1C),
                  texto: 'Disponible',
                ),
                construirLeyenda(
                  color: const Color(0xFFB71C1C),
                  borde: const Color(0xFFB71C1C),
                  texto: 'Seleccionado',
                ),
                construirLeyenda(
                  color: Colors.grey,
                  borde: Colors.grey,
                  texto: 'Ocupado',
                ),
              ],
            ),
            if (asientosSeleccionados.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text(
                'Asientos elegidos: '
                '${(asientosSeleccionados.toList()..sort()).join(', ')}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFB71C1C),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget filaTicket(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              titulo,
              style: const TextStyle(color: Colors.white70, fontSize: 15),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              valor,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget construirTicket(Ticket ticket) {
    return Card(
      color: const Color(0xFF1A1A1A),
      elevation: 10,
      shadowColor: Colors.red.shade900,
      margin: const EdgeInsets.only(top: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            const Icon(Icons.local_movies, color: Color(0xFFE53935), size: 55),
            const SizedBox(height: 8),
            const Text(
              'CINETECH',
              style: TextStyle(
                color: Color(0xFFE53935),
                fontSize: 27,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const Text(
              'Ticket de compra',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 10),
            const Divider(color: Colors.white24),
            filaTicket('Película', ticket.pelicula.titulo),
            filaTicket('Clasificación', ticket.pelicula.clasificacion),
            filaTicket('Día', ticket.dia),
            filaTicket('Asientos', ticket.asientos.join(', ')),
            filaTicket('Total de boletos', '${ticket.totalBoletos}'),
            const Divider(color: Colors.white24),
            filaTicket(
              'General (${ticket.boletosGenerales})',
              '\$${ticket.subtotalGeneral.toStringAsFixed(2)}',
            ),
            filaTicket(
              'Estudiante (${ticket.boletosEstudiante})',
              '\$${ticket.subtotalEstudiante.toStringAsFixed(2)}',
            ),
            filaTicket(
              'Tercera edad (${ticket.boletosTerceraEdad})',
              '\$${ticket.subtotalTerceraEdad.toStringAsFixed(2)}',
            ),
            const Divider(color: Colors.white24),
            filaTicket(
              'Descuento total',
              '-\$${ticket.descuentoTotal.toStringAsFixed(2)}',
            ),
            filaTicket(
              'Cargo por servicio',
              '\$${ticket.cargoServicio.toStringAsFixed(2)}',
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFB71C1C),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'TOTAL A PAGAR',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    '\$${ticket.totalFinal.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            if (ticket.descuentoMiercoles > 0) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade900,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Promoción de miércoles aplicada: 10 % adicional',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
            if (ticket.boletosEstudiante > 0) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade900,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Presentar credencial vigente al ingresar a la sala.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            const Text(
              'Gracias por tu compra',
              style: TextStyle(
                color: Colors.white70,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.movie_creation_outlined),
            SizedBox(width: 8),
            Text(
              'CineTech 2.0',
              style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF8E0000), Color(0xFFD32F2F)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.red.withOpacity(0.25),
                          blurRadius: 14,
                          offset: const Offset(0, 7),
                        ),
                      ],
                    ),
                    child: const Column(
                      children: [
                        Icon(Icons.local_movies, color: Colors.white, size: 62),
                        SizedBox(height: 10),
                        Text(
                          'Bienvenido a CineTech',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 27,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Selecciona una película, tus boletos y tus asientos',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70, fontSize: 15),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                  const Text(
                    'Cartelera',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF212121),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Selecciona una película para ver su información.',
                    style: TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 16),
                  construirCartelera(),
                  const SizedBox(height: 22),
                  if (peliculaSeleccionada != null)
                    construirDetallePelicula(peliculaSeleccionada!),
                  const SizedBox(height: 26),
                  const Text(
                    'Cantidad de boletos',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF212121),
                    ),
                  ),
                  const SizedBox(height: 16),
                  campoCantidad(
                    titulo: 'Boletos generales',
                    textController: generalesController,
                    icono: Icons.person,
                  ),
                  const SizedBox(height: 14),
                  campoCantidad(
                    titulo: 'Boletos de estudiante',
                    textController: estudiantesController,
                    icono: Icons.school,
                  ),
                  const SizedBox(height: 14),
                  campoCantidad(
                    titulo: 'Boletos de tercera edad',
                    textController: terceraEdadController,
                    icono: Icons.elderly,
                  ),
                  const SizedBox(height: 18),
                  DropdownButtonFormField<String>(
                    value: diaSeleccionado,
                    decoration: const InputDecoration(
                      labelText: 'Día de asistencia',
                      prefixIcon: Icon(
                        Icons.calendar_month,
                        color: Color(0xFFB71C1C),
                      ),
                    ),
                    items: controller.dias.map((dia) {
                      return DropdownMenuItem<String>(
                        value: dia,
                        child: Text(dia),
                      );
                    }).toList(),
                    onChanged: (String? dia) {
                      if (dia == null) {
                        return;
                      }

                      setState(() {
                        diaSeleccionado = dia;
                        asientosSeleccionados.clear();
                        ticket = null;
                      });
                    },
                  ),
                  const SizedBox(height: 26),
                  construirSeleccionAsientos(),
                  const SizedBox(height: 26),
                  ElevatedButton.icon(
                    onPressed: calcularCompra,
                    icon: const Icon(Icons.confirmation_number),
                    label: const Text(
                      'COMPRAR BOLETOS',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: limpiarCompra,
                    icon: const Icon(Icons.cleaning_services),
                    label: const Text('Limpiar compra'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFB71C1C),
                      side: const BorderSide(color: Color(0xFFB71C1C)),
                      minimumSize: const Size(double.infinity, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),
                  if (ticket != null) construirTicket(ticket!),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
