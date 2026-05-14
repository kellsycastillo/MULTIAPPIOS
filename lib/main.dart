import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const MenuPage(),
    );
  }
}

class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('APIs Flutter'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            boton(context, 'ISS Tracker', const ISSPage()),

            const SizedBox(height: 20),

            boton(context, 'Turismo Colombia', const ColombiaPage()),

            const SizedBox(height: 20),

            boton(context, 'Pronóstico Clima', const WeatherPage()),
          ],
        ),
      ),
    );
  }

  Widget boton(BuildContext context, String texto, Widget pagina) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => pagina));
        },
        child: Text(texto, style: const TextStyle(fontSize: 20)),
      ),
    );
  }
}

///////////////////////////////////////////////////////////
/// ISS TRACKER
///////////////////////////////////////////////////////////

class ISSPage extends StatefulWidget {
  const ISSPage({super.key});

  @override
  State<ISSPage> createState() => _ISSPageState();
}

class _ISSPageState extends State<ISSPage> {
  double latitud = 0;
  double longitud = 0;
  double altitud = 0;

  String imagen = '';

  bool cargando = true;

  String ultimaActualizacion = '';

  @override
  void initState() {
    super.initState();
    obtenerDatos(); 
  }

  ///////////////////////////////////////////////////////////
  /// OBTENER DATOS
  ///////////////////////////////////////////////////////////

  Future<void> obtenerDatos() async {
    setState(() {
      cargando = true;
    });

    try {
      ///////////////////////////////////////////////////////
      /// API ISS
      ///////////////////////////////////////////////////////

      final iss = await http.get(
        Uri.parse('https://api.wheretheiss.at/v1/satellites/25544'),
      );

      ///////////////////////////////////////////////////////
      /// API NASA
      ///////////////////////////////////////////////////////

      final nasa = await http.get(
        Uri.parse('https://api.nasa.gov/planetary/apod?api_key=DEMO_KEY'),
      );

      ///////////////////////////////////////////////////////
      /// VALIDAR RESPUESTAS
      ///////////////////////////////////////////////////////

      if (iss.statusCode == 200 && nasa.statusCode == 200) {
        final dataISS = jsonDecode(iss.body);

        final dataNASA = jsonDecode(nasa.body);

        setState(() {
          ///////////////////////////////////////////////////
          /// DATOS ISS
          ///////////////////////////////////////////////////

          latitud = (dataISS['latitude'] ?? 0).toDouble();

          longitud = (dataISS['longitude'] ?? 0).toDouble();

          altitud = (dataISS['altitude'] ?? 0).toDouble();

          ///////////////////////////////////////////////////
          /// IMAGEN NASA
          ///////////////////////////////////////////////////

          if (dataNASA['media_type'] == 'image') {
            imagen = dataNASA['url'] ?? 'https://picsum.photos/800/500';
          } else {
            imagen = 'https://picsum.photos/800/500';
          }

          ///////////////////////////////////////////////////
          /// HORA ACTUALIZACIÓN
          ///////////////////////////////////////////////////

          final ahora = DateTime.now();

          ultimaActualizacion =
              '${ahora.hour.toString().padLeft(2, '0')}:'
              '${ahora.minute.toString().padLeft(2, '0')}:'
              '${ahora.second.toString().padLeft(2, '0')}';

          cargando = false;
        });
      } else {
        setState(() {
          cargando = false;
        });

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Error obteniendo datos')));
      }
    } catch (e) {
      debugPrint(e.toString());

      setState(() {
        cargando = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error de conexión: $e')));
    }
  }

  ///////////////////////////////////////////////////////////
  /// UI
  ///////////////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ISS Tracker'), centerTitle: true),

      body: cargando
          ? const Center(child: CircularProgressIndicator(strokeWidth: 5))
          : RefreshIndicator(
              onRefresh: obtenerDatos,

              child: ListView(
                padding: const EdgeInsets.all(20),

                children: [
                  ///////////////////////////////////////////////////////
                  /// IMAGEN NASA
                  ///////////////////////////////////////////////////////
                  ClipRRect(
                    borderRadius: BorderRadius.circular(25),

                    child: Image.network(
                      imagen,

                      height: 260,

                      width: double.infinity,

                      fit: BoxFit.cover,

                      ///////////////////////////////////////////////////
                      /// LOADING
                      ///////////////////////////////////////////////////
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) {
                          return child;
                        }

                        return Container(
                          height: 260,

                          alignment: Alignment.center,

                          child: const CircularProgressIndicator(),
                        );
                      },

                      ///////////////////////////////////////////////////
                      /// ERROR
                      ///////////////////////////////////////////////////
                      errorBuilder: (context, error, stackTrace) {
                        return Image.network(
                          'https://picsum.photos/800/500',

                          height: 260,

                          fit: BoxFit.cover,
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 30),

                  ///////////////////////////////////////////////////////
                  /// TITULO
                  ///////////////////////////////////////////////////////
                  const Text(
                    'Ubicación actual ISS',

                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 10),

                  ///////////////////////////////////////////////////////
                  /// HORA
                  ///////////////////////////////////////////////////////
                  Text(
                    'Última actualización: $ultimaActualizacion',

                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),

                  const SizedBox(height: 25),

                  ///////////////////////////////////////////////////////
                  /// DATOS
                  ///////////////////////////////////////////////////////
                  cardDato(Icons.public, 'Latitud', latitud.toStringAsFixed(2)),

                  cardDato(Icons.map, 'Longitud', longitud.toStringAsFixed(2)),

                  cardDato(
                    Icons.height,
                    'Altitud',

                    '${altitud.toStringAsFixed(2)} km',
                  ),

                  const SizedBox(height: 30),

                  ///////////////////////////////////////////////////////
                  /// BOTON ACTUALIZAR
                  ///////////////////////////////////////////////////////
                  SizedBox(
                    width: double.infinity,

                    child: ElevatedButton.icon(
                      onPressed: () {
                        obtenerDatos();
                      },

                      icon: const Icon(Icons.refresh, size: 26),

                      label: const Text(
                        'Actualizar ubicación ISS',

                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 18),

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  ///////////////////////////////////////////////////////////
  /// TARJETAS
  ///////////////////////////////////////////////////////////

  Widget cardDato(IconData icono, String titulo, String valor) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),

      child: ListTile(
        leading: Icon(icono, size: 30),

        title: Text(
          titulo,

          style: const TextStyle(fontWeight: FontWeight.bold),
        ),

        trailing: Text(valor, style: const TextStyle(fontSize: 16)),
      ),
    );
  }
}

///////////////////////////////////////////////////////////
/// COLOMBIA
///////////////////////////////////////////////////////////

class ColombiaPage extends StatefulWidget {
  const ColombiaPage({super.key});

  @override
  State<ColombiaPage> createState() => _ColombiaPageState();
}

class _ColombiaPageState extends State<ColombiaPage> {
  List datos = [];

  bool cargando = true;

  @override
  void initState() {
    super.initState();
    obtenerDatos();
  }

  Future<void> obtenerDatos() async {
    try {
      final response = await http.get(
        Uri.parse('https://api-colombia.com/api/v1/TouristicAttraction'),
      );

      final data = jsonDecode(response.body);

      setState(() {
        datos = data;
        cargando = false;
      });
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Turismo Colombia')),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: datos.length,
              itemBuilder: (context, index) {
                final item = datos[index];

                String imagen = '';

                if (item['images'] != null && item['images'].isNotEmpty) {
                  imagen = item['images'][0];
                }

                return InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.black,
                      builder: (context) {
                        return Scaffold(
                          backgroundColor: Colors.black,
                          appBar: AppBar(title: Text(item['name'] ?? '')),
                          body: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Image.network(
                                  imagen,
                                  width: double.infinity,
                                  height: 300,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      height: 300,
                                      color: Colors.grey,
                                    );
                                  },
                                ),

                                Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item['name'] ?? '',
                                        style: const TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                      const SizedBox(height: 20),

                                      Text(
                                        item['description'] ?? '',
                                        style: const TextStyle(fontSize: 18),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['name'] ?? '',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 10),

                                Text(
                                  item['description'] ?? '',
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 15),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 15),

                          ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: Image.network(
                              imagen,
                              width: 90,
                              height: 90,
                              fit: BoxFit.cover,
                              filterQuality: FilterQuality.low,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 90,
                                  height: 90,
                                  color: Colors.grey,
                                  child: const Icon(Icons.image),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

///////////////////////////////////////////////////////////
/// WEATHER APP
///////////////////////////////////////////////////////////

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final TextEditingController controller = TextEditingController();

  String ciudad = 'Bogotá';
  String descripcion = '';
  String icono = '';

  double temperatura = 0;
  double humedad = 0;
  double viento = 0;

  bool cargando = true;

  @override
  void initState() {
    super.initState();
    obtenerClima(ciudad);
  }

  Future<void> obtenerClima(String city) async {
    setState(() {
      cargando = true;
    });

    try {
      final response = await http.get(
        Uri.parse(
          'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=bc6d83a41c665970b0333ad3113b94da&units=metric&lang=es',
        ),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        setState(() {
          ciudad = data['name'] ?? '';

          temperatura = (data['main']['temp'] ?? 0).toDouble();

          humedad = (data['main']['humidity'] ?? 0).toDouble();

          viento = (data['wind']['speed'] ?? 0).toDouble();

          descripcion = data['weather'][0]['description'] ?? '';

          icono = data['weather'][0]['icon'] ?? '';

          cargando = false;
        });
      } else {
        setState(() {
          cargando = false;
        });

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Ciudad no encontrada')));
      }
    } catch (e) {
      setState(() {
        cargando = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error de conexión: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,

        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xff1D2671), Color(0xffC33764)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),

        child: cargando
            ? const Center(child: CircularProgressIndicator(strokeWidth: 5))
            : SafeArea(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(20),

                    child: Column(
                      children: [
                        ///////////////////////////////////////////////////
                        /// BUSCADOR
                        ///////////////////////////////////////////////////
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: controller,

                                onSubmitted: (value) {
                                  if (value.isNotEmpty) {
                                    obtenerClima(value);
                                  }
                                },

                                decoration: InputDecoration(
                                  hintText: 'Buscar ciudad',

                                  filled: true,

                                  fillColor: Colors.white24,

                                  prefixIcon: const Icon(Icons.search),

                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(20),

                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(width: 10),

                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white24,

                                borderRadius: BorderRadius.circular(15),
                              ),

                              child: IconButton(
                                onPressed: () {
                                  if (controller.text.isNotEmpty) {
                                    obtenerClima(controller.text);
                                  }
                                },

                                icon: const Icon(Icons.arrow_forward),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 40),

                        ///////////////////////////////////////////////////
                        /// CIUDAD
                        ///////////////////////////////////////////////////
                        Text(
                          ciudad,

                          style: const TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 10),

                        ///////////////////////////////////////////////////
                        /// ICONO
                        ///////////////////////////////////////////////////
                        Image.network(
                          'https://openweathermap.org/img/wn/$icono@4x.png',

                          width: 160,

                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(Icons.cloud, size: 120);
                          },
                        ),

                        ///////////////////////////////////////////////////
                        /// TEMPERATURA
                        ///////////////////////////////////////////////////
                        Text(
                          '${temperatura.toStringAsFixed(1)}°C',

                          style: const TextStyle(
                            fontSize: 70,

                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        ///////////////////////////////////////////////////
                        /// DESCRIPCIÓN
                        ///////////////////////////////////////////////////
                        Text(
                          descripcion.toUpperCase(),

                          textAlign: TextAlign.center,

                          style: const TextStyle(
                            fontSize: 22,

                            letterSpacing: 2,
                          ),
                        ),

                        const SizedBox(height: 40),

                        ///////////////////////////////////////////////////
                        /// TARJETAS
                        ///////////////////////////////////////////////////
                        Row(
                          children: [
                            Expanded(
                              child: infoClima(
                                Icons.water_drop,

                                'Humedad',

                                '${humedad.toStringAsFixed(0)}%',
                              ),
                            ),

                            const SizedBox(width: 15),

                            Expanded(
                              child: infoClima(
                                Icons.air,

                                'Viento',

                                '${viento.toStringAsFixed(1)} m/s',
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        ///////////////////////////////////////////////////
                        /// BOTON ACTUALIZAR
                        ///////////////////////////////////////////////////
                        SizedBox(
                          width: double.infinity,

                          child: ElevatedButton(
                            onPressed: () {
                              obtenerClima(ciudad);
                            },

                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 18),

                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),

                            child: const Text(
                              'Actualizar clima',

                              style: TextStyle(fontSize: 18),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  ///////////////////////////////////////////////////////////
  /// TARJETAS INFO
  ///////////////////////////////////////////////////////////

  Widget infoClima(IconData iconoWidget, String titulo, String valor) {
    return Container(
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: Colors.white24,

        borderRadius: BorderRadius.circular(25),
      ),

      child: Column(
        children: [
          Icon(iconoWidget, size: 40),

          const SizedBox(height: 10),

          Text(titulo, style: const TextStyle(fontSize: 18)),

          const SizedBox(height: 10),

          Text(
            valor,

            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
