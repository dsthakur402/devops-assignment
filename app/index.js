const express = require('express');
const client = require('prom-client');
const os = require('os');

const app = express();
const register = client.register;

const httpRequestDurationMicroseconds = new client.Counter({
  name: 'node_request_count',
  help: 'Count of requests received'
});

app.get('/health', (req, res) => {
  httpRequestDurationMicroseconds.inc();
  res.json({ status: 'healthy', pod: process.env.HOSTNAME || os.hostname() });
});

app.get('/metrics', async (req, res) => {
  res.set('Content-Type', register.contentType);
  res.end(await register.metrics());
});

app.get('/', (req, res) => {
  res.send(process.env.GREETING || 'Hello');
});

const port = process.env.PORT || 8080;
app.listen(port, () => console.log(`Listening on ${port}`));
