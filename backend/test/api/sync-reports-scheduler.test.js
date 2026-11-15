const test = require('node:test');
const assert = require('node:assert/strict');

const { createTestContext } = require('../helpers/testApp');
const { DAY_MS } = require('../../src/middleware/subscription');

async function seedReportContext(ctx) {
  await ctx.request('POST', '/api/auth/register', {
    body: {
      name: 'Owner Analitik',
      email: 'owner@analitik.id',
      password: 'password123',
      storeName: 'Kedai Analitik',
      deviceName: 'Tab Owner',
      deviceFingerprint: 'ana-fp-1'
    }
  });
  const regOtp = ctx.mailer.sent.at(-1).meta.code;
  const owner = (
    await ctx.request('POST', '/api/auth/verify-register-otp', {
      body: {
        email: 'owner@analitik.id',
        otp: regOtp,
        deviceName: 'Tab Owner',
        deviceFingerprint: 'ana-fp-1',
        fcmToken: 'fcm-ana-owner'
      }
    })
  ).json;

  // Default store timezone is WIB (Asia/Jakarta); configure 10% exclusive tax
  await ctx.request('PATCH', '/api/settings', {
    token: owner.accessToken,
    body: { taxEnabled: true, taxRate: 10, taxInclusive: false }
  });

  const cat = (
    await ctx.request('POST', '/api/categories', {
      token: owner.accessToken,
      body: { name: 'Kopi' }
    })
  ).json.category;

  const latte = (
    await ctx.request('POST', '/api/products', {
      token: owner.accessToken,
      body: {
        categoryId: cat.id,
        name: 'Cafe Latte',
        sellPrice: 30000,
        costPrice: 10000,
        trackStock: true,
        stockQty: 50
      }
    })
  ).json.product;

  await ctx.request('POST', '/api/staff', {
    token: owner.accessToken,
    body: { name: 'Rina Manager', email: 'rina@analitik.id', role: 'manager' }
  });
  const mgrOtp = ctx.mailer.sent.at(-1).meta.code;
  const mgr = (
    await ctx.request('POST', '/api/auth/accept-invite', {
      body: {
        email: 'rina@analitik.id',
        otp: mgrOtp,
        password: 'mgrpass12',
        pin: '2233',
        deviceName: 'Tab Mgr',
        deviceFingerprint: 'ana-fp-2'
      }
    })
  ).json;

  await ctx.request('POST', '/api/staff', {
    token: owner.accessToken,
    body: { name: 'Toni Kasir', email: 'toni@analitik.id', role: 'kasir' }
  });
  const kasirOtp = ctx.mailer.sent.at(-1).meta.code;
  const kasir = (
    await ctx.request('POST', '/api/auth/accept-invite', {
      body: {
        email: 'toni@analitik.id',
        otp: kasirOtp,
        password: 'kasirpass1',
        pin: '3344',
        deviceName: 'Tab Kasir',
        deviceFingerprint: 'ana-fp-3'
      }
    })
  ).json;

  return {
    ownerToken: owner.accessToken,
    mgrToken: mgr.accessToken,
    kasirToken: kasir.accessToken,
    storeId: owner.store.id,
    cat,
    latte
  };
}

test('offline sync push handles idempotency, negative stock warnings, LWW conflict, and incremental pull', async () => {
  const ctx = await createTestContext();
  try {
    const { ownerToken, kasirToken, latte } = await seedReportContext(ctx);

    await ctx.request('POST', '/api/shifts/open', {
      token: kasirToken,
      body: { openingCash: 100000 }
    });

    // Offline push creates shift/order mutation and deducts stock; repeated push is idempotent
    const offlineOrderId = '11111111-1111-4111-8111-111111111111';
    const mut1 = {
      mutationId: 'mut-order-1',
      entityType: 'order',
      entityId: offlineOrderId,
      action: 'create',
      clientUpdatedAt: ctx.clock().toISOString(),
      payload: {
        id: offlineOrderId,
        receiptNumber: 'OFF-141126-C-0001',
        orderType: 'take_away',
        items: [{ productId: latte.id, qty: 51 }], // takes stock 50 -> -1 (negative warning)
        payments: [{ method: 'cash', amount: 1683000 }]
      }
    };

    const push1 = await ctx.request('POST', '/api/sync/push', {
      token: kasirToken,
      body: { mutations: [mut1] }
    });
    assert.equal(push1.status, 200);
    assert.equal(push1.json.results[0].status, 'applied');
    assert.equal(push1.json.results[0].warnings[0].code, 'NEGATIVE_STOCK');

    const pushDup = await ctx.request('POST', '/api/sync/push', {
      token: kasirToken,
      body: { mutations: [mut1] }
    });
    assert.equal(pushDup.status, 200);
    assert.equal(pushDup.json.results[0].status, 'duplicate');

    // LWW catalog conflict: advance clock and update Latte on server first, then push stale client timestamp
    const staleTime = new Date(ctx.clock().getTime() - 60 * 1000).toISOString();
    ctx.advanceMs(60 * 1000);
    await ctx.request('PATCH', `/api/products/${latte.id}`, {
      token: ownerToken,
      body: { sellPrice: 35000 }
    });

    const stalePush = await ctx.request('POST', '/api/sync/push', {
      token: ownerToken,
      body: {
        mutations: [
          {
            mutationId: 'mut-stale-prod',
            entityType: 'product',
            entityId: latte.id,
            action: 'upsert',
            clientUpdatedAt: staleTime,
            payload: { sellPrice: 28000 }
          }
        ]
      }
    });
    assert.equal(stalePush.status, 200);
    assert.equal(stalePush.json.results[0].status, 'conflict_ignored');

    // Verify full bootstrap pull (sinceSeq=0) and incremental pull (sinceSeq > 0)
    const pullFull = await ctx.request('GET', '/api/sync/pull?sinceSeq=0', { token: kasirToken });
    assert.equal(pullFull.status, 200);
    assert.equal(pullFull.json.fullSync, true);
    assert.equal(pullFull.json.hasMore, false);
    assert.equal(pullFull.json.nextSeq, pullFull.json.currentSeq);
    assert.ok(pullFull.json.subscriptionToken);
    assert.ok(pullFull.json.staffPinDirectory.length >= 2);
    assert.ok(pullFull.json.snapshot.products.length >= 1);
    assert.equal(pullFull.json.snapshot.products[0].sellPrice, 35000);
    assert.equal(pullFull.json.snapshot.products[0].costPrice, undefined);

    // Unsupported mutation (order + upsert) returns 400 instead of falling through to receipt_settings
    const badMut = await ctx.request('POST', '/api/sync/push', {
      token: ownerToken,
      body: {
        mutations: [
          {
            mutationId: 'mut-bad-order-upsert',
            entityType: 'order',
            entityId: offlineOrderId,
            action: 'upsert',
            payload: {}
          }
        ]
      }
    });
    assert.equal(badMut.status, 400);

    const pullInc = await ctx.request(
      'GET',
      `/api/sync/pull?sinceSeq=${Math.max(0, pullFull.json.currentSeq - 1)}`,
      { token: ownerToken }
    );
    assert.equal(pullInc.status, 200);
    assert.equal(pullInc.json.fullSync, false);
    assert.ok(pullInc.json.nextSeq >= pullFull.json.currentSeq - 1);
    assert.ok(pullInc.json.changes.length >= 1);
  } finally {
    await ctx.close();
  }
});

test('dashboard reports enforce role HPP privacy, same-hour daily comparison, and scheduler reminders', async () => {
  // Start at 2026-11-14T03:00:00.000Z == 10:00 WIB (UTC+7)
  const ctx = await createTestContext({ initialNow: '2026-11-14T03:00:00.000Z' });
  try {
    const { ownerToken, mgrToken, kasirToken, storeId, latte } = await seedReportContext(ctx);

    await ctx.request('POST', '/api/shifts/open', {
      token: ownerToken,
      body: { openingCash: 100000 }
    });

    // Day 1 at 10:00 WIB: 1 Latte (30.000 + 3.000 tax = 33.000)
    await ctx.request('POST', '/api/orders', {
      token: ownerToken,
      body: {
        orderType: 'dine_in',
        items: [{ productId: latte.id, qty: 1 }],
        payments: [{ method: 'cash', amount: 33000 }]
      }
    });

    // Day 1 at 15:00 WIB (after 11:00 cut-off): 2 Lattes -> should NOT count in yesterday same-hour comparison at 11:00 WIB Day 2
    ctx.setNow('2026-11-14T08:00:00.000Z');
    await ctx.request('POST', '/api/orders', {
      token: ownerToken,
      body: {
        orderType: 'take_away',
        items: [{ productId: latte.id, qty: 2 }],
        payments: [{ method: 'qris_static', amount: 66000 }]
      }
    });

    // Day 2 at 11:00 WIB (2026-11-15T04:00:00.000Z): 2 Lattes (66.000 gross, 60.000 net, 20.000 cost)
    ctx.setNow('2026-11-15T04:00:00.000Z');
    await ctx.request('POST', '/api/orders', {
      token: ownerToken,
      body: {
        orderType: 'dine_in',
        items: [{ productId: latte.id, qty: 2 }],
        payments: [{ method: 'cash', amount: 66000 }]
      }
    });

    // Invalid report date is rejected with 400
    const badDateDash = await ctx.request('GET', '/api/reports/dashboard?period=daily&date=not-a-date', {
      token: ownerToken
    });
    assert.equal(badDateDash.status, 400);

    // Kasir blocked from dashboard report
    const kasirDeny = await ctx.request('GET', '/api/reports/dashboard?period=daily', { token: kasirToken });
    assert.equal(kasirDeny.status, 403);

    // Manager sees operational sales WITHOUT HPP/profit fields
    const mgrDash = await ctx.request('GET', '/api/reports/dashboard?period=daily', { token: mgrToken });
    assert.equal(mgrDash.status, 200);
    assert.equal(mgrDash.json.summary.grossSales, 66000);
    assert.equal(mgrDash.json.summary.netSales, 60000);
    assert.equal(mgrDash.json.summary.totalCost, undefined);
    assert.equal(mgrDash.json.summary.grossProfit, undefined);

    // Owner sees full HPP + same-hour comparison (today 66000 vs yesterday up to 11:00 WIB 33000 -> +100%)
    const ownerDash = await ctx.request('GET', '/api/reports/dashboard?period=daily', { token: ownerToken });
    assert.equal(ownerDash.status, 200);
    assert.equal(ownerDash.json.summary.grossSales, 66000);
    assert.equal(ownerDash.json.summary.netSales, 60000);
    assert.equal(ownerDash.json.summary.totalCost, 20000);
    assert.equal(ownerDash.json.summary.grossProfit, 40000);
    assert.equal(ownerDash.json.comparison.previousGrossSales, 33000);
    assert.equal(ownerDash.json.comparison.deltaPercent, 100);
    assert.equal(ownerDash.json.timezone, 'Asia/Jakarta');
    assert.ok(Array.isArray(ownerDash.json.byCategory));
    assert.ok(Array.isArray(ownerDash.json.byShift));
    assert.ok(Array.isArray(ownerDash.json.lowStockProducts));
    assert.ok(Array.isArray(ownerDash.json.timeSeries));
    assert.equal(ownerDash.json.summary.cancelledCount, 0);

    // Scheduler triggers H-3, H-1, H-0 subscription reminders exactly once per stage
    const { runScheduledTasks } = require('../../src/jobs/scheduler');
    const sub = await ctx.prisma.subscription.findUnique({ where: { storeId } });
    const expMs = new Date(sub.expiresAt).getTime();

    const mailStart = ctx.mailer.sent.length;
    const fcmStart = ctx.fcm.sent.length;

    // Move to 2.5 days before expiry -> triggers H-3
    const h3Time = new Date(expMs - 2.5 * DAY_MS);
    const res1 = await runScheduledTasks({
      prisma: ctx.prisma,
      mailer: ctx.mailer,
      fcm: ctx.fcm,
      now: h3Time
    });
    assert.equal(res1.remindersSent, 1);
    assert.equal(ctx.mailer.sent.length, mailStart + 1);
    assert.equal(ctx.fcm.sent.length, fcmStart + 1);

    // Running again in same H-3 window sends 0 duplicates
    const resDup = await runScheduledTasks({
      prisma: ctx.prisma,
      mailer: ctx.mailer,
      fcm: ctx.fcm,
      now: h3Time
    });
    assert.equal(resDup.remindersSent, 0);

    // Move to 12 hours before expiry -> H-1; then expiry time -> H-0
    const resH1 = await runScheduledTasks({
      prisma: ctx.prisma,
      mailer: ctx.mailer,
      fcm: ctx.fcm,
      now: new Date(expMs - 12 * 3600 * 1000)
    });
    assert.equal(resH1.remindersSent, 1);

    const resH0 = await runScheduledTasks({
      prisma: ctx.prisma,
      mailer: ctx.mailer,
      fcm: ctx.fcm,
      now: new Date(expMs + 1000)
    });
    assert.equal(resH0.remindersSent, 1);

    // Hourly transaction digest runs once per completed hour bucket
    await ctx.prisma.storeSettings.update({
      where: { storeId },
      data: { txNotifMode: 'hourly' }
    });
    const digestRes1 = await runScheduledTasks({
      prisma: ctx.prisma,
      mailer: ctx.mailer,
      fcm: ctx.fcm,
      now: new Date('2026-11-15T05:05:00.000Z')
    });
    assert.equal(digestRes1.hourlyDigestsSent, 1);
    const digestResDup = await runScheduledTasks({
      prisma: ctx.prisma,
      mailer: ctx.mailer,
      fcm: ctx.fcm,
      now: new Date('2026-11-15T05:20:00.000Z')
    });
    assert.equal(digestResDup.hourlyDigestsSent, 0);

    // Cross-tenant sync/push mutation targeting another store entity is rejected
    await ctx.request('POST', '/api/auth/register', {
      body: {
        name: 'Owner B',
        email: 'ownerb@other.id',
        password: 'password123',
        storeName: 'Toko B',
        deviceName: 'Tab B',
        deviceFingerprint: 'other-fp-1'
      }
    });
    const otpB = ctx.mailer.sent.at(-1).meta.code;
    const tokB = (
      await ctx.request('POST', '/api/auth/verify-register-otp', {
        body: { email: 'ownerb@other.id', otp: otpB, deviceName: 'Tab B', deviceFingerprint: 'other-fp-1' }
      })
    ).json.accessToken;
    const crossPush = await ctx.request('POST', '/api/sync/push', {
      token: tokB,
      body: {
        mutations: [
          {
            mutationId: 'mut-cross-tenant-1',
            entityType: 'product',
            entityId: latte.id,
            action: 'upsert',
            payload: { sellPrice: 1 }
          }
        ]
      }
    });
    assert.equal(crossPush.status, 200);
    assert.equal(crossPush.json.results[0].status, 'rejected');
    assert.equal(crossPush.json.results[0].code, 'FORBIDDEN');
  } finally {
    await ctx.close();
  }
});

test('sync push isolates per-mutation errors and returns needs_approval for cashier over-discount', async () => {
  const ctx = await createTestContext();
  try {
    const { kasirToken, latte } = await seedReportContext(ctx);

    const shiftId = '12121212-1212-4212-8212-121212121212';
    const orderId1 = '23232323-2323-4323-8323-232323232323';
    const orderId2 = '34343434-3434-4434-8434-343434343434';

    const validShift = {
      mutationId: 'mut-shift-iso-1',
      entityType: 'shift',
      entityId: shiftId,
      action: 'create',
      payload: {
        openingCash: 50000
      }
    };

    // Store default cashierMaxDiscountPct is 10%; cashier requests 50% discount without approvalToken
    const kasirOverDiscountOrder = {
      mutationId: 'mut-order-disc-1',
      entityType: 'order',
      entityId: orderId1,
      action: 'create',
      payload: {
        id: orderId1,
        receiptNumber: 'OFF-141126-D-0001',
        orderType: 'take_away',
        discountType: 'percent',
        discountValue: 50,
        items: [{ productId: latte.id, qty: 1 }],
        payments: [{ method: 'cash', amount: 16500 }]
      }
    };

    // Missing product triggers per-mutation AppError (PRODUCT_NOT_FOUND) mapped to status 'error'
    const missingProductOrder = {
      mutationId: 'mut-order-missing-prod',
      entityType: 'order',
      entityId: '99999999-9999-4999-8999-999999999999',
      action: 'create',
      payload: {
        id: '99999999-9999-4999-8999-999999999999',
        receiptNumber: 'OFF-141126-D-0003',
        orderType: 'take_away',
        items: [{ productId: '00000000-0000-4000-8000-000000000000', qty: 1 }],
        payments: [{ method: 'cash', amount: 10000 }]
      }
    };

    const validSecondOrder = {
      mutationId: 'mut-order-valid-2',
      entityType: 'order',
      entityId: orderId2,
      action: 'create',
      payload: {
        id: orderId2,
        receiptNumber: 'OFF-141126-D-0002',
        orderType: 'take_away',
        items: [{ productId: latte.id, qty: 1 }],
        payments: [{ method: 'cash', amount: 33000 }]
      }
    };

    const batchRes = await ctx.request('POST', '/api/sync/push', {
      token: kasirToken,
      body: {
        mutations: [validShift, kasirOverDiscountOrder, missingProductOrder, validSecondOrder]
      }
    });

    assert.equal(batchRes.status, 200);
    assert.equal(batchRes.json.results.length, 4);
    assert.equal(batchRes.json.results[0].status, 'applied');
    assert.equal(batchRes.json.results[1].status, 'needs_approval');
    assert.equal(batchRes.json.results[1].code, 'SUPERVISOR_APPROVAL_REQUIRED');
    assert.equal(batchRes.json.results[1].httpStatus, 403);
    assert.equal(batchRes.json.results[2].status, 'error');
    assert.equal(batchRes.json.results[2].code, 'PRODUCT_NOT_FOUND');
    assert.equal(batchRes.json.results[2].httpStatus, 404);
    assert.equal(batchRes.json.results[3].status, 'applied');
  } finally {
    await ctx.close();
  }
});

test('sync push supports variant_group, product links, and client item UUID for immediate void', async () => {
  const ctx = await createTestContext();
  try {
    const { ownerToken, cat } = await seedReportContext(ctx);

    const clientGrpId = '45454545-4545-4545-8545-454545454545';
    const clientOptId = '56565656-5656-4656-8656-565656565656';
    const clientProdId = '67676767-6767-4767-8767-676767676767';
    const clientOrderId = '78787878-7878-4878-8878-787878787878';
    const clientItemId = '89898989-8989-4898-8898-898989898989';

    const mutGrp = {
      mutationId: 'mut-vg-1',
      entityType: 'variant_group',
      entityId: clientGrpId,
      action: 'create',
      payload: {
        id: clientGrpId,
        name: 'Topping Sync',
        selectionType: 'multi',
        options: [
          {
            id: clientOptId,
            name: 'Puding',
            extraPrice: 3000,
            extraCostPrice: 1000
          }
        ]
      }
    };

    const mutProd = {
      mutationId: 'mut-prod-1',
      entityType: 'product',
      entityId: clientProdId,
      action: 'create',
      payload: {
        id: clientProdId,
        categoryId: cat.id,
        name: 'Milk Tea',
        sellPrice: 20000,
        variantGroupIds: [clientGrpId]
      }
    };

    const mutOrder = {
      mutationId: 'mut-ord-1',
      entityType: 'order',
      entityId: clientOrderId,
      action: 'create',
      payload: {
        id: clientOrderId,
        orderType: 'dine_in',
        saveAsOpenBill: true,
        items: [
          {
            id: clientItemId,
            productId: clientProdId,
            qty: 1,
            selectedOptionIds: [clientOptId]
          }
        ]
      }
    };

    const pushRes = await ctx.request('POST', '/api/sync/push', {
      token: ownerToken,
      body: {
        mutations: [mutGrp, mutProd, mutOrder]
      }
    });

    assert.equal(pushRes.status, 200);
    assert.equal(pushRes.json.results.length, 3);
    assert.equal(pushRes.json.results[0].status, 'applied');
    assert.equal(pushRes.json.results[1].status, 'applied');
    assert.equal(pushRes.json.results[2].status, 'applied');

    // Void the item immediately using clientItemId
    const voidRes = await ctx.request('POST', `/api/orders/${clientOrderId}/items/${clientItemId}/void`, {
      token: ownerToken,
      body: { reason: 'Salah input' }
    });

    assert.equal(voidRes.status, 200);
    assert.equal(voidRes.json.order.items[0].id, clientItemId);
    assert.equal(voidRes.json.order.items[0].isVoided, true);
  } finally {
    await ctx.close();
  }
});

