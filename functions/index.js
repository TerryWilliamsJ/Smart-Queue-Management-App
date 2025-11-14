const functions = require('firebase-functions');
const admin = require('firebase-admin');
admin.initializeApp();

// Cloud Function to handle queue operations and notifications
exports.onTokenCalled = functions.firestore
  .document('tokens/{tokenId}')
  .onUpdate(async (change, context) => {
    const newValue = change.after.data();
    const previousValue = change.before.data();

    // Check if status changed to 'called'
    if (newValue.status === 'called' && previousValue.status !== 'called') {
      const userId = newValue.userId;
      const tokenNumber = newValue.tokenNumber;

      // Get user data for FCM token
      const userDoc = await admin.firestore().collection('users').doc(userId).get();
      const userData = userDoc.data();

      if (userData && userData.fcmToken) {
        // Send push notification
        const message = {
          token: userData.fcmToken,
          notification: {
            title: 'Your Turn!',
            body: `Token ${tokenNumber} is now being called. Please proceed to the counter.`,
          },
          data: {
            tokenId: context.params.tokenId,
            tokenNumber: tokenNumber.toString(),
            type: 'token_called',
          },
        };

        try {
          await admin.messaging().send(message);
          console.log('Notification sent successfully');
        } catch (error) {
          console.error('Error sending notification:', error);
        }
      }

      // Store notification in Firestore
      await admin.firestore().collection('notifications').add({
        userId: userId,
        title: 'Your Turn!',
        body: `Token ${tokenNumber} is now being called.`,
        timestamp: admin.firestore.FieldValue.serverTimestamp(),
        read: false,
        type: 'token_called',
      });
    }
  });

// Function to calculate ETA for users in queue
exports.calculateQueueETA = functions.firestore
  .document('queues/{queueId}')
  .onUpdate(async (change, context) => {
    const newValue = change.after.data();
    const queueId = context.params.queueId;

    // Update ETA for all pending tokens
    const pendingTokens = newValue.pendingTokens || [];
    const avgProcessingTime = newValue.avgProcessingTime || 5;

    for (let i = 0; i < pendingTokens.length; i++) {
      const tokenNumber = pendingTokens[i];
      const eta = (i + 1) * avgProcessingTime; // ETA in minutes

      // Find the token document
      const tokenQuery = await admin.firestore()
        .collection('tokens')
        .where('queueId', '==', queueId)
        .where('tokenNumber', '==', tokenNumber)
        .where('status', '==', 'pending')
        .get();

      if (!tokenQuery.empty) {
        const tokenDoc = tokenQuery.docs[0];
        await tokenDoc.ref.update({
          eta: eta,
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        });
      }
    }
  });

// Function to send notifications when user is close to their turn
exports.notifyUserWhenClose = functions.firestore
  .document('queues/{queueId}')
  .onUpdate(async (change, context) => {
    const newValue = change.after.data();
    const previousValue = change.before.data();
    const queueId = context.params.queueId;

    // Check if current token changed
    if (newValue.currentToken !== previousValue.currentToken) {
      const pendingTokens = newValue.pendingTokens || [];

      // Notify users who are next (position 1-2)
      for (let i = 0; i < Math.min(2, pendingTokens.length); i++) {
        const tokenNumber = pendingTokens[i];
        const position = i + 1;

        // Find the token document
        const tokenQuery = await admin.firestore()
          .collection('tokens')
          .where('queueId', '==', queueId)
          .where('tokenNumber', '==', tokenNumber)
          .get();

        if (!tokenQuery.empty) {
          const tokenDoc = tokenQuery.docs[0];
          const tokenData = tokenDoc.data();
          const userId = tokenData.userId;

          // Get user data
          const userDoc = await admin.firestore().collection('users').doc(userId).get();
          const userData = userDoc.data();

          if (userData && userData.fcmToken) {
            const message = {
              token: userData.fcmToken,
              notification: {
                title: 'Almost Your Turn!',
                body: `You are now #${position} in line. Get ready!`,
              },
              data: {
                tokenId: tokenDoc.id,
                position: position.toString(),
                type: 'almost_turn',
              },
            };

            try {
              await admin.messaging().send(message);
            } catch (error) {
              console.error('Error sending notification:', error);
            }
          }

          // Store notification
          await admin.firestore().collection('notifications').add({
            userId: userId,
            title: 'Almost Your Turn!',
            body: `You are now #${position} in line.`,
            timestamp: admin.firestore.FieldValue.serverTimestamp(),
            read: false,
            type: 'almost_turn',
          });
        }
      }
    }
  });
