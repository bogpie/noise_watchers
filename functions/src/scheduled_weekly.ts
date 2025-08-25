import {onSchedule} from "firebase-functions/v2/scheduler";
import * as admin from "firebase-admin";

export const resetWeeklyPoints = onSchedule(
  {
    schedule: "every sunday 23:59",
    timeZone: "Europe/Bucharest",
  },
  async (event) => {
    console.log("Scheduled weekly points reset:", event);
    const db = admin.firestore();
    const userProgressRef = db.collection("user_progress");
    const snapshot = await userProgressRef.get();

    let batch = db.batch();
    let opCount = 0;

    snapshot.forEach((doc) => {
      batch.update(doc.ref, {weeklyPoints: 0});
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
