import 'dart:async';
import 'dart:io';

class ProxyServerService {
  HttpServer? _server;
  int? _port;
  int? _sshTunnelPort;
  bool _isRunning = false;

  bool get isRunning => _isRunning;
  int? get port => _port;

  Future<bool> start(int localPort, int sshTunnelPort) async {
    if (_isRunning) return true;

    try {
      _port = localPort;
      _sshTunnelPort = sshTunnelPort;
      _server = await HttpServer.bind(InternetAddress.loopbackIPv4, localPort);
      _isRunning = true;

      _server!.listen(_handleRequest);
      return true;
    } catch (e) {
      _isRunning = false;
      return false;
    }
  }

  Future<void> _handleRequest(HttpRequest request) async {
    try {
      if (request.method == 'CONNECT') {
        await _handleConnect(request);
      } else {
        await _handleHttpRequest(request);
      }
    } catch (e) {
      request.response.statusCode = HttpStatus.internalServerError;
      await request.response.close();
    }
  }

  Future<void> _handleConnect(HttpRequest request) async {
    final socket = await request.response.detachSocket();
    final targetSocket = await Socket.connect('127.0.0.1', _sshTunnelPort!);

    socket.write('HTTP/1.1 200 Connection Established\r\n\r\n');
    socket.cast<List<int>>().pipe(targetSocket);
    targetSocket.cast<List<int>>().pipe(socket);
  }

  Future<void> _handleHttpRequest(HttpRequest request) async {
    final client = HttpClient();
    client.findProxy = (uri) => 'SOCKS5 127.0.0.1:$_sshTunnelPort';

    final proxyRequest = await client.openUrl(request.method, request.uri);
    request.headers.forEach((name, values) {
      proxyRequest.headers.add(name, values);
    });

    await request.cast<List<int>>().pipe(proxyRequest);
    final proxyResponse = await proxyRequest.close();

    request.response.statusCode = proxyResponse.statusCode;
    proxyResponse.headers.forEach((name, values) {
      request.response.headers.add(name, values);
    });

    await proxyResponse.pipe(request.response);
    client.close();
  }

  Future<void> stop() async {
    if (!_isRunning) return;

    await _server?.close();
    _server = null;
    _isRunning = false;
    _port = null;
    _sshTunnelPort = null;
  }
}
