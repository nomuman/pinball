const { test, after } = require("node:test");
const assert = require("node:assert/strict");
const { getApp, deleteApp } = require("firebase-admin/app");
const { getFirestore } = require("firebase-admin/firestore");

if (!/^127\.0\.0\.1:\d+$/.test(process.env.FIRESTORE_EMULATOR_HOST ?? "") ||
    process.env.GCLOUD_PROJECT !== "demo-pinball-tests") {
  throw new Error("Run with a local Firestore emulator and project demo-pinball-tests");
}

const { timedLeaderboardCleanup } = require("../index.js");
const db = getFirestore();
const scores = db.collection("leaderboard");
after(() => deleteApp(getApp()));

test("the leaderboard retains the ten best scores after repeated events", async () => {
  const ids = Array.from({ length: 12 }, (_, i) => String(i + 1));
  await Promise.all(ids.map((id) => scores.doc(id).set({ score: Number(id) })));
  const entry = await scores.doc("12").get();
  await timedLeaderboardCleanup.run(entry, {});
  await timedLeaderboardCleanup.run(entry, {});

  const saved = await scores.orderBy("score", "desc").get();
  assert.deepEqual(saved.docs.map((doc) => doc.get("score")), [12, 11, 10, 9, 8, 7, 6, 5, 4, 3]);
});
