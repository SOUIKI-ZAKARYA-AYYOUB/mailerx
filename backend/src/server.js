import 'dotenv/config';
import express from 'express';
import mongoose from 'mongoose';
import cors from 'cors';
import { OAuth2Client } from 'google-auth-library';
import { User } from './models/User.js';
import { auth, signJwt } from './middleware/auth.js';
import { resolveTier, tierDefaults } from './config/tierConfig.js';

const app = express();
app.use(cors());
app.use(express.json());

const client = new OAuth2Client(process.env.GOOGLE_CLIENT_ID);

// Health
app.get('/health', (_req, res) => res.json({ ok: true }));

// Google auth -> issue app JWT
app.post('/auth/google', async (req, res) => {
  const { idToken, name, email, photoUrl } = req.body;
  if (!idToken) return res.status(400).json({ error: 'idToken required' });

  try {
    const ticket = await client.verifyIdToken({
      idToken,
      audience: process.env.GOOGLE_CLIENT_ID,
    });
    const payload = ticket.getPayload();
    const googleId = payload.sub;
    const userEmail = email || payload.email;
    const displayName = name || payload.name || '';
    const picture = photoUrl || payload.picture || '';

    let user = await User.findOne({ googleId });
    if (!user) {
      const tier = resolveTier('free');
      user = await User.create({
        googleId,
        email: userEmail,
        name: displayName,
        photoUrl: picture,
        subscriptionTier: tier.name,
        usageLimit: tier.monthlyLimit,
      });
    }

    user.ensureReset();
    await user.save();

    const token = signJwt(user);
    res.json({
      token,
      user: {
        email: user.email,
        name: user.name,
        photoUrl: user.photoUrl,
        subscriptionTier: user.subscriptionTier,
        usageCount: user.usageCount,
        usageLimit: user.usageLimit,
      },
    });
  } catch (e) {
    console.error('Google auth failed', e);
    return res.status(401).json({ error: 'Invalid Google token' });
  }
});

// Current user
app.get('/me', auth, async (req, res) => {
  req.user.ensureReset();
  await req.user.save();
  res.json({
    email: req.user.email,
    name: req.user.name,
    photoUrl: req.user.photoUrl,
    subscriptionTier: req.user.subscriptionTier,
    usageCount: req.user.usageCount,
    usageLimit: req.user.usageLimit,
  });
});

// Consume AI usage
app.post('/usage/ai', auth, async (req, res) => {
  req.user.ensureReset();
  if (req.user.usageCount >= req.user.usageLimit) {
    return res.status(403).json({
      error: 'limit_exceeded',
      message: 'AI usage limit reached. Please upgrade.',
      subscriptionTier: req.user.subscriptionTier,
    });
  }
  req.user.usageCount += 1;
  await req.user.save();
  res.json({
    usageCount: req.user.usageCount,
    usageLimit: req.user.usageLimit,
  });
});

// List subscription tiers with upgrade URLs
app.get('/subscriptions', auth, (_req, res) => {
  const base = process.env.PAYMENT_PORTAL_URL || 'https://your-site.com/checkout';
  const plans = Object.values(tierDefaults).map((tier) => ({
    name: tier.name,
    monthlyLimit: tier.monthlyLimit,
    upgradeUrl: `${base}?tier=${tier.name}`,
  }));
  res.json(plans);
});

// Activate a tier after external payment (protected by admin key)
app.post('/subscriptions/:tier/activate', async (req, res) => {
  const adminKey = req.headers['x-admin-key'];
  if (!adminKey || adminKey !== process.env.ADMIN_API_KEY) {
    return res.status(401).json({ error: 'Unauthorized' });
  }
  const { userId } = req.body;
  const { tier } = req.params;
  if (!userId) return res.status(400).json({ error: 'userId required' });

  const targetTier = resolveTier(tier);
  const user = await User.findById(userId);
  if (!user) return res.status(404).json({ error: 'User not found' });

  user.subscriptionTier = targetTier.name;
  user.usageLimit = targetTier.monthlyLimit;
  user.usageCount = 0;
  user.lastReset = new Date();
  await user.save();
  res.json({ ok: true });
});

app.get('/', (_req, res) => {
  res.send('MailerX Backend is running.');
});

async function start() {
  await mongoose.connect(process.env.MONGO_URI);
  const port = process.env.PORT || 4000;
  app.listen(port, () => console.log(`API running on ${port}`));
}

start().catch((e) => {
  console.error('Failed to start server', e);
  process.exit(1);
});
