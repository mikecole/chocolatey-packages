import http.server,json,sys
class H(http.server.BaseHTTPRequestHandler):
    def log_message(self,*a): pass
    def do_POST(self):
        q=json.loads(self.rfile.read(int(self.headers['Content-Length'])))
        a='A symbolic link is a file that points to another file or folder.'
        self.send_response(200)
        if q.get('stream'):
            self.send_header('Content-Type','text/event-stream');self.end_headers()
            for w in a.split(' '): self.wfile.write(('data: '+json.dumps({'choices':[{'index':0,'delta':{'content':w+' '}}]})+'\n\n').encode())
            self.wfile.write(b'data: [DONE]\n\n')
        else:
            self.send_header('Content-Type','application/json');self.end_headers();self.wfile.write(json.dumps({'choices':[{'message':{'content':a}}]}).encode())
http.server.HTTPServer(('127.0.0.1',8111),H).serve_forever()
