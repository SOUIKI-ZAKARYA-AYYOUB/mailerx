// backend/src/listFirestore.js
const { db } = require('./firebaseAdmin');

async function list() {
  const cols = await db.listCollections();
  for (const col of cols) {
    console.log('Collection:', col.id);
    const snap = await col.limit(10).get();
    snap.forEach(doc => {
      console.log(' ', doc.id, doc.data());
    });
  }
}

list().catch(err => {
  console.error(err);
  process.exit(1);
});