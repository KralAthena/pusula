const PORT = parseInt(process.env.PORT || '3000', 10);
const JWT_SECRET = process.env.JWT_SECRET || process.env.NODE_JWT_SECRET || 'pusula-demo-secret-change-in-production';
const CORS_ORIGINS = process.env.CORS_ORIGINS
  ? process.env.CORS_ORIGINS.split(',').map((s) => s.trim())
  : ['*'];

function getCorsOrigin() {
  if (CORS_ORIGINS.length === 1 && CORS_ORIGINS[0] === '*') return '*';
  return CORS_ORIGINS;
}

module.exports = { PORT, JWT_SECRET, CORS_ORIGINS, getCorsOrigin };
