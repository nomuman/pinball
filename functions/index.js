const { initializeApp } = require("firebase-admin/app");
const { getFirestore } = require("firebase-admin/firestore");
const { firestore } = require("firebase-functions/v1");

const db = getFirestore(initializeApp());

exports.timedLeaderboardCleanup = firestore
  .document("leaderboard/{leaderboardEntry}")
  .onCreate(async () => {
    const overflow = await db.collection("leaderboard")
      .orderBy("score", "desc")
      .offset(10)
      .get();
    await Promise.all(overflow.docs.map((doc) => doc.ref.delete()));
  });
