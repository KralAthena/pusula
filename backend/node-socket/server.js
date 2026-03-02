const http = require('http');
const { Server } = require('socket.io');
const { PORT, getCorsOrigin } = require('./config');
const { verifyToken, getTenantId } = require('./auth');

const server = http.createServer((req, res) => {
  if (req.url === '/health' && req.method === 'GET') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ status: 'ok' }));
    return;
  }
  res.writeHead(404);
  res.end();
});

const io = new Server(server, {
  cors: { origin: getCorsOrigin() },
  transports: ['websocket', 'polling'],
});

io.use((socket, next) => {
  const token = socket.handshake.auth?.token || socket.handshake.query?.token;
  const decoded = verifyToken(token);
  if (!decoded) {
    return next(new Error('Unauthorized'));
  }
  const tenantId = getTenantId(decoded);
  if (!tenantId) {
    return next(new Error('Missing tenantId'));
  }
  socket.data.tenantId = tenantId;
  next();
});

io.on('connection', (socket) => {
  const tenantId = socket.data.tenantId;
  const room = `tenant:${tenantId}`;
  socket.join(room);
  console.log('Client connected:', socket.id, 'room:', room);

  socket.on('new_transaction', (data) => {
    const amount = data != null && typeof data.amount === 'number' ? data.amount : null;
    const category = data != null && typeof data.category === 'string' ? data.category : (data?.category ?? 'General');
    if (amount == null || amount <= 0) {
      socket.emit('error', { message: 'Invalid payload: amount required' });
      return;
    }
    const payload = {
      user: data.user ?? 'User',
      amount,
      type: data.type ?? 'EXPENSE',
      category,
      tenantId,
    };
    io.to(room).emit('transaction_broadcast', payload);
    console.log('new_transaction', payload);
  });

  socket.on('disconnect', () => {
    console.log('Client disconnected:', socket.id);
  });
});

server.listen(PORT, () => {
  console.log('Pusula Socket.IO http://localhost:' + PORT);
});
