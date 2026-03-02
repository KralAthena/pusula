const jwt = require('jsonwebtoken');
const { JWT_SECRET } = require('./config');

function verifyToken(token) {
  if (!token) return null;
  try {
    const decoded = jwt.verify(token, JWT_SECRET);
    return decoded;
  } catch {
    return null;
  }
}

function getTenantId(decoded) {
  return decoded.tenantId || decoded.tenant_id || null;
}

module.exports = { verifyToken, getTenantId };
