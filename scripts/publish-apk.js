const admin = require('./firebase-admin-init');
(async () => {
  const jobId = process.env.JOB_ID;
  if (!jobId) throw new Error('Missing JOB_ID');
  const bucket = admin.storage().bucket();
  const destination = `builds/${jobId}/app-release.apk`;
  await bucket.upload('/tmp/app-release.apk', { destination, metadata: { contentType: 'application/vnd.android.package-archive' } });
  const [apkUrl] = await bucket.file(destination).getSignedUrl({ action: 'read', expires: Date.now() + 7 * 24 * 60 * 60 * 1000 });
  await admin.firestore().collection('buildJobs').doc(jobId).set({ status: 'complete', apkUrl, updatedAt: admin.firestore.FieldValue.serverTimestamp() }, { merge: true });
  await admin.app().delete();
})().catch((e) => { console.error(e); process.exit(1); });
