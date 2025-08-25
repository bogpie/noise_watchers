import {onSchedule} from "firebase-functions/v2/scheduler";
import * as admin from "firebase-admin";

export const resetClaimedToday = onSchedule(
  {
    schedule: "every day 00:00",
    timeZone: "Europe/Bucharest",
  },
  async (event) => {
    console.log("Scheduled event:", event);
    const db = admin.firestore();
    const userProgressRef = db.collection("user_progress");
    const snapshot = await userProgressRef.get();

    const defaultClaimedToday = {
      morning: false,
      afternoon: false,
      evening: false,
      night: false,
    };

    let batch = db.batch();
    let opCount = 0;

    snapshot.forEach((doc) => {
      batch.update(doc.ref, {claimedToday: defaultClaimedToday});
      opCount++;
      if (opCount === 500) {
        batch.commit();
        batch = db.batch();
        opCount = 0;
      }
    });

    if (opCount > 0) {
      await batch.commit();
    }
  }
);
