const { admin } = require('../firebaseAdmin');

async function authenticate(req, res, next) {
  // Development-only bypass using `x-dev-email` header.
  // Only active when NODE_ENV is 'development'. This allows local testing
  // without obtaining a real Firebase ID token. Do NOT enable in production.
  try {
    if (process.env.NODE_ENV === 'development') {
      const devEmail = req.headers['x-dev-email'] || req.headers['x-dev-email'.toLowerCase()];
      if (devEmail && typeof devEmail === 'string' && devEmail.trim() !== '') {
        req.authUser = { email: devEmail.trim(), uid: `dev-${devEmail.trim()}` };
        console.warn('Using development auth bypass for', devEmail);
        return next();
      }
    }

    const header = req.headers.authorization;
    if (!header || !header.startsWith('Bearer ')) {
      return res.status(401).json({ error: 'Missing or invalid Authorization header.' });
    }

    const token = header.split(' ')[1];
    const decoded = await admin.auth().verifyIdToken(token);
    req.authUser = decoded;
    return next();
  } catch (error) {
    console.error('Firebase token verification failed:', error);
    return res.status(401).json({ error: 'Invalid Firebase ID token.' });
  }
}

module.exports = {
  authenticate,
};
