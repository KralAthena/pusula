const express = require('express');
const http = require('http');
const { Server } = require('socket.io');
const cors = require('cors');

const app = express();
app.use(cors());

const server = http.createServer(app);

const io = new Server(server, {
    cors: {
        origin: "*",
        methods: ["GET", "POST"]
    }
});

io.on('connection', (socket) => {
    console.log(`User connected: ${socket.id}`);

    // When a user makes an expense
    socket.on('new_transaction', (data) => {
        console.log('Transaction received:', data);

        // Broadcast to leaderboard/UI immediately
        io.emit('transaction_broadcast', {
            user: data.user,
            amount: data.amount,
            type: data.type,
            timestamp: new Date()
        });
    });

    socket.on('disconnect', () => {
        console.log(`User disconnected: ${socket.id}`);
    });
});

const PORT = process.env.PORT || 3000;
server.listen(PORT, () => {
    console.log(`Pusula Real-time Sockets listening on port ${PORT}`);
});
