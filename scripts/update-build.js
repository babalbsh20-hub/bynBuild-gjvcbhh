const admin = require('./firebase-admin-init');
(async () => {
  const jobId = process.env.JOB_ID;
  const status = process.argv[2];
  if (!jobId || !['building', 'failed'].includes(status)) throw new Error('Invalid job ID or status');
  await admin.firestore().collection('buildJobs').doc(jobId).set({ status, updatedAt: admin.firestore.FieldValue.serverTimestamp() }, { merge: true });
  await admin.app().delete();
})().catch((e) => { console.error(e); process.exit(1); });
