import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:my_first_app/config/config.dart';
import 'package:my_first_app/model/respones/trip_get_res.dart';
import 'package:my_first_app/pages/profile.dart';
import 'package:my_first_app/pages/trip.dart';

class ShowtripPage extends StatefulWidget {
  int idx = 0;
  ShowtripPage({super.key, required this.idx});

  @override
  State<ShowtripPage> createState() => _ShowtripPageState();
}

class _ShowtripPageState extends State<ShowtripPage> {
  String url = '';
  List<TripGetResponse> trips = [];
  late Future<void> loadData;

  @override
  void initState() {
    super.initState();
    loadData = loadDataAsync();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('รายการทริป'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              log(value);
              if (value == 'profile') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProfilePage(idx: widget.idx),
                  ),
                );
              } else if (value == 'logout') {
                Navigator.popUntil(context, (route) => route.isFirst);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem<String>(
                value: 'profile',
                child: Text('ข้อมูลส่วนตัว'),
              ),
              const PopupMenuItem<String>(
                value: 'logout',
                child: Text('ออกจากระบบ'),
              ),
            ],
          ),
        ],
      ),
      body: Container(
        child: Column(
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(left: 20, top: 20),
                  child: Text('ปลายทาง'),
                ),
              ],
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 20, top: 20),
                    child: FilledButton(
                      onPressed: () => getTrips(null),
                      child: const Text('ทั้งหมด'),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 20, top: 20),
                    child: FilledButton(
                      onPressed: () => getTrips('เอเชีย'),
                      child: const Text('เอเชีย'),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 20, top: 20),
                    child: FilledButton(
                      onPressed: () => getTrips('ยุโรป'),
                      child: const Text('ยุโรป'),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 20, top: 20),
                    child: FilledButton(
                      onPressed: () => getTrips('เอเชียตะวันออกเฉียงใต้'),
                      child: const Text('อาเซียน'),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 20, top: 20),
                    child: FilledButton(
                      onPressed: () => getTrips('ประเทศไทย'),
                      child: const Text('ประเทศไทย'),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder(
                future: loadData,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return SingleChildScrollView(
                    child: Column(
                      children: trips
                          .map(
                            (trip) => Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                children: [
                                  Card(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Text(
                                            trip.name,
                                            style: const TextStyle(
                                              color: Colors.black,
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            Padding(
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                    8.0,
                                                    3.0,
                                                    8.0,
                                                    3.0,
                                                  ),
                                              child: SizedBox(
                                                width: 150,
                                                height: 150,
                                                child: Image.network(
                                                  trip.coverimage,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                            ),
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text('ประเทศ${trip.country}'),
                                                Text(
                                                  'ระยะเวลา ${trip.duration} วัน',
                                                ),
                                                Text('ราคา ${trip.price} บาท'),
                                                FilledButton(
                                                  onPressed: () {
                                                    Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                        builder: (context) =>
                                                            TripPage(
                                                              idx: trip.idx,
                                                            ),
                                                      ),
                                                    );
                                                  },
                                                  child: const Text(
                                                    'รายละเอียดเพิ่มเติม',
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> loadDataAsync() async {
    var value = await Configuration.getConfig();
    String url = value['apiEndpoint'];

    var json = await http.get(Uri.parse('$url/trips'));
    trips = tripGetResponseFromJson(json.body);
    setState(() {});
  }

  void getTrips(String? zone) async {
    var value = await Configuration.getConfig();
    String url = value['apiEndpoint'];
    http.get(Uri.parse('$url/trips')).then((value) {
      trips = tripGetResponseFromJson(value.body);
      List<TripGetResponse> filteredTrips = [];
      if (zone != null) {
        for (var trip in trips) {
          if (trip.destinationZone == zone) {
            filteredTrips.add(trip);
          }
        }
        trips = filteredTrips;
      }
      log(trips.length.toString());
      setState(() {});
    });
  }
}
