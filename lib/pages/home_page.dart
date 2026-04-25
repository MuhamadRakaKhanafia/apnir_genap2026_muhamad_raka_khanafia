import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/counter_provider.dart';
import '../services/api_services.dart';
import '../services/storage_services.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  final ApiService api = ApiService();
  final StorageServices storage = StorageServices();

  final TextEditingController controller = TextEditingController();

  String dataTersimpan = "Belum ada data";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Praktikum Flutter"),
        backgroundColor: Colors.green,
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Column(
            children: [

              // ===============================
              // API (HTTP)
              // ===============================
              FutureBuilder<List<dynamic>>(
                future: api.fetchData(),
                builder: (context, snapshot) {

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CircularProgressIndicator();
                  }

                  if (snapshot.hasError) {
                    return const Text("Terjadi error");
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Text("Data kosong");
                  }

                  final data = snapshot.data!;

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: data.length,

                    itemBuilder: (context, index) {
                      final item = data[index];

                      return Card(
                        elevation: 5,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        margin: const EdgeInsets.only(bottom: 10),

                        child: ListTile(
                          leading: const Icon(Icons.person),

                          // ✅ NULL SAFE
                          title: Text('${item['name'] ?? 'No Name'}'),

                          // ✅ NULL SAFE
                          subtitle: Text('${item['email'] ?? 'No Email'}'),
                        ),
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: 10),
              const Divider(),

              // ===============================
              // PROVIDER (COUNTER)
              // ===============================
              Consumer<CounterProvider>(
                builder: (context, provider, child) {

                  return Column(
                    children: [

                      Text(
                        "Count: ${provider.counter}", 
                        // ⚠️ sesuaikan dengan provider kamu
                        style: const TextStyle(fontSize: 18),
                      ),

                      const SizedBox(height: 10),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [

                          ElevatedButton(
                            onPressed: () {
                              provider.increment();
                            },
                            child: const Icon(Icons.add),
                          ),

                          const SizedBox(width: 10),

                          ElevatedButton(
                            onPressed: () {
                              provider.decrement();
                            },
                            child: const Icon(Icons.remove),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 10),
              const Divider(),

              // ===============================
              // SHARED PREFERENCES
              // ===============================

              TextField(
                controller: controller,
                decoration: const InputDecoration(
                  labelText: "Masukkan Nama",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 10),

              // ✅ NULL SAFE
              Text("Data: ${dataTersimpan.isEmpty ? 'Kosong' : dataTersimpan}"),

              const SizedBox(height: 10),

              ElevatedButton(
                onPressed: () async {

                  // ✅ VALIDASI INPUT
                  String input = controller.text.trim();

                  if (input.isEmpty) {
                    input = "Default User";
                  }

                  await storage.saveData(input);

                  setState(() {
                    dataTersimpan = input;
                  });

                },
                child: const Text("Simpan Data"),
              ),

              const SizedBox(height: 10),

              ElevatedButton(
                onPressed: () async {

                  String? data = await storage.loadData();

                  setState(() {
                    dataTersimpan = data ?? "Tidak ada data";
                  });

                },
                child: const Text("Ambil Data"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}