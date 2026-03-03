import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nfc_manager/nfc_manager.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: NFCReaderScreen(),
    );
  }
}

class NFCReaderScreen extends StatefulWidget {
  const NFCReaderScreen({super.key});

  @override
  State<NFCReaderScreen> createState() => _NFCReaderScreenState();
}

class _NFCReaderScreenState extends State<NFCReaderScreen> {
  final List<String> _nfcIds = [];
  bool _isScaning = false;
  double _progressValue = 0.0;
  Color _statusColor = Colors.blue;
  String _statusText = "Tekan Tombol untuk mulai pemindaian";

  @override
  void initState() {
    super.initState();
    _checkNFCAvailability();
  }

  void _checkNFCAvailability() async {
    NfcAvailability availability = await NfcManager.instance.checkAvailability();
    bool isAvailable = (availability == NfcAvailability.enabled);
    if (!isAvailable) {
      setState(() {
        _nfcIds.add("NFC tidak tersedia pada perangkat ini");
      });
    }
  }

  void _startScan() {
    if (_isScaning) return;
    setState(() {
      _isScaning = true;
      _progressValue = 0.2;
      _statusColor = Colors.orange;
      _statusText = "Scanning NFC...";
    });

    NfcManager.instance.startSession(
      pollingOptions: {NfcPollingOption.iso14443},
      onDiscovered: (NfcTag tag) async {
        var nfcData = tag;
        print(nfcData);

        String timestamp = DateFormat(
          'yyyy-MM-dd HH:mm:ss',
        ).format(DateTime.now());

        if (nfcData.toString() != "") {
          setState(() {
            _nfcIds.insert(0, "$timestamp - NFC ID: $nfcData");
            _progressValue = 1.0;
            _statusColor = Colors.green;
            _statusText = "Kartu Berhasil dibaca!";
          });
        } else {
          setState(() {
            _nfcIds.insert(0, "$timestamp - NFC ID: $nfcData");
            _progressValue = 1.0;
            _statusColor = Colors.red;
            _statusText = "Gagal membaca kartu!";
          });
        }
        await NfcManager.instance.stopSession();
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}