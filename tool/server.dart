import 'dart:io';
import 'dart:convert';

const types = {
  'html': 'text/html; charset=utf-8',
  'js': 'application/javascript; charset=utf-8',
  'css': 'text/css',
  'json': 'application/json; charset=utf-8',
  'wasm': 'application/wasm',
  'png': 'image/png',
  'svg': 'image/svg+xml',
  'otf': 'font/otf',
  'ttf': 'font/ttf',
  'woff2': 'font/woff2',
};
Future<void> main(List<String> args) async {
  final dir = Directory(args.isEmpty ? 'build/web' : args.first);
  if (!File('${dir.path}/index.html').existsSync()) {
    stderr.writeln('Missing web application: ${dir.path}');
    exitCode = 1;
    return;
  }
  final files = <String, File>{};
  await for (final f in dir.list(recursive: true, followLinks: false)) {
    if (f is File) {
      files['/${f.path.substring(dir.path.length + 1).replaceAll('\\', '/')}'] =
          f;
    }
  }
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 8787);
  const url = 'http://127.0.0.1:8787/';
  stdout.writeln('Freight demo: $url  (Ctrl+C to stop)');
  if (args.contains('--open') && Platform.isWindows) {
    await Process.run('rundll32.exe', ['url.dll,FileProtocolHandler', url]);
  }
  await server.forEach((request) async {
    final res = request.response;
    try {
      final path = '/${request.uri.pathSegments.join('/')}';
      final file = files[path == '/' ? '/index.html' : path];
      if (request.method != 'GET' && request.method != 'HEAD') {
        res.statusCode = 405;
      } else if (file == null) {
        res.statusCode = 404;
        res.headers.contentType = ContentType.json;
        res.write(jsonEncode({'error': 'Not found'}));
      } else {
        res.headers.set(
          'Content-Type',
          types[file.path.split('.').last] ?? 'application/octet-stream',
        );
        res.headers.set('Cache-Control', 'no-cache');
        res.contentLength = await file.length();
        if (request.method == 'GET') {
          await res.addStream(file.openRead());
        }
      }
      stdout.writeln('${request.method} $path ${res.statusCode}');
    } catch (e) {
      stderr.writeln(e);
    } finally {
      await res.close();
    }
  });
}
