// backend/src/seedFirestore.js
const { db } = require('./firebaseAdmin');
const adminSdk = require('firebase-admin');

async function seed() {
  console.log('Seeding Firestore with sample data...');

  // Users collection
  const usersRef = db.collection('users');
  await usersRef.doc('user_yahya').set({
    name: 'Yahya',
    email: 'yahya@example.com',
    role: 'admin',
    createdAt: adminSdk.firestore.FieldValue.serverTimestamp(),
  });

  // Settings collection
  const settingsRef = db.collection('settings');
  await settingsRef.doc('app').set({
    name: 'MailerX',
    version: '1.0.0',
    seededAt: adminSdk.firestore.FieldValue.serverTimestamp(),
  });

  // Sample emails collection
  const emailsRef = db.collection('sample_emails');
  await emailsRef.add({
    to: 'test@example.com',
    subject: 'Welcome to MailerX',
    body: 'This is a seeded test email.',
    sent: false,
    createdAt: adminSdk.firestore.FieldValue.serverTimestamp(),
  });

  console.log('Seeding complete.');
}

seed().catch(err => {
  console.error('Seeding failed:', err);
  process.exit(1);
});
