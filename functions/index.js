const { onCall, HttpsError } = require('firebase-functions/v2/https');
const { defineSecret, defineString } = require('firebase-functions/params');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');
const { getStorage } = require('firebase-admin/storage');

initializeApp();
const db = getFirestore();
const githubToken = defineSecret('GITHUB_TOKEN');
const repoOwner = defineString('GITHUB_REPO_OWNER');
const repoName = defineString('GITHUB_REPO_NAME');

exports.startBuild = onCall({ secrets: [githubToken], timeoutSeconds: 60 }, async (request) => {
  if (!request.auth) throw new HttpsError('unauthenticated', 'سجل الدخول أولاً.');
  const jobId = String(request.data?.jobId || '');
  if (!/^\d{10,20}$/.test(jobId)) throw new HttpsError('invalid-argument', 'رقم طلب البناء غير صحيح.');
  const jobRef = db.collection('buildJobs').doc(jobId);
  const jobSnap = await jobRef.get();
  if (!jobSnap.exists || jobSnap.data().uid !== request.auth.uid) throw new HttpsError('permission-denied', 'هذا المشروع لا يخص حسابك.');
  const storagePath = jobSnap.data().storagePath;
  if (typeof storagePath !== 'string' || !storagePath.startsWith(`projects/${request.auth.uid}/`)) throw new HttpsError('failed-precondition', 'ملف المشروع غير موجود.');
  const bucket = getStorage().bucket();
  const [sourceUrl] = await bucket.file(storagePath).getSignedUrl({ action: 'read', expires: Date.now() + 60 * 60 * 1000 });
  const owner = repoOwner.value();
  const repo = repoName.value();
  if (!owner || !repo) throw new HttpsError('failed-precondition', 'إعدادات مستودع GitHub غير مكتملة.');
  const response = await fetch(`https://api.github.com/repos/${owner}/${repo}/actions/workflows/build.yml/dispatches`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${githubToken.value()}`, Accept: 'application/vnd.github+json', 'X-GitHub-Api-Version': '2022-11-28', 'Content-Type': 'application/json' },
    body: JSON.stringify({ ref: 'main', inputs: { job_id: jobId, source_url: sourceUrl } })
  });
  if (!response.ok) throw new HttpsError('internal', `تعذر بدء GitHub Actions (HTTP ${response.status}).`);
  await jobRef.update({ status: 'queued', updatedAt: FieldValue.serverTimestamp() });
  return { accepted: true, jobId };
});
