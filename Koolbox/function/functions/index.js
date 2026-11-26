const {
    logger
} = require('firebase-functions');
const {
    onDocumentCreated,
    onDocumentUpdated,
    onDocumentDeleted
} = require('firebase-functions/v2/firestore');
const {
    initializeApp
} = require('firebase-admin/app');
const {
    getFirestore,
    Timestamp,
    FieldValue,
    FieldPath,
    Filter
} = require('firebase-admin/firestore');
const {
    getMessaging
} = require('firebase-admin/messaging');
const {
    v4: uuidv4
} = require("uuid");
const {
    onCall,
    onRequest,
    HttpsError
} = require("firebase-functions/v2/https");
const {
    getAuth
} = require("firebase-admin/auth");

initializeApp();

const db = getFirestore();

// ----------------------------------------------------------------------
// IMPORTANT: timeoutSeconds = 540 (max) so the function can stay alive
// during the secondsForOrderCancel wait. With the default 60s timeout
// the function process gets KILLED before setTimeout fires, which is
// why orders were not auto-cancelling.
// ----------------------------------------------------------------------
exports.assignOrder = onDocumentUpdated({
    document: 'orders/{orderId}',
    timeoutSeconds: 540,
    memory: '512MiB',
}, async (event) => {
    const before = event.data.before.data();
    const orderData = event.data.after.data();
    if (before.orderStatus === orderData.orderStatus) {
        console.log("⚠️ Order status unchanged. Skipping...");
        return null;
    }

    // ✅ 1. Skip if deliveryType is take_away
    if (orderData.deliveryType === 'take_away') {
        console.log(`📦 Order ${orderData.id} is 'take_away'. Skipping driver assignment.`);
        return null;
    }

    // ✅ 2. Proceed only for accepted or rejected orders
    if (!['order_accepted', 'driver_rejected'].includes(orderData.orderStatus)) {
        return null;
    }

    const rejectedDriverIds = orderData.rejectedDriverIds || [];

    const orderLocation = orderData?.vendorAddress?.location;
    if (!orderLocation || !orderLocation.latitude || !orderLocation.longitude) {
        console.error("🚨 Invalid vendor location in order:", orderData.vendorAddress);
        return null;
    }

    // 🆕 BATCHING — try to stack onto a busy platform driver first.
    // If a batch candidate passes every admin-configured gate, the order
    // is added to that driver's activeOrderIds and we exit early.
    // Self-delivery drivers (vendorId set) are excluded inside.
    try {
        const batched = await tryBatchOrderToBusyDriver(orderData, orderLocation, rejectedDriverIds);
        if (batched) {
            console.log(`🎯 Order ${orderData.id} batched onto busy driver ${batched.driverId} (batchId=${batched.batchId})`);

            const settingData = await db.collection("settings").doc("constant").get();
            const orderSeconds = parseInt(settingData.data().secondsForOrderCancel, 10) || 60;
            console.log(`⏳ Waiting ${orderSeconds}s for driver ${batched.driverId} to accept batched order ${orderData.id}...`);

            await new Promise((resolve) => setTimeout(resolve, orderSeconds * 1000));

            const updatedOrder = (await db.collection("orders").doc(orderData.id).get()).data();

            if (updatedOrder.orderStatus === "driver_assigned") {
                console.log(`⏰ Driver ${batched.driverId} did not accept batched order ${orderData.id}. Removing & reassigning...`);

                await db.collection("orders").doc(orderData.id).update({
                    rejectedDriverIds: FieldValue.arrayUnion([batched.driverId])
                });

                await removeOrderFromDriver(batched.driverId, orderData.id);

                const driverSnap = await db.collection("driver_users").doc(batched.driverId).get();
                const driverData = driverSnap.exists ? driverSnap.data() : null;
                if (driverData && driverData.fcmToken) {
                    await sendNotificationToDriver(
                        driverData.fcmToken,
                        'Stacked Order Timed Out ⏰',
                        `Stacked order #${orderData.id.substring(0, 4)} was removed because you didn't respond in time.`,
                        false
                    );
                }
                await saveNotification({
                    type: "order",
                    title: "Stacked Order Timed Out ⏰",
                    description: `Stacked order #${orderData.id.substring(0, 4)} was removed because you didn't respond in time.`,
                    orderId: orderData.id,
                    driverId: batched.driverId,
                    senderId: "system",
                });

                await reassignOrCancelOrder(orderData.id);
            } else {
                console.log(`✅ Batched order ${orderData.id} already accepted/handled.`);
            }

            return null;
        }
    } catch (e) {
        console.error("⚠️ Batching attempt threw — falling back to single-driver assignment:", e);
    }

    // Get nearest available driver
    const nearestDrivers = await getNearestAvailableDrivers(orderLocation, rejectedDriverIds, orderData.zoneId);
    console.log(`📍 Found ${nearestDrivers.length} eligible nearby drivers for order: ${orderData.id}`);

    if (nearestDrivers.length === 0) {
        console.log("🚫 No nearby drivers found for order:", orderData.id);
        const settingData = await db.collection("settings").doc("constant").get();
        const orderSeconds = parseInt(settingData.data().secondsForOrderCancel, 10) || 60;

        console.log(`⏳ Waiting ${orderSeconds} seconds before canceling order...`);

        // AWAIT the delay (was setTimeout fire-and-forget which never ran
        // because Cloud Function instance terminated on return).
        await new Promise((resolve) => setTimeout(resolve, orderSeconds * 1000));

        const updatedOrderDoc = await db.collection("orders").doc(orderData.id).get();
        const updatedOrder = updatedOrderDoc.data();

        /// cancel only if still searching driver
        if (updatedOrder.orderStatus === "order_accepted" ||
            updatedOrder.orderStatus === "driver_rejected") {

            console.log("❌ No drivers found within time. Canceling order...");
            await reassignOrCancelOrder(orderData.id);
        } else {
            console.log("✅ Order already assigned. Cancel skipped.");
        }

        return null;
    }

    for (let driver of nearestDrivers) {
        if (driver.active === true && driver.isOnline === true && (driver.vendorId === null || driver.vendorId === "")) {
            // If driver accepts, assign order to them
            await assignOrderToDriver(orderData.id, driver.driverId);
            await sendNotificationToDriver(
                driver.fcmToken,
                'New Order Request 🛎️',
                `New Order Available: #${orderData.id.substring(0, 4)}`,
                true
            );
            await saveNotification({
                type: "order",
                title: "New Order Request 🛎️",
                description: `New Order Available: #${orderData.id.substring(0, 4)}`,
                orderId: orderData.id,
                driverId: driver.driverId,
                senderId: "system",
            });

            const settingData = await db.collection("settings").doc("constant").get();
            const orderSeconds = parseInt(settingData.data().secondsForOrderCancel, 10) || 60;
            console.log(`⏳ Waiting ${orderSeconds} seconds for ${driver.firstName} to accept...`);

            // AWAIT the delay (was setTimeout fire-and-forget which never ran
            // because Cloud Function instance terminated on return).
            await new Promise((resolve) => setTimeout(resolve, orderSeconds * 1000));

            const updatedOrder = (await db.collection("orders").doc(orderData.id).get()).data();

            if (updatedOrder.orderStatus === "driver_assigned") {
                console.log(`Driver ${driver.firstName} did not Accept ${orderData.id}.`);

                await db.collection("orders").doc(orderData.id).update({
                    rejectedDriverIds: FieldValue.arrayUnion(driver.driverId)
                });

                await removeOrderFromDriver(driver.driverId, orderData.id);

                await sendNotificationToDriver(
                    driver.fcmToken,
                    'Order Timed Out ⏰',
                    `Order #${orderData.id.substring(0, 4)} was reassigned because you didn't respond in time.`,
                    false
                );
                await saveNotification({
                    type: "order",
                    title: "Order Timed Out ⏰",
                    description: `Order #${orderData.id.substring(0, 4)} was reassigned because you didn't respond in time.`,
                    orderId: orderData.id,
                    driverId: driver.driverId,
                    senderId: "system",
                });

                console.log(`${driver.firstName} driver cleaned up & reassign the order..`);
                await reassignOrCancelOrder(orderData.id);
            }
            return null; // Stop the loop once the order is assigned
        }
    }
    console.log("🚫 No active eligible drivers could be assigned.");
    return null;
});

// Function to get nearest available drivers
async function getNearestAvailableDrivers(orderLocation, rejectedDriverIds, orderZoneId) {
    try {
        console.log("🧭 Fetching available drivers...");
        const driversRef = db.collection('driver');
        const snapshot = await driversRef.where('isOnline', '==', true).where('status', '==', 'free').get();

        console.log(`🧾 Total online & free drivers found: ${snapshot.size}`);

        if (snapshot.empty) {
            console.warn("⚠️ No drivers in 'free' & 'online' state.");
            return [];
        }

        const settingsDoc = await db.collection("settings").doc("globalValue").get();
        const driverRadius = parseFloat(settingsDoc.data()?.radius || 100);
        console.log(`📏 Search Radius: ${driverRadius} km`);

        const drivers = [];

        snapshot.forEach((doc) => {
            const driverData = doc.data();
            const driverLocation = driverData?.location;

            // ✅ Zone match check
            const driverZones = driverData.zoneIds || [];
            if (!driverZones.includes(orderZoneId)) {
                console.log(`🚫 Skipped ${driverData.firstName || doc.id} (zone mismatch)`);
                return;
            }

            if (!driverLocation?.latitude || !driverLocation?.longitude) {
                console.warn(`⚠️ Driver ${doc.id} missing valid location.`);
                return;
            }

            // ✅ Ensure lat/lng are numbers (Fix for incorrect large distances)
            const driverLoc = {
                latitude: parseFloat(driverLocation.latitude),
                longitude: parseFloat(driverLocation.longitude),
            };

            const orderLoc = {
                latitude: parseFloat(orderLocation.latitude),
                longitude: parseFloat(orderLocation.longitude),
            };

            const distance = calculateDistance(orderLoc, driverLoc);

            console.log(`📍 Driver: ${driverData.firstName || doc.id}, Distance: ${distance.toFixed(2)} km`);

            if (distance <= driverRadius && !rejectedDriverIds.includes(doc.id)) {
                drivers.push({
                    ...driverData,
                    driverId: doc.id,
                    distance
                });
            } else if (distance > driverRadius) {
                console.log(`🚫 Skipped ${driverData.firstName || doc.id} (out of radius).`);
            } else if (rejectedDriverIds.includes(doc.id)) {
                console.log(`🚫 Skipped ${driverData.firstName || doc.id} (already rejected).`);
            }
        });

        console.log(`✅ ${drivers.length} drivers within radius and not rejected.`);
        drivers.sort((a, b) => a.distance - b.distance);

        return drivers;
    } catch (error) {
        console.error("❌ Error fetching nearest drivers:", error);
        return [];
    }
}

// Function to assign the order to the driver
async function assignOrderToDriver(orderId, driverId) {
    const orderDoc = await db.collection('orders').doc(orderId).get();
    const order = orderDoc.data();

    if (order.deliveryType === 'take_away') {
        console.warn(`🚫 Tried to assign driver to take_away order ${orderId}. Ignored.`);
        return;
    }

    // Update the order to assign the driver
    await db.collection('orders').doc(orderId).update({
        driverId: driverId,
        orderStatus: 'driver_assigned',
        assignedAt: FieldValue.serverTimestamp()
    });

    // Update the driver's status to 'busy'
    await db.collection('driver').doc(driverId).update({
        status: 'busy',
        activeOrderIds: [orderId]
    });
}

// ============================================================
// BATCHING — Phase 1
// ============================================================

/**
 * Tries to stack `orderData` onto an existing busy driver whose current
 * run satisfies EVERY admin-configured gate. Returns { driverId, batchId }
 * on success, or null if no eligible driver was found / batching disabled.
 *
 * Hard rules (always enforced regardless of settings):
 *  - Self-delivery drivers (driver.vendorId set & non-empty) are EXCLUDED
 *  - Drivers in `rejectedDriverIds` for this order are EXCLUDED
 *  - Drivers already at maxOrdersPerDriver are EXCLUDED
 */
async function tryBatchOrderToBusyDriver(orderData, orderLocation, rejectedDriverIds) {
    // 1. Read batching settings
    const settingSnap = await db.collection('settings').doc('batching_setting').get();
    if (!settingSnap.exists) {
        console.log("🪫 batching_setting doc missing — batching skipped.");
        return null;
    }
    const setting = settingSnap.data() || {};
    if (setting.isActive !== true) {
        console.log("🪫 batching disabled — skipping batch logic.");
        return null;
    }

    const maxOrders = parseInt(setting.maxOrdersPerDriver, 10) || 1;
    if (maxOrders < 2) {
        console.log(`🪫 maxOrdersPerDriver=${maxOrders} → no stacking possible.`);
        return null;
    }

    // 2. Min order amount gate
    const orderTotal = parseFloat(orderData.totalAmount || '0');
    const minOrderAmount = parseFloat(setting.minOrderAmountForBatching || '0');
    if (orderTotal < minOrderAmount) {
        console.log(`🪫 Order total ${orderTotal} < minOrderAmount ${minOrderAmount} — not batchable.`);
        return null;
    }

    // 3. Read distance gates (interpreted in the global distance unit
    // configured in App Settings — but we only need a number here).
    const restaurantPickupRadius = parseFloat(setting.restaurantPickupRadius || '0') || 0;
    const customerDropDetourRadius = parseFloat(setting.customerDropDetourRadius || '0') || 0;
    const driverToRestaurantRadius = parseFloat(setting.driverToRestaurantRadius || '0') || 0;

    // 4. Pull busy drivers
    const busySnap = await db.collection('driver')
        .where('isOnline', '==', true)
        .where('status', '==', 'busy')
        .get();

    if (busySnap.empty) {
        console.log("🪫 No busy drivers — nothing to batch onto.");
        return null;
    }

    const newOrderVendorLoc = {
        latitude: parseFloat(orderLocation.latitude),
        longitude: parseFloat(orderLocation.longitude),
    };
    const newOrderCustomerLoc = orderData?.customerAddress?.location ? {
        latitude: parseFloat(orderData.customerAddress.location.latitude),
        longitude: parseFloat(orderData.customerAddress.location.longitude),
    } : null;

    for (const doc of busySnap.docs) {
        const driver = doc.data();
        const driverId = doc.id;

        // EXCLUSIONS
        if (rejectedDriverIds.includes(driverId)) continue;
        if (driver.vendorId && driver.vendorId !== "") {
            console.log(`⏭️ ${driverId} skipped: self-delivery driver`);
            continue;
        }
        const driverZones = driver.zoneIds || [];
        if (orderData.zoneId && !driverZones.includes(orderData.zoneId)) {
            console.log(`⏭️ ${driverId} skipped: zone mismatch`);
            continue;
        }

        const activeIds = Array.isArray(driver.activeOrderIds) ? driver.activeOrderIds.filter(Boolean) : [];
        if (activeIds.length === 0) continue;
        if (activeIds.length >= maxOrders) {
            console.log(`⏭️ ${driverId} skipped: at max stack (${activeIds.length}/${maxOrders})`);
            continue;
        }

        // DISTANCE GATES
        const driverLoc = driver.location ? {
            latitude: parseFloat(driver.location.latitude),
            longitude: parseFloat(driver.location.longitude),
        } : null;
        if (!driverLoc) continue;

        const driverToNewRestaurantKm = calculateDistance(newOrderVendorLoc, driverLoc);
        if (driverToRestaurantRadius > 0 && driverToNewRestaurantKm > driverToRestaurantRadius) {
            console.log(`⏭️ ${driverId} skipped: driver→new restaurant ${driverToNewRestaurantKm.toFixed(2)} > ${driverToRestaurantRadius}`);
            continue;
        }

        // Load the driver's current orders to compare against
        const currentOrdersSnap = await db.collection('orders')
            .where(FieldPath.documentId(), 'in', activeIds.slice(0, 10))
            .get();

        let restaurantGateFailed = false;
        let customerGateFailed = false;

        for (const cdoc of currentOrdersSnap.docs) {
            const co = cdoc.data();
            const coVendor = co?.vendorAddress?.location;
            const coCustomer = co?.customerAddress?.location;

            if (coVendor) {
                const d = calculateDistance(newOrderVendorLoc, {
                    latitude: parseFloat(coVendor.latitude),
                    longitude: parseFloat(coVendor.longitude),
                });
                if (restaurantPickupRadius > 0 && d > restaurantPickupRadius) {
                    console.log(`⏭️ ${driverId} skipped: restaurant→restaurant ${d.toFixed(2)} > ${restaurantPickupRadius}`);
                    restaurantGateFailed = true;
                    break;
                }
            }

            if (coCustomer && newOrderCustomerLoc) {
                const d = calculateDistance(newOrderCustomerLoc, {
                    latitude: parseFloat(coCustomer.latitude),
                    longitude: parseFloat(coCustomer.longitude),
                });
                if (customerDropDetourRadius > 0 && d > customerDropDetourRadius) {
                    console.log(`⏭️ ${driverId} skipped: customer↔customer ${d.toFixed(2)} > ${customerDropDetourRadius}`);
                    customerGateFailed = true;
                    break;
                }
            }
        }
        if (restaurantGateFailed || customerGateFailed) continue;

        // ✅ All gates passed — stack the order onto this driver.
        const batchId = activeIds.length === 1
            ? `batch_${driverId}_${Date.now()}`
            : (await (async () => {
                // Reuse existing batchId if the first order already has one
                const firstOrderSnap = await db.collection('orders').doc(activeIds[0]).get();
                return firstOrderSnap.data()?.batchId || `batch_${driverId}_${Date.now()}`;
            })());

        await assignOrderToBatch({
            orderId: orderData.id,
            driverId,
            batchId,
            batchSequence: activeIds.length + 1,
            allOrderIds: [...activeIds, orderData.id],
        });

        // Notify driver of the stack offer
        if (driver.fcmToken) {
            await sendNotificationToDriver(
                driver.fcmToken,
                '➕ Stacked Order Added',
                `New order #${orderData.id.substring(0, 4)} added to your current run.`,
                true,
            );
        }
        await saveNotification({
            type: "order",
            title: "➕ Stacked Order Added",
            description: `New order #${orderData.id.substring(0, 4)} added to your current run.`,
            orderId: orderData.id,
            driverId,
            senderId: "system",
        });
        return { driverId, batchId };
    }

    return null;
}

async function assignOrderToBatch({ orderId, driverId, batchId, batchSequence, allOrderIds }) {
    await db.collection('orders').doc(orderId).update({
        driverId,
        orderStatus: 'driver_assigned',
        assignedAt: FieldValue.serverTimestamp(),
        batchId,
        batchSequence,
    });

    // Backfill batchId on the FIRST order in the run if it isn't set yet
    // so admin/reports can group them.
    if (allOrderIds.length === 2) {
        const firstId = allOrderIds[0];
        const firstSnap = await db.collection('orders').doc(firstId).get();
        if (firstSnap.exists && !firstSnap.data().batchId) {
            await db.collection('orders').doc(firstId).update({
                batchId,
                batchSequence: 1,
            });
        }
    }

    await db.collection('driver').doc(driverId).update({
        activeOrderIds: allOrderIds,
    });
}

/**
 * Removes a single order from a driver's activeOrderIds.
 * If the driver has no remaining orders, resets to free.
 * If the driver still has other orders, keeps status busy
 * and keeps the driver busy with remaining orders.
 */
async function removeOrderFromDriver(driverId, orderId) {
    const driverRef = db.collection('driver').doc(driverId);
    const driverSnap = await driverRef.get();
    if (!driverSnap.exists) return;

    const driver = driverSnap.data();
    const activeIds = Array.isArray(driver.activeOrderIds)
        ? driver.activeOrderIds.filter(Boolean)
        : [];

    const remaining = activeIds.filter(id => id !== orderId);

    if (remaining.length === 0) {
        await driverRef.update({
            status: "free",
            activeOrderIds: [],
        });
        console.log(`🟢 Driver ${driverId} has no remaining orders → status: free`);
    } else {
        await driverRef.update({
            activeOrderIds: remaining,
        });
        console.log(`🔵 Driver ${driverId} still has ${remaining.length} order(s) → stays busy`);
    }
}

async function reassignOrCancelOrder(orderId) {
    const orderRef = db.collection("orders").doc(orderId);
    const orderDetails = (await orderRef.get()).data();

    if (orderDetails.deliveryType === 'take_away') {
        console.log(`📦 Order ${orderId} is 'take_away'. Skipping reassignment.`);
        return;
    }

    const rejectedDriverIds = orderDetails.rejectedDriverIds || [];
    const orderLocation = orderDetails?.vendorAddress?.location;

    // Try batching onto a busy driver first
    if (orderLocation) {
        try {
            const batched = await tryBatchOrderToBusyDriver(orderDetails, orderLocation, rejectedDriverIds);
            if (batched) {
                console.log(`🎯 Reassign: Order ${orderId} batched onto busy driver ${batched.driverId}`);

                const settingData = await db.collection("settings").doc("constant").get();
                const orderSeconds = parseInt(settingData.data().secondsForOrderCancel, 10) || 60;
                console.log(`⏳ Reassign: Waiting ${orderSeconds}s for driver ${batched.driverId} to accept batched order ${orderId}...`);

                await new Promise((resolve) => setTimeout(resolve, orderSeconds * 1000));

                const updatedOrder = (await orderRef.get()).data();

                if (updatedOrder.orderStatus === "driver_assigned") {
                    console.log(`⏰ Reassign: Driver ${batched.driverId} did not accept batched order ${orderId}. Removing & reassigning...`);

                    await orderRef.update({
                        rejectedDriverIds: FieldValue.arrayUnion([batched.driverId])
                    });

                    await removeOrderFromDriver(batched.driverId, orderId);

                    const driverSnap = await db.collection("driver_users").doc(batched.driverId).get();
                    const driverData = driverSnap.exists ? driverSnap.data() : null;
                    if (driverData && driverData.fcmToken) {
                        await sendNotificationToDriver(
                            driverData.fcmToken,
                            'Stacked Order Timed Out ⏰',
                            `Stacked order #${orderId.substring(0, 4)} was removed because you didn't respond in time.`,
                            false
                        );
                    }
                    await saveNotification({
                        type: "order",
                        title: "Stacked Order Timed Out ⏰",
                        description: `Stacked order #${orderId.substring(0, 4)} was removed because you didn't respond in time.`,
                        orderId,
                        driverId: batched.driverId,
                        senderId: "system",
                    });

                    await reassignOrCancelOrder(orderId);
                }

                return;
            }
        } catch (e) {
            console.error("⚠️ Batching attempt in reassign threw:", e);
        }
    }

    const nearestDrivers = await getNearestAvailableDrivers(orderLocation, rejectedDriverIds, orderDetails.zoneId);

    for (let driver of nearestDrivers) {
        if (driver.active === true && driver.isOnline === true && (driver.vendorId === null || driver.vendorId === "")) {
            await assignOrderToDriver(orderId, driver.driverId);
            await sendNotificationToDriver(
                driver.fcmToken,
                'New Order Request 🛎️',
                `New Order Available: #${orderDetails.id.substring(0, 4)}`,
                true
            );
            await saveNotification({
                type: "order",
                title: "New Order Request 🛎️",
                description: `New Order Available: #${orderDetails.id.substring(0, 4)}`,
                orderId,
                driverId: driver.driverId,
                senderId: "system",
            });

            const settingData = await db.collection("settings").doc("constant").get();
            const orderSeconds = parseInt(settingData.data().secondsForOrderCancel, 10) || 60;

            await new Promise((resolve) => setTimeout(resolve, orderSeconds * 1000));

            const updatedOrder = (await orderRef.get()).data();

            if (updatedOrder.orderStatus === "driver_assigned") {
                console.log(`Driver ${driver.firstName} did not Accept ${orderDetails.id}.`);

                await orderRef.update({
                    rejectedDriverIds: FieldValue.arrayUnion(driver.driverId)
                });

                await removeOrderFromDriver(driver.driverId, orderId);

                await sendNotificationToDriver(
                    driver.fcmToken,
                    'Order Timed Out ⏰',
                    `Order #${orderDetails.id.substring(0, 4)} was reassigned because you didn't respond in time.`,
                    false
                );
                await saveNotification({
                    type: "order",
                    title: "Order Timed Out ⏰",
                    description: `Order #${orderDetails.id.substring(0, 4)} was reassigned because you didn't respond in time.`,
                    orderId,
                    driverId: driver.driverId,
                    senderId: "system",
                });

                console.log(`${driver.firstName} driver cleaned up & reassign the order..`);
                await reassignOrCancelOrder(orderId);
            }
            return null;
        }
    }
    console.log(`No available drivers for order ${orderId}. Cancelling order.`);

    if (orderDetails.driverId) {
        await removeOrderFromDriver(orderDetails.driverId, orderId);
        console.log(`Driver ${orderDetails.driverId} cleaned up due to order cancellation.`);
    }

    await orderRef.update({
        driverId: '',
        orderStatus: 'order_cancel',
        cancelledReason: 'No Nearest Driver Available'
    });

    const userProfile = await getUserProfile(orderDetails.customerId);
    if (!userProfile || !userProfile.fcmToken) {
        console.warn(`No valid profile or FCM token for booking ${orderId}`);
        return;
    }

    await sendNotificationToDriver(
        userProfile.fcmToken,
        'Order Cancelled 🛎️',
        `Your Order #${orderId.substring(0, 4)} has been cancelled because the nearest driver not available.`,
        false
    );

    await saveNotification({
        type: "order",
        title: "Order Cancelled 🛎️",
        description: `Your Order #${orderId.substring(0, 4)} has been cancelled because the nearest driver not available.`,
        orderId: orderDetails.id,
        customerId: orderDetails.customerId,
        senderId: 'system',
    });

    const ownerProfile = await getOwnerProfileByVendorId(orderDetails.vendorId);
    if (!ownerProfile || !ownerProfile.fcmToken) {
        console.warn(`No valid Owner profile or FCM token for booking ${orderId}`);
        return;
    }
    await sendNotificationToDriver(
        ownerProfile.fcmToken,
        'Order Cancelled 🛎️',
        `Your Order #${orderId.substring(0, 4)} has been cancelled because the nearest driver not available.`,
        false
    );

    await saveNotification({
        type: "order",
        title: "Order Cancelled 🛎️",
        description: `Your Order #${orderId.substring(0, 4)} has been cancelled because the nearest driver not available.`,
        orderId: orderDetails.id,
        ownerId: ownerProfile.id,
        senderId: 'system',
    });

    if (orderDetails.paymentStatus === true && orderDetails.paymentType !== "Cash on Delivery") {
        await amountRefund(orderDetails);
    }
}

async function getUserProfile(customerId) {
    try {
        const userProfile = await db.collection('customers').doc(customerId).get();
        if (!userProfile.exists) {
            console.warn("no profile fetched..", $customerId);
            return;
        }

        return userProfile.data();
    } catch (error) {
        console.error('Error fetching profile for customerId: ${customerId}', error);
        return null;
    }

}

async function getOwnerProfileByVendorId(vendorId) {
    try {
        /// 1️⃣ Get Vendor Document
        const vendorDoc = await db.collection('vendors').doc(vendorId).get();

        if (!vendorDoc.exists) {
            console.warn("No Vendor found..", vendorId);
            return null;
        }

        const vendorData = vendorDoc.data();
        const ownerId = vendorData.ownerId;

        if (!ownerId) {
            console.warn("Vendor has no ownerId..", vendorId);
            return null;
        }

        /// 2️⃣ Get Owner Profile
        const ownerProfile = await db.collection('owner').doc(ownerId).get();

        if (!ownerProfile.exists) {
            console.warn("No Owner profile found..", ownerId);
            return null;
        }

        return ownerProfile.data();

    } catch (error) {
        console.error(`Error fetching Owner via VendorId: ${vendorId}`, error);
        return null;
    }
}

async function amountRefund(orderModel) {
    try {

        if (!orderModel || !orderModel.id || !orderModel.customerId || !orderModel.vendorId || !orderModel.totalAmount || !orderModel.paymentType) {
            console.error('Invalid bookingModel data. Required fields are missing.');
            return;
        }

        if (!orderModel.paymentStatus) {
            console.log(`Payment not completed for order ${orderModel.id}. Refund not processed.`);
            return;
        }

        const customerRefundTransaction = {
            id: uuidv4(),
            amount: orderModel.totalAmount.toString(),
            createdDate: Timestamp.now(),
            userId: orderModel.customerId,
            isCredit: true,
            type: "user",
            transactionId: orderModel.id,
            note: `Order Cancelled`,
            paymentType: "Wallet",
        };
        await db.collection("wallet_transaction").doc(customerRefundTransaction.id).set(customerRefundTransaction);

        const customerDoc = db.collection("customers").doc(orderModel.customerId);
        const customerData = await customerDoc.get();
        let customerBalance = customerData.exists ? parseFloat(customerData.data().walletAmount) || 0 : 0;
        await customerDoc.update({
            walletAmount: (customerBalance + parseFloat(orderModel.totalAmount)).toFixed(2)
        });

        console.log(`Amount Updated : ${customerData.data().walletAmount}`)
    } catch (e) {
        console.log('Error in refund : ', e);
    }
}

async function sendNotificationToDriver(fcmToken, title, body, isNewOrder = false) {
    const message = {
        token: fcmToken,
        notification: {
            title: title,
            body: body,
        },
        android: {
            notification: {
                sound: isNewOrder ? "order_sound" : "default",
                channelId: isNewOrder ? "orders_channel" : "default_channel", // must exist in Driver app
            },
        },
        'apns': {
            'headers': {
                'apns-priority': '10'
            },
            'payload': {
                'aps': {
                    'alert': {
                        'title': title,
                        'body': body
                    }, // Required for iOS display
                    'sound': isNewOrder ? 'order_sound.wav' : 'default',
                    'content-available': 1, // Optional: for background updates
                },
            },
        },
        data: {
            isNewOrder: isNewOrder ? "true" : "false", // 👈 important
            type: "order",
        },
    };

    try {
        await getMessaging().send(message);
        console.log("Notification sent to Driver:", fcmToken);
    } catch (error) {
        console.error("Error sending Driver notification:", error);
    }
}

async function saveNotification({
    type,
    title,
    description,
    orderId,
    driverId = null,
    customerId = null,
    employeeId = null,
    isRead = false,
    senderId = "system"
}) {
    try {
        const notification = {
            id: uuidv4(),
            type,
            title,
            description,
            orderId,
            driverId,
            customerId,
            senderId,
            employeeId,
            isRead,
            createdAt: Timestamp.now()
        };

        await db.collection("notification").doc(notification.id).set(notification);
        console.log(`✅ Notification saved: ${title} → userId: ${driverId || customerId}`);
    } catch (error) {
        console.error("❌ Failed to save notification:", error);
    }
}


// Calculate the distance between two locations (simplified example, can use a library for better accuracy)
function calculateDistance(location1, location2) {
    const lat1 = parseFloat(location1.latitude);
    const lon1 = parseFloat(location1.longitude);
    const lat2 = parseFloat(location2.latitude);
    const lon2 = parseFloat(location2.longitude);

    if (isNaN(lat1) || isNaN(lon1) || isNaN(lat2) || isNaN(lon2)) {
        console.error("⚠️ Invalid coordinates:", { location1, location2 });
        return 999999; // large distance to skip invalid drivers
    }

    const R = 6371; // Radius of Earth in km
    const dLat = (lat2 - lat1) * Math.PI / 180;
    const dLon = (lon2 - lon1) * Math.PI / 180;
    const a =
        Math.sin(dLat / 2) * Math.sin(dLat / 2) +
        Math.cos(lat1 * Math.PI / 180) * Math.cos(lat2 * Math.PI / 180) *
        Math.sin(dLon / 2) * Math.sin(dLon / 2);
    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    return R * c;
}

exports.deleteDriverAccount = onCall(async (request) => {
    try {
        const driverId = request.data.driverId;
        if (!driverId) {
            throw new HttpsError("invalid-argument", "Driver ID is required");
        }

        // Delete from Firestore
        await db.collection("driver").doc(driverId).delete();
        // Delete from Firebase Authentication
        await getAuth().deleteUser(driverId);

        return {
            success: true,
            message: "Driver deleted successfully"
        };
    } catch (error) {
        console.error("❌ Error deleting driver:", error);
        throw new HttpsError("internal", error.message || "Unknown error");
    }
});

exports.deleteCustomerInAuth = onDocumentDeleted(
    "customers/{uid}",
    async (event) => {
        const uid = event.params.uid;

        try {
            await admin.auth().deleteUser(uid);
            console.log(`✅ Auth user deleted: ${uid}`);
        } catch (error) {
            console.error("❌ Error deleting auth user:", error);
        }
    }
);

exports.assignQueuedTickets = onDocumentCreated(
    "help_support_chat/{id}",
    async () => {

        try {
            // :one: Fetch online + active support agents
            const employeesSnap = await db
                .collection("admin")
                .where("isActive", "==", true)
                .where("isOnline", "==", true)
                .where("roleId", "==", "aafd59df-0567-4ac3-8114-aa99d11ad960")
                .get();

            if (employeesSnap.empty) {
                console.log(":warning: No support agents online");
                return null;
            }

            const employees = employeesSnap.docs.map(d => ({ id: d.id, fcmToken: d.data().fcmToken, firstName: d.data().name || "Support Agent" }));

            // :two: Fetch ALL pending tickets (old + new)
            const pendingSnap = await db
                .collection("help_support_chat")
                .where("employeeId", "==", null)
                .orderBy("openAt", "asc")
                .get();

            if (pendingSnap.empty) return null;

            // :three: Find last assigned ticket (for round-robin start)
            const lastAssignedSnap = await db
                .collection("help_support_chat")
                .where("employeeId", "!=", null)
                .orderBy("openAt", "desc")
                .limit(1)
                .get();

            let empIndex = 0;

            if (!lastAssignedSnap.empty) {
                const lastEmp = lastAssignedSnap.docs[0].data().employeeId;
                const idx = employees.indexOf(lastEmp);
                if (idx !== -1) empIndex = (idx + 1) % employees.length;
            }

            // :four: Assign ALL pending tickets
            const batch = db.batch();

            // We use Promise.all to ensure all notifications are triggered
            const notificationPromises = pendingSnap.docs.map(async (doc) => {
                const ticketData = doc.data();
                const assignedEmployee = employees[empIndex];

                // Update Firestore Batch
                batch.update(doc.ref, {
                    employeeId: assignedEmployee.id,
                });

                // Prepare Notification Details
                const title = "New Support Ticket Assigned";
                const body = `You have a new chat request (ID: ${doc.id.substring(0, 6)})`;

                // :five: Send FCM & Save to DB
                if (assignedEmployee.fcmToken) {
                    await sendNotificationToDriver(
                        assignedEmployee.fcmToken,
                        title,
                        body,
                        false
                    );
                }

                await saveNotification({
                    type: "support",
                    title: title,
                    description: body,
                    orderId: doc.id, // or ticketId if you add that field to saveNotification
                    employeeId: assignedEmployee.id, // Using driverId field for employeeId
                    senderId: doc.userId,
                    isRead: false
                });

                // Increment index for next ticket in the loop
                empIndex = (empIndex + 1) % employees.length;
            });

            await Promise.all(notificationPromises);
            await batch.commit();

            console.log(`:white_check_mark: Assigned and notified for ${pendingSnap.size} tickets`);

        } catch (error) {
            console.error(":x: Error assigning tickets:", error);
        }
    }
);

exports.createStripeSession = onRequest(async (req, res) => {

    res.set("Access-Control-Allow-Origin", "*");
    res.set("Access-Control-Allow-Headers", "Content-Type");
    res.set("Access-Control-Allow-Methods", "POST, OPTIONS");

    if (req.method === "OPTIONS") {
        return res.status(204).send("");
    }

    try {

        const amount = req.body.amount;
        const successUrl = req.body.success_url;
        const cancelUrl = req.body.cancel_url;

        console.log("Amount:", amount);

        const doc = await db
            .collection("settings")
            .doc("payment")
            .get();

        console.log("Firestore Data:", doc.data());

        const stripeSecret = doc.data().strip.stripeSecret;

        const stripe = require("stripe")(stripeSecret);

        const session = await stripe.checkout.sessions.create({
            payment_method_types: ["card"],
            line_items: [{
                price_data: {
                    currency: "usd",
                    product_data: { name: "Wallet Topup" },
                    unit_amount: Number(amount) * 100,
                },
                quantity: 1,
            }],
            mode: "payment",
            success_url: successUrl,
            cancel_url: cancelUrl, a
        });

        res.json({ url: session.url });

    } catch (error) {

        console.error("Stripe Function Error:", error);

        res.status(500).json({
            error: error.message
        });

    }
});

// =====================================================================
// SMTP — "Send Test Mail" verification
// ---------------------------------------------------------------------
// Called from the admin panel's SMTP Settings screen so the admin can
// confirm their credentials work BEFORE saving them to Firestore.
//
// Why a Cloud Function and not a direct SMTP send from Flutter?
//   • The admin panel runs as a Flutter Web build. Browsers can't open
//     raw TCP sockets, so the `mailer` Dart package fails on web.
//   • Doing the send server-side via nodemailer keeps credentials off
//     the wire as much as possible (TLS to GCP, then TLS to the SMTP
//     server) and avoids any browser-side restrictions.
//
// The credentials are passed in with the request rather than read from
// Firestore — so the admin can test brand-new (unsaved) credentials.
// We never persist them here.
//
// Request payload (as `data`):
//   {
//     host       : string  // e.g. "smtp.gmail.com"
//     port       : number  // e.g. 465 (SSL) or 587 (TLS)
//     encryption : "SSL" | "TLS"
//     username   : string  // SMTP username
//     password   : string  // SMTP password / app-password
//     to         : string  // recipient address for the test email
//   }
//
// Returns: { success: true, messageId: "<…>" } on success, or
//          { success: false, error: "<reason>" } on failure.
// =====================================================================
const nodemailer = require("nodemailer");

exports.sendSmtpTestEmail = onCall(
    { cors: true, timeoutSeconds: 30 },
    async (request) => {
        const data = request.data || {};
        const required = ["host", "port", "encryption", "username", "password", "to"];
        for (const key of required) {
            if (data[key] === undefined || data[key] === null || data[key] === "") {
                throw new HttpsError(
                    "invalid-argument",
                    `Missing field: ${key}`
                );
            }
        }

        const port = parseInt(data.port, 10);
        if (Number.isNaN(port) || port <= 0) {
            throw new HttpsError("invalid-argument", "Invalid SMTP port.");
        }

        const isSsl = String(data.encryption).toUpperCase() === "SSL";

        const transporter = nodemailer.createTransport({
            host: data.host,
            port: port,
            secure: isSsl, // true = SSL (465), false = STARTTLS (587)
            auth: {
                user: data.username,
                pass: data.password,
            },
        });

        try {
            // Step 1: prove the connection / auth works.
            await transporter.verify();

            // Step 2: actually send a tiny test email.
            const info = await transporter.sendMail({
                from: `"Go4Food Admin" <${data.username}>`,
                to: data.to,
                subject: "Go4Food — SMTP test successful ✅",
                text:
                    "This is a test message sent from the Go4Food Admin Panel. " +
                    "If you're reading this, your SMTP credentials are configured correctly.",
                html:
                    "<div style=\"font-family:Arial,sans-serif;color:#1b1b1f;\">" +
                    "<h2 style=\"color:#FF7A28;\">SMTP test successful ✅</h2>" +
                    "<p>This is a test message sent from the <strong>Go4Food Admin Panel</strong>.</p>" +
                    "<p>If you're reading this, your SMTP credentials are configured correctly " +
                    "and the panel can send transactional emails through this server.</p>" +
                    "<hr style=\"border:none;border-top:1px solid #eee;margin:24px 0;\"/>" +
                    "<p style=\"color:#888;font-size:12px;\">You can safely ignore this email.</p>" +
                    "</div>",
            });

            return { success: true, messageId: info.messageId || "" };
        } catch (err) {
            logger.error("SMTP test failed", err);
            // Surface a clean error message to the admin instead of a stack trace.
            throw new HttpsError(
                "failed-precondition",
                err && err.message ? err.message : "Unknown SMTP error",
            );
        }
    }
);

exports.sendTransactionalEmail = onCall(
    { cors: true, timeoutSeconds: 30 },
    async (request) => {

        const data = request.data || {};
        const { type, to, variables } = data;

        if (!type || !to) {
            throw new HttpsError("invalid-argument", "Missing type or to email");
        }

        try {
            // 1️⃣ SMTP SETTINGS
            const smtpSnap = await db.collection("settings").doc("smtp_settings").get();

            if (!smtpSnap.exists) {
                throw new HttpsError("failed-precondition", "SMTP not configured");
            }

            const smtp = smtpSnap.data();

            // ✅ FIX: support both naming styles
            const host = smtp.smtpHost || smtp.smtp_host;
            const port = parseInt(smtp.smtpPort || smtp.smtp_port);

            if (!host || !port) {
                throw new HttpsError("failed-precondition", "Invalid SMTP config");
            }

            // 2️⃣ TEMPLATE
            const templateSnap = await db
                .collection("email_template")
                .where("type", "==", type)
                .limit(1)
                .get();

            if (templateSnap.empty) {
                throw new HttpsError("not-found", `Template not found: ${type}`);
            }

            const template = templateSnap.docs[0].data();

            if (template.status !== true) {
                return { success: false, message: "Template disabled" };
            }

            let subject = template.subject || "";
            let body = template.body || "";

            // 3️⃣ VARIABLES
            if (variables) {
                Object.keys(variables).forEach((key) => {
                    const regex = new RegExp(`{{${key}}}`, "g");
                    subject = subject.replace(regex, variables[key]);
                    body = body.replace(regex, variables[key]);
                });
            }

            // 4️⃣ TRANSPORTER
            const transporter = nodemailer.createTransport({
                host: host,
                port: port,
                secure: String(smtp.encryption).toUpperCase() === "SSL",
                auth: {
                    user: smtp.username,
                    pass: smtp.password,
                },
            });

            // 🧪 Optional debug
            console.log("SMTP CONFIG:", { host, port });

            // 5️⃣ SEND
            const info = await transporter.sendMail({
                from: `"Go4Food" <${smtp.username}>`,
                to: to,
                subject: subject,
                html: body,
            });

            return {
                success: true,
                messageId: info.messageId || "",
            };

        } catch (err) {
            console.error("Transactional Email Error:", err);

            throw new HttpsError(
                "internal",
                err?.message || "Email sending failed"
            );
        }
    }
);