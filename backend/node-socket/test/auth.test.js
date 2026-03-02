const assert = require('assert');
process.env.JWT_SECRET = process.env.JWT_SECRET || 'test-secret';
const jwt = require('jsonwebtoken');
const { verifyToken, getTenantId } = require('../auth');

const secret = process.env.JWT_SECRET;

function test(name, fn) {
  try {
    fn();
    console.log('  ok:', name);
  } catch (err) {
    console.error('  fail:', name, err.message);
    process.exitCode = 1;
  }
}

console.log('auth');
test('verifyToken returns decoded payload for valid token', () => {
  const token = jwt.sign({ email: 'a@b.com', tenantId: 'tid-1' }, secret, { expiresIn: '1h' });
  const decoded = verifyToken(token);
  assert(decoded != null);
  assert.strictEqual(decoded.email, 'a@b.com');
  assert.strictEqual(decoded.tenantId, 'tid-1');
});
test('verifyToken returns null for invalid token', () => {
  assert.strictEqual(verifyToken('invalid'), null);
  assert.strictEqual(verifyToken(null), null);
});
test('getTenantId extracts tenantId from decoded', () => {
  assert.strictEqual(getTenantId({ tenantId: 't1' }), 't1');
  assert.strictEqual(getTenantId({ tenant_id: 't2' }), 't2');
  assert.strictEqual(getTenantId({}), null);
});
