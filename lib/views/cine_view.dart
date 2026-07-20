import 'package:flutter/material.dart';

import '../controllers/cine_controller.dart';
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

  void calcularCompra() {
    final String? error = controller.validarCantidades(
      generalesTexto: generalesController.text.trim(),
      estudiantesTexto: estudiantesController.text.trim(),
      terceraEdadTexto: terceraEdadController.text.trim(),
    );

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );

      return;
    }

    final int generales = int.parse(generalesController.text.trim());

    final int estudiantes = int.parse(estudiantesController.text.trim());

    final int terceraEdad = int.parse(terceraEdadController.text.trim());

    final Ticket nuevoTicket = controller.calcularCompra(
      pelicula: peliculaSeleccionada!,
      generales: generales,
      estudiantes: estudiantes,
      terceraEdad: terceraEdad,
      dia: diaSeleccionado,
    );

    setState(() {
      ticket = nuevoTicket;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Compra calculada correctamente')),
    );
  }

  void limpiarCompra() {
    setState(() {
      generalesController.text = '0';
      estudiantesController.text = '0';
      terceraEdadController.text = '0';
      peliculaSeleccionada = controller.cartelera.first;
      diaSeleccionado = 'Lunes';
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
        prefixIcon: Icon(icono),
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget filaTicket(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(titulo)),
          Text(valor, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget construirTicket(Ticket ticket) {
    return Card(
      elevation: 5,
      margin: const EdgeInsets.only(top: 24),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.local_movies, size: 50),
            const SizedBox(height: 8),
            const Text(
              'CINETECH',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const Divider(),

            filaTicket('Película', ticket.pelicula.titulo),
            filaTicket('Clasificación', ticket.pelicula.clasificacion),
            filaTicket('Día', ticket.dia),
            filaTicket('Total de boletos', '${ticket.totalBoletos}'),

            const Divider(),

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

            const Divider(),

            filaTicket(
              'Descuento total',
              '-\$${ticket.descuentoTotal.toStringAsFixed(2)}',
            ),
            filaTicket(
              'Cargo por servicio',
              '\$${ticket.cargoServicio.toStringAsFixed(2)}',
            ),

            const Divider(),

            filaTicket(
              'TOTAL A PAGAR',
              '\$${ticket.totalFinal.toStringAsFixed(2)}',
            ),

            if (ticket.descuentoMiercoles > 0) ...[
              const SizedBox(height: 12),
              const Text(
                'Promoción de miércoles aplicada: 10 %',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ],

            if (ticket.boletosEstudiante > 0) ...[
              const SizedBox(height: 12),
              const Text(
                'Presentar credencial vigente al ingresar a la sala.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CineTech'), centerTitle: true),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Compra de boletos',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text('Selecciona una película y registra tus boletos.'),
              const SizedBox(height: 24),

              DropdownButtonFormField<Pelicula>(
                value: peliculaSeleccionada,
                decoration: const InputDecoration(
                  labelText: 'Película',
                  prefixIcon: Icon(Icons.movie),
                  border: OutlineInputBorder(),
                ),
                items: controller.cartelera.map((pelicula) {
                  return DropdownMenuItem<Pelicula>(
                    value: pelicula,
                    child: Text(pelicula.titulo),
                  );
                }).toList(),
                onChanged: (Pelicula? pelicula) {
                  setState(() {
                    peliculaSeleccionada = pelicula;
                    ticket = null;
                  });
                },
              ),

              const SizedBox(height: 12),

              if (peliculaSeleccionada != null)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: Text(peliculaSeleccionada!.titulo),
                    subtitle: Text(
                      'Clasificación: '
                      '${peliculaSeleccionada!.clasificacion}\n'
                      'Precio base: '
                      '\$${peliculaSeleccionada!.precioBase.toStringAsFixed(2)}',
                    ),
                  ),
                ),

              const SizedBox(height: 20),

              campoCantidad(
                titulo: 'Boletos generales',
                textController: generalesController,
                icono: Icons.person,
              ),

              const SizedBox(height: 16),

              campoCantidad(
                titulo: 'Boletos de estudiante',
                textController: estudiantesController,
                icono: Icons.school,
              ),

              const SizedBox(height: 16),

              campoCantidad(
                titulo: 'Boletos de tercera edad',
                textController: terceraEdadController,
                icono: Icons.elderly,
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: diaSeleccionado,
                decoration: const InputDecoration(
                  labelText: 'Día de asistencia',
                  prefixIcon: Icon(Icons.calendar_month),
                  border: OutlineInputBorder(),
                ),
                items: controller.dias.map((dia) {
                  return DropdownMenuItem<String>(value: dia, child: Text(dia));
                }).toList(),
                onChanged: (String? dia) {
                  if (dia == null) {
                    return;
                  }

                  setState(() {
                    diaSeleccionado = dia;
                    ticket = null;
                  });
                },
              ),

              const SizedBox(height: 24),

              ElevatedButton.icon(
                onPressed: calcularCompra,
                icon: const Icon(Icons.calculate),
                label: const Text('Calcular compra'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                ),
              ),

              const SizedBox(height: 12),

              OutlinedButton.icon(
                onPressed: limpiarCompra,
                icon: const Icon(Icons.cleaning_services),
                label: const Text('Limpiar'),
              ),

              if (ticket != null) construirTicket(ticket!),
            ],
          ),
        ),
      ),
    );
  }
}
