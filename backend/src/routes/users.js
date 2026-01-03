const express = require('express');
const { db } = require('../firebaseAdmin');
const { authenticate } = require('../middleware/auth');

const router = express.Router();
const USERS_COLLECTION = 'mailerx_users';

const FREE_LIMITS = {
  plan: 'free',
  translationLimit: 10,
  replyLimit: 10,
  summaryLimit: 10,
};

function formatUserRecord(data) {
  const translationLimit = Number(data.translationLimit ?? FREE_LIMITS.translationLimit);
  const replyLimit = Number(data.replyLimit ?? FREE_LIMITS.replyLimit);
  const summaryLimit = Number(data.summaryLimit ?? FREE_LIMITS.summaryLimit);
  const aiLimit = Number(data.aiLimit ?? (translationLimit + replyLimit + summaryLimit));
  return {
    id: null,
    name: data.name ?? '',
    email: data.email ?? '',
    plan: data.plan ?? FREE_LIMITS.plan,
    aiUsed: Number(data.aiUsed ?? 0),
    aiLimit: aiLimit,
    translationUsed: Number(data.translationUsed ?? 0),
    translationLimit: translationLimit,
    replyUsed: Number(data.replyUsed ?? 0),
    replyLimit: replyLimit,
    summaryUsed: Number(data.summaryUsed ?? 0),
    summaryLimit: summaryLimit,
    createdAt: data.createdAt ?? new Date().toISOString(),
    periodStart: data.periodStart ?? new Date().toISOString(),
  };
}

function buildRecordFromBody(body, existing = {}) {
  const translationLimit = Number(body.translationLimit ?? existing.translationLimit ?? FREE_LIMITS.translationLimit);
  const replyLimit = Number(body.replyLimit ?? existing.replyLimit ?? FREE_LIMITS.replyLimit);
  const summaryLimit = Number(body.summaryLimit ?? existing.summaryLimit ?? FREE_LIMITS.summaryLimit);
  const aiLimit = Number(body.aiLimit ?? existing.aiLimit ?? (translationLimit + replyLimit + summaryLimit));

  return {
    name: body.name ?? existing.name ?? '',
    email: body.email ?? existing.email ?? '',
    plan: body.plan ?? existing.plan ?? FREE_LIMITS.plan,
    aiUsed: Number(body.aiUsed ?? existing.aiUsed ?? 0),
    aiLimit,
    translationUsed: Number(body.translationUsed ?? existing.translationUsed ?? 0),
    translationLimit,
    replyUsed: Number(body.replyUsed ?? existing.replyUsed ?? 0),
    replyLimit,
    summaryUsed: Number(body.summaryUsed ?? existing.summaryUsed ?? 0),
    summaryLimit,
    createdAt: body.createdAt ?? existing.createdAt ?? new Date().toISOString(),
    periodStart: body.periodStart ?? existing.periodStart ?? new Date().toISOString(),
  };
}

function validateEmailMatch(requestEmail, tokenEmail) {
  if (!requestEmail || !tokenEmail) {
    return false;
  }
  return requestEmail.toLowerCase() === tokenEmail.toLowerCase();
}

router.get('/:email', authenticate, async (req, res) => {
  const email = req.params.email;
  if (!validateEmailMatch(email, req.authUser.email)) {
    return res.status(403).json({ error: 'Email does not match token owner.' });
  }
  try {
    const snapshot = await db.collection(USERS_COLLECTION).doc(email).get();
    if (!snapshot.exists) {
      return res.status(404).json({ error: 'User not found.' });
    }
    return res.json(formatUserRecord(snapshot.data() ?? {}));
  } catch (error) {
    console.error('Error fetching user:', error);
    return res.status(500).json({ error: 'Unable to load user.' });
  }
});

router.post('/', authenticate, async (req, res) => {
  const body = req.body;
  const email = body.email;
  if (!validateEmailMatch(email, req.authUser.email)) {
    return res.status(403).json({ error: 'Email does not match current user.' });
  }
  if (!email) {
    return res.status(400).json({ error: 'Email is required to create a user.' });
  }

  try {
    const docRef = db.collection(USERS_COLLECTION).doc(email);
    const snapshot = await docRef.get();
    if (snapshot.exists) {
      return res.status(409).json({ error: 'User already exists.' });
    }
    const record = buildRecordFromBody(body);
    await docRef.set(record, { merge: true });
    return res.status(201).json(formatUserRecord(record));
  } catch (error) {
    console.error('Error creating user:', error);
    return res.status(500).json({ error: 'Unable to create user.' });
  }
});

router.put('/:email', authenticate, async (req, res) => {
  const email = req.params.email;
  if (!validateEmailMatch(email, req.authUser.email)) {
    return res.status(403).json({ error: 'Email does not match current user.' });
  }
  try {
    const docRef = db.collection(USERS_COLLECTION).doc(email);
    const snapshot = await docRef.get();
    const existing = snapshot.exists ? snapshot.data() : {};
    const record = buildRecordFromBody(req.body, existing);
    await docRef.set(record, { merge: true });
    return res.json(formatUserRecord(record));
  } catch (error) {
    console.error('Error updating user:', error);
    return res.status(500).json({ error: 'Unable to update user.' });
  }
});

module.exports = router;
