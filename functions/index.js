const functions = require("firebase-functions");
const { onRequest } = require("firebase-functions/v2/https");
const { onSchedule } = require("firebase-functions/v2/scheduler");
const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const logger = require("firebase-functions/logger");

const admin = require("firebase-admin");

admin.initializeApp();
const db = admin.firestore();

/* =========================================================
   0️⃣ Test HTTP Function
========================================================= */
exports.helloWorld = onRequest({ region: "asia-south1" }, (req, res) => {
  res.status(200).send("Hello from Firebase Cloud Functions!");
});

/* =====================================================
1️⃣ Create User Profile on Signup (GEN-1 AUTH)
===================================================== */
exports.createUserProfile = functions
  .region("asia-south1")
  .auth.user()
  .onCreate(async (user) => {
    await db
      .collection("users")
      .doc(user.uid)
      .set({
        name: user.displayName || "",
        email: user.email,
        companyId: "",
        role: "staff",
        isActive: true,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    logger.info("User profile created", { uid: user.uid });
  });

/* =====================================================
2️⃣ Restrict Max Employees (GEN-2 Firestore)
===================================================== */
exports.checkCompanyUserLimit = onDocumentCreated(
  { region: "asia-south1", document: "users/{userId}" },
  async (event) => {
    const user = event.data.data();
    if (!user.companyId) return;

    const usersSnap = await db
      .collection("users")
      .where("companyId", "==", user.companyId)
      .get();

    const companySnap = await db
      .collection("companies")
      .doc(user.companyId)
      .get();

    if (!companySnap.exists) return;

    const company = companySnap.data();

    if (usersSnap.size > company.maxUsers) {
      await event.data.ref.update({ isActive: false });
    }
    logger.warn("User disabled: max users exceeded", {
      companyId: user.companyId,
      userId: event.params.userId,
    });
  },
);
/* =========================================================
   3️⃣ Subscription Expiry Warning (Daily 9 AM IST)
========================================================= */
exports.subscriptionExpiryCheck = onSchedule(
  {
    region: "asia-south1",
    schedule: "every day 09:00",
    timeZone: "Asia/Kolkata",
  },
  async () => {
    const today = new Date();
    const warningDate = new Date(today);
    warningDate.setDate(today.getDate() + 3);

    const companiesSnap = await db.collection("companies").get();

    for (const doc of companiesSnap.docs) {
      const company = doc.data();
      if (!company?.subscriptionEnd || !company.isActive) continue;

      const endDate = new Date(company.subscriptionEnd);

      if (endDate <= warningDate) {
        await db.collection("notifications").add({
          companyId: doc.id,
          message: "⚠️ Subscription expiring in 3 days",
          type: "expiry-warning",
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
        });
      }
    }

    logger.info("Subscription expiry warnings sent");
  },
);

/* =====================================================
3️⃣ Subscription Reminder (14 & 7 days)
===================================================== */
exports.subscriptionReminder = onSchedule(
  {
    region: "asia-south1",
    schedule: "every day 09:00",
    timeZone: "Asia/Kolkata",
  },
  async () => {
    const today = new Date();
    const companies = await db.collection("companies").get();

    for (const doc of companies.docs) {
      const c = doc.data();
      if (!c.isActive) continue;

      const end = new Date(c.subscriptionEnd);
      const diffDays = Math.ceil((end - today) / (1000 * 60 * 60 * 24));

      if (diffDays === 14 || diffDays === 7) {
        await db.collection("notifications").add({
          companyId: doc.id,
          message: `⚠️ Subscription expires in ${diffDays} days`,
          type: "expiry-warning",
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
        });
      }
    }
    logger.info("Subscription reminders sent");
  },
);

/* =====================================================
4️⃣ Disable Expired Companies & Users
===================================================== */
exports.disableExpiredCompanies = onSchedule(
  {
    region: "asia-south1",
    schedule: "every day 00:00",
    timeZone: "Asia/Kolkata",
  },
  async () => {
    const today = new Date();
    const companies = await db.collection("companies").get();

    for (const doc of companies.docs) {
      const company = doc.data();
      if (!company.isActive) continue;

      if (new Date(company.subscriptionEnd) < today) {
        await doc.ref.update({ isActive: false });

        const users = await db
          .collection("users")
          .where("companyId", "==", doc.id)
          .get();

        users.forEach((u) => u.ref.update({ isActive: false }));
      }
    }
    logger.info("Expired companies disabled and users deactivated");
  },
);
exports.notifyBeforeExpiry = functions.pubsub
  .schedule("every day 09:00")
  .timeZone("Asia/Kolkata")
  .onRun(async () => {
    const today = new Date();
    const companies = await admin
      .firestore()
      .collection("companies")
      .where("isActive", "==", true)
      .get();

    for (const doc of companies.docs) {
      const data = doc.data();
      const endDate = data.subscriptionEnd.toDate();

      const diffDays = Math.ceil((endDate - today) / (1000 * 60 * 60 * 24));

      let message = null;

      if (diffDays === 7) {
        message = "Your subscription will expire in 7 days";
      } else if (diffDays === 3) {
        message = "Your subscription will expire in 3 days";
      } else if (diffDays === 1) {
        message = "Your subscription expires tomorrow";
      }

      if (message) {
        await admin.messaging().send({
          topic: `company_${doc.id}`,
          notification: {
            title: "Subscription Reminder",
            body: message,
          },
        });
      }
    }

    return null;
  });
// /**crt code with all function no error
//  * Firebase Cloud Functions
//  * Node.js 22
//  * Region: asia-south1 (India)
//  */

// const functions = require("firebase-functions"); // Gen-1 (Auth)
// const { onRequest } = require("firebase-functions/v2/https");
// const { onSchedule } = require("firebase-functions/v2/scheduler");
// const { onDocumentCreated } = require("firebase-functions/v2/firestore");
// const logger = require("firebase-functions/logger");

// const admin = require("firebase-admin");
// admin.initializeApp();

// const db = admin.firestore();

// /* =========================================================
//    0️⃣ Test HTTP Function
// ========================================================= */
// exports.helloWorld = onRequest({ region: "asia-south1" }, (req, res) => {
//   res.status(200).send("Hello from Firebase Cloud Functions!");
// });

// /* =========================================================
//    1️⃣ Create Firestore User on Auth Signup (GEN-1)
// ========================================================= */
// exports.createUserProfile = functions
//   .region("asia-south1")
//   .auth.user()
//   .onCreate(async (user) => {
//     if (!user?.uid) return;

//     await db
//       .collection("users")
//       .doc(user.uid)
//       .set({
//         name: user.displayName || "",
//         email: user.email || "",
//         role: "staff",
//         companyId: "",
//         isActive: true,
//         createdAt: admin.firestore.FieldValue.serverTimestamp(),
//       });

//     logger.info("User profile created", { uid: user.uid });
//   });

// /* =========================================================
//    2️⃣ Enforce Company maxUsers Limit (GEN-2 Firestore)
// ========================================================= */
// exports.checkCompanyUserLimit = onDocumentCreated(
//   {
//     region: "asia-south1",
//     document: "users/{userId}",
//   },
//   async (event) => {
//     if (!event.data) return;

//     const user = event.data.data();
//     if (!user?.companyId) return;

//     const companyRef = db.collection("companies").doc(user.companyId);
//     const companySnap = await companyRef.get();
//     if (!companySnap.exists) return;

//     const company = companySnap.data();
//     if (!company?.maxUsers) return;

//     const usersSnap = await db
//       .collection("users")
//       .where("companyId", "==", user.companyId)
//       .get();

//     if (usersSnap.size > company.maxUsers) {
//       await event.data.ref.update({ isActive: false });

//       logger.warn("User disabled: max users exceeded", {
//         companyId: user.companyId,
//         userId: event.params.userId,
//       });
//     }
//   },
// );

// /* =========================================================
//    3️⃣ Subscription Expiry Warning (Daily 9 AM IST)
// ========================================================= */
// exports.subscriptionExpiryCheck = onSchedule(
//   {
//     region: "asia-south1",
//     schedule: "every day 09:00",
//     timeZone: "Asia/Kolkata",
//   },
//   async () => {
//     const today = new Date();
//     const warningDate = new Date(today);
//     warningDate.setDate(today.getDate() + 3);

//     const companiesSnap = await db.collection("companies").get();

//     for (const doc of companiesSnap.docs) {
//       const company = doc.data();
//       if (!company?.subscriptionEnd || !company.isActive) continue;

//       const endDate = new Date(company.subscriptionEnd);

//       if (endDate <= warningDate) {
//         await db.collection("notifications").add({
//           companyId: doc.id,
//           message: "⚠️ Subscription expiring in 3 days",
//           type: "expiry-warning",
//           createdAt: admin.firestore.FieldValue.serverTimestamp(),
//         });
//       }
//     }

//     logger.info("Subscription expiry warnings sent");
//   },
// );

// /* =========================================================
//    4️⃣ Disable Expired Companies (Daily Midnight IST)
// ========================================================= */
// exports.disableExpiredCompanies = onSchedule(
//   {
//     region: "asia-south1",
//     schedule: "every day 00:00",
//     timeZone: "Asia/Kolkata",
//   },
//   async () => {
//     const today = new Date();
//     const companiesSnap = await db.collection("companies").get();

//     for (const doc of companiesSnap.docs) {
//       const company = doc.data();
//       if (!company?.subscriptionEnd || !company.isActive) continue;

//       const endDate = new Date(company.subscriptionEnd);

//       if (endDate < today) {
//         await doc.ref.update({ isActive: false });

//         logger.warn("Company disabled (subscription expired)", {
//           companyId: doc.id,
//         });
//       }
//     }

//     logger.info("Expired companies processed");
//   },
// );

// // /**
// //  * Firebase Cloud Functions
// //  * Node.js 22
// //  */

// // const functions = require("firebase-functions"); // Auth trigger (v1)
// // const { onRequest } = require("firebase-functions/v2/https");
// // const { onSchedule } = require("firebase-functions/v2/scheduler");
// // const { onDocumentCreated } = require("firebase-functions/v2/firestore");
// // const logger = require("firebase-functions/logger");

// // const admin = require("firebase-admin");
// // admin.initializeApp();

// // const db = admin.firestore();

// // /* =========================================================
// //    0️⃣ Test HTTP Function
// // ========================================================= */
// // exports.helloWorld = onRequest((req, res) => {
// //   res.status(200).send("Hello from Firebase Cloud Functions!");
// // });

// // /* =========================================================
// //    1️⃣ Create Firestore User on Auth Signup
// // ========================================================= */
// // exports.createUserProfile = functions.auth.user().onCreate(async (user) => {
// //   if (!user?.uid) return;

// //   await db
// //     .collection("users")
// //     .doc(user.uid)
// //     .set({
// //       name: user.displayName || "",
// //       email: user.email || "",
// //       role: "staff",
// //       companyId: "",
// //       isActive: true,
// //       createdAt: admin.firestore.FieldValue.serverTimestamp(),
// //     });

// //   logger.info("User profile created", { uid: user.uid });
// // });

// // /* =========================================================
// //    2️⃣ Enforce Company maxUsers Limit
// // ========================================================= */
// // exports.checkCompanyUserLimit = onDocumentCreated(
// //   "users/{userId}",
// //   async (event) => {
// //     if (!event.data) return;

// //     const user = event.data.data();
// //     if (!user?.companyId) return;

// //     const companyRef = db.collection("companies").doc(user.companyId);
// //     const companySnap = await companyRef.get();
// //     if (!companySnap.exists) return;

// //     const company = companySnap.data();
// //     if (!company?.maxUsers) return;

// //     const usersSnap = await db
// //       .collection("users")
// //       .where("companyId", "==", user.companyId)
// //       .get();

// //     if (usersSnap.size > company.maxUsers) {
// //       await event.data.ref.update({ isActive: false });
// //       logger.warn("User disabled: max users exceeded", {
// //         companyId: user.companyId,
// //       });
// //     }
// //   },
// // );

// // /* =========================================================
// //    3️⃣ Subscription Expiry Warning (Daily 9 AM)
// // ========================================================= */
// // exports.subscriptionExpiryCheck = onSchedule(
// //   {
// //     schedule: "every day 09:00",
// //     timeZone: "Asia/Kolkata",
// //   },
// //   async () => {
// //     const today = new Date();
// //     const warningDate = new Date(today);
// //     warningDate.setDate(today.getDate() + 3);

// //     const companiesSnap = await db.collection("companies").get();

// //     for (const doc of companiesSnap.docs) {
// //       const company = doc.data();
// //       if (!company?.subscriptionEnd || !company.isActive) continue;

// //       const endDate = new Date(company.subscriptionEnd);

// //       if (endDate <= warningDate) {
// //         await db.collection("notifications").add({
// //           companyId: doc.id,
// //           message: "⚠️ Subscription expiring in 3 days",
// //           type: "expiry-warning",
// //           createdAt: admin.firestore.FieldValue.serverTimestamp(),
// //         });
// //       }
// //     }

// //     logger.info("Subscription expiry warnings sent");
// //   },
// // );

// // /* =========================================================
// //    4️⃣ Disable Expired Companies (Daily Midnight)
// // ========================================================= */
// // exports.disableExpiredCompanies = onSchedule(
// //   {
// //     schedule: "every day 00:00",
// //     timeZone: "Asia/Kolkata",
// //   },
// //   async () => {
// //     const today = new Date();
// //     const companiesSnap = await db.collection("companies").get();

// //     for (const doc of companiesSnap.docs) {
// //       const company = doc.data();
// //       if (!company?.subscriptionEnd || !company.isActive) continue;

// //       const endDate = new Date(company.subscriptionEnd);

// //       if (endDate < today) {
// //         await doc.ref.update({ isActive: false });
// //         logger.warn("Company disabled (subscription expired)", {
// //           companyId: doc.id,
// //         });
// //       }
// //     }

// //     logger.info("Expired companies processed");
// //   },
// // );
