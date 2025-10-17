const http = require('http');
const os = require('os');

const server = http.createServer((req, res) => {
  const body = `Hello from CodTech Internship Task 2 - chaman2025 - ${new Date().toISOString()} - Host: ${os.hostname()}\n`;
  console.log(body);
  res.writeHead(200, {'Content-Type': 'text/plain'});
  res.end(body);
});

server.listen(80, () => console.log('Server started on port 80'));