import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../core/models.dart';
import '../../core/theme.dart';
import 'scam_detector.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});
  @override State<ScannerScreen> createState() => _ScannerScreenState();
}
class _ScannerScreenState extends State<ScannerScreen> {
  String? selectedFile;
  final transcript = TextEditingController();
  String language = 'Telugu';
  ScanResult? result;
  bool busy = false;
  Future<void> pick() async {
    final file = await FilePicker.platform.pickFiles(type: FileType.audio, withData: false);
    if (file != null && mounted) setState(() => selectedFile = file.files.single.name);
  }
  void scan() {
    if (transcript.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add a transcript to run the baseline detector. Audio transcription model is not integrated yet.'))); return;
    }
    setState(() { busy = true; });
    final r = ScamDetector().analyze(id: const Uuid().v4(), fileName: selectedFile ?? 'Manual transcript', transcript: transcript.text, language: language);
    setState(() { result = r; busy = false; });
  }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('New scan', style: TextStyle(fontWeight: FontWeight.w700)), leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context))),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Analyze a call recording', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
      const SizedBox(height: 8), const Text('Import an audio file, then provide its transcript. Offline speech recognition will be connected when the validated language models are ready.', style: TextStyle(color: AppTheme.muted, height: 1.5)),
      const SizedBox(height: 22),
      InkWell(onTap: pick, borderRadius: BorderRadius.circular(18), child: Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppTheme.mint.withOpacity(.35))), child: Row(children: [const Icon(Icons.audio_file_rounded, color: AppTheme.mint, size: 32), const SizedBox(width: 14), Expanded(child: Text(selectedFile ?? 'Choose audio recording', style: const TextStyle(fontWeight: FontWeight.w600))), const Icon(Icons.upload_file, color: AppTheme.muted)]))),
      const SizedBox(height: 20), const Text('Call language', style: TextStyle(fontWeight: FontWeight.w700)), const SizedBox(height: 9),
      DropdownButtonFormField<String>(value: language, items: ['Telugu','Hindi','English','Mixed'].map((e)=>DropdownMenuItem(value:e,child:Text(e))).toList(), onChanged:(v)=>setState(()=>language=v ?? 'Telugu')),
      const SizedBox(height: 20), const Text('Transcript', style: TextStyle(fontWeight: FontWeight.w700)), const SizedBox(height: 9),
      TextField(controller: transcript, minLines: 5, maxLines: 9, decoration: const InputDecoration(hintText: 'Paste or type the call transcript here…')),
      const SizedBox(height: 18), FilledButton.icon(onPressed: busy ? null : scan, icon: const Icon(Icons.shield_rounded), label: const Padding(padding: EdgeInsets.symmetric(vertical: 14), child: Text('Analyze for scam indicators'))),
      if (result != null) ...[const SizedBox(height: 22), _ResultCard(result: result!)],
    ]));
}
class _ResultCard extends StatelessWidget {
 const _ResultCard({required this.result}); final ScanResult result;
 @override Widget build(BuildContext context) {
  final color = result.risk == RiskLevel.high ? const Color(0xFFFF657A) : result.risk == RiskLevel.medium ? const Color(0xFFFFC66D) : AppTheme.mint;
  return Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children:[Icon(Icons.verified_user, color: color), const SizedBox(width:8), Text('${result.risk.name.toUpperCase()} RISK', style: TextStyle(color:color,fontWeight:FontWeight.w800)), const Spacer(), Text('${result.score}/100')]), const SizedBox(height:12), Text(result.flags.isEmpty ? 'No configured warning phrases matched. This does not prove the call is safe.' : 'Potential warning signs detected:'), const SizedBox(height:8), ...result.flags.map((f)=>Padding(padding:const EdgeInsets.only(bottom:5),child:Row(children:[const Icon(Icons.warning_amber_rounded,size:16,color:AppTheme.muted),const SizedBox(width:8),Text(f)]))), const SizedBox(height:10), const Text('Baseline keyword screening only — not a validated AI prediction.', style: TextStyle(color:AppTheme.muted,fontSize:12))])));
 }
}
