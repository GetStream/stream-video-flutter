import 'dart:async';

import 'package:flutter/material.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

// A common video app: a home screen that starts or joins a call, rings other
// users, answers incoming calls, and goes through the lobby before the call.

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const user = UserInfo(id: 'sdk-size', name: 'SDK Size');
  StreamVideo('api-key', user: user.toUser(), userToken: 'user-token');
  await StreamVideo.instance.connect();

  runApp(
    MaterialApp(
      theme: ThemeData(extensions: [StreamVideoTheme.light()]),
      darkTheme: ThemeData(extensions: [StreamVideoTheme.dark()]),
      home: const HomeScreen(),
    ),
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _callIdController = TextEditingController();
  StreamSubscription<Call?>? _incomingCalls;

  @override
  void initState() {
    super.initState();
    _incomingCalls = StreamVideo.instance.state.incomingCall.listen((call) {
      if (call != null) _openCall(call);
    });
  }

  @override
  void dispose() {
    _incomingCalls?.cancel();
    _callIdController.dispose();
    super.dispose();
  }

  Future<void> _joinWithLobby() async {
    final call = StreamVideo.instance.makeCall(
      callType: StreamCallType.defaultType(),
      id: _callIdController.text,
    );
    final result = await call.getOrCreate();
    if (!mounted || result is Failure) return;

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          appBar: AppBar(),
          body: StreamLobbyView(
            call: call,
            onJoinCallPressed: (options) {
              Navigator.of(context).pop();
              _openCall(call, options: options);
              return true;
            },
          ),
        ),
      ),
    );
  }

  Future<void> _ring() async {
    final call = StreamVideo.instance.makeCall(
      callType: StreamCallType.defaultType(),
      id: DateTime.now().millisecondsSinceEpoch.toString(),
    );
    final result = await call.getOrCreate(
      memberIds: [_callIdController.text],
      ringing: true,
      video: true,
    );
    if (!mounted || result is Failure) return;
    _openCall(call);
  }

  void _openCall(
    Call call, {
    CallConnectOptions options = const CallConnectOptions(),
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => StreamCallContainer(
          call: call,
          callConnectOptions: options,
          onDeclineCallTap: () =>
              call.reject(reason: CallRejectReason.decline()),
          onCancelCallTap: () => call.reject(reason: CallRejectReason.cancel()),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: StreamUserAvatar(user: StreamVideo.instance.currentUser),
        title: const Text('Video'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: StreamVideo.instance.disconnect,
          ),
        ],
      ),
      body: Column(
        children: [
          TextField(controller: _callIdController),
          ElevatedButton(onPressed: _joinWithLobby, child: const Text('Join')),
          ElevatedButton(onPressed: _ring, child: const Text('Ring')),
        ],
      ),
    );
  }
}
