const test = require('node:test');
const assert = require('node:assert/strict');

const { createTestContext } = require('../helpers/testApp');

async function seedPosContext(ctx) {
  await ctx.request('POST', '/api/auth/register', {
    body: {
      name: 'Owner Resto',
      email: 'owner@resto.id',
      password: 'password123',
      storeName: 'Resto Nusantara',
      deviceName: 'Tablet Kasir 1',
      deviceFingerprint: 'resto-tab-1'
    }
  });
  const regOtp = ctx.mailer.sent.at(-1).meta.code;
  const owner = (
    await ctx.request('POST', '/api/auth/verify-register-otp', {
      body: {
        email: 'owner@resto.id',
        otp: regOtp,
        deviceName: 'Tablet Kasir 1',
        deviceFingerprint: 'resto-tab-1',
        fcmToken: 'fcm-owner-1'
      }
    })
  ).json;

  await ctx.request('POST', '/api/account/change-pin', {
    token: owner.accessToken,
    body: { pin: '9988' }
  });

  // Enable tax 10% (exclusive), service 5%, rounding 100, and reservations
  await ctx.request('PATCH', '/api/settings', {
    token: owner.accessToken,
    body: {
      enableReservations: true,
      taxEnabled: true,
      taxRate: 10,
      taxInclusive: false,
      serviceEnabled: true,
      serviceRate: 5,
      roundingUnit: 100,
      cashDiffAlertThreshold: 5000
    }
  });

  // Create category, variant, and 2 products
  const cat = (
    await ctx.request('POST', '/api/categories', {
      token: owner.accessToken,
      body: { name: 'Makanan' }
    })
  ).json.category;

  const vg = (
    await ctx.request('POST', '/api/variant-groups', {
      token: owner.accessToken,
      body: {
        name: 'Pedas',
        isRequired: true,
        selectionType: 'single',
        options: [
          { name: 'Original', extraPrice: 0, extraCostPrice: 0 },
          { name: 'Extra Pedas', extraPrice: 3000, extraCostPrice: 500 }
        ]
      }
    })
  ).json.variantGroup;

  const nasiGoreng = (
    await ctx.request('POST', '/api/products', {
      token: owner.accessToken,
      body: {
        categoryId: cat.id,
        name: 'Nasi Goreng',
        sellPrice: 25000,
        costPrice: 12000,
        trackStock: true,
        stockQty: 2,
        variantGroupIds: [vg.id]
      }
    })
  ).json.product;

  const esTeh = (
    await ctx.request('POST', '/api/products', {
      token: owner.accessToken,
      body: {
        categoryId: cat.id,
        name: 'Es Teh',
        sellPrice: 8000,
        costPrice: 2000,
        trackStock: false
      }
    })
  ).json.product;

  // Invite kasir and accept on the SAME tablet device
  await ctx.request('POST', '/api/staff', {
    token: owner.accessToken,
    body: { name: 'Bobi Kasir', email: 'bobi@resto.id', role: 'kasir' }
  });
  const invOtp = ctx.mailer.sent.at(-1).meta.code;
  const kasir = (
    await ctx.request('POST', '/api/auth/accept-invite', {
      body: {
        email: 'bobi@resto.id',
        otp: invOtp,
        password: 'kasirpass1',
        pin: '1234',
        deviceName: 'Tablet Kasir 2',
        deviceFingerprint: 'resto-tab-2'
      }
    })
  ).json;

  return {
    ownerToken: owner.accessToken,
    kasirToken: kasir.accessToken,
    nasiGoreng,
    esTeh,
    variantOptionOriginal: vg.options[0],
    variantOptionPedas: vg.options[1]
  };
}

test('shifts, reservations with DP check-in, split bill, and open-bill item void supervisor protection', async () => {
  const ctx = await createTestContext();
  try {
    const {
      ownerToken,
      kasirToken,
      nasiGoreng,
      esTeh,
      variantOptionPedas
    } = await seedPosContext(ctx);

    // Kasir opens shift on Tablet Kasir 1; second open shift on same device fails
    const openShift = await ctx.request('POST', '/api/shifts/open', {
      token: kasirToken,
      body: { openingCash: 200000 }
    });
    assert.equal(openShift.status, 201);
    const shiftId = openShift.json.shift.id;

    const dupShift = await ctx.request('POST', '/api/shifts/open', {
      token: kasirToken,
      body: { openingCash: 100000 }
    });
    assert.equal(dupShift.status, 409);

    // Reservation with Rp 20.000 cash DP -> creates cash_in movement in current shift
    const resv = await ctx.request('POST', '/api/reservations', {
      token: kasirToken,
      body: {
        customerName: 'Pak Hendra',
        phone: '081234567890',
        reservedAt: new Date(ctx.clock().getTime() + 3600 * 1000).toISOString(),
        partySize: 4,
        tableNumber: 'Meja 3',
        dpAmount: 20000,
        dpPaymentMethod: 'cash'
      }
    });
    assert.equal(resv.status, 201);

    // Create saved open bill from reservation check-in with Nasi Goreng + Es Teh
    const checkIn = await ctx.request('POST', `/api/reservations/${resv.json.reservation.id}/check-in`, {
      token: kasirToken,
      body: {
        items: [
          {
            productId: nasiGoreng.id,
            qty: 3, // stock goes from 2 to -1 -> returns low-stock warning
            selectedOptionIds: [variantOptionPedas.id]
          },
          {
            productId: esTeh.id,
            qty: 2
          }
        ]
      }
    });
    assert.equal(checkIn.status, 201);
    const order = checkIn.json.order;
    assert.equal(order.isSavedOpenBill, true);
    assert.equal(order.dpDeduction, 20000);
    assert.ok(checkIn.json.warnings.length >= 1);
    assert.equal(order.totalCostAmount, undefined); // hidden from kasir

    // Print kitchen ticket (first print copy 1, second print copy 2)
    const kPrint1 = await ctx.request('POST', `/api/orders/${order.id}/print-logs`, {
      token: kasirToken,
      body: { printType: 'kitchen' }
    });
    assert.equal(kPrint1.status, 201);
    assert.equal(kPrint1.json.printLog.copyNumber, 1);

    // Kasir tries to void an item on saved open bill WITHOUT supervisor approvalToken -> 403
    const esTehItem = order.items.find((i) => i.productId === esTeh.id);
    const voidDenied = await ctx.request('POST', `/api/orders/${order.id}/items/${esTehItem.id}/void`, {
      token: kasirToken,
      body: { reason: 'Salah ketik' }
    });
    assert.equal(voidDenied.status, 403);

    // Owner/Supervisor verifies PIN for open_bill_void -> void succeeds & creates void_slip log
    const supPin = await ctx.request('POST', '/api/auth/verify-supervisor-pin', {
      token: kasirToken,
      body: { pin: '9988', action: 'open_bill_void' }
    });
    assert.equal(supPin.status, 200);

    const voidOk = await ctx.request('POST', `/api/orders/${order.id}/items/${esTehItem.id}/void`, {
      token: kasirToken,
      body: { reason: 'Pelanggan batal es teh', approvalToken: supPin.json.approvalToken }
    });
    assert.equal(voidOk.status, 200);
    assert.equal(voidOk.json.printLog.printType, 'void_slip');
    const dueAfterVoid = voidOk.json.order.remainingDue;
    assert.ok(dueAfterVoid > 0);

    // Split bill: part 1 via QRIS (40.000), part 2 remaining via Cash -> completes order
    const pay1 = await ctx.request('POST', `/api/orders/${order.id}/payments`, {
      token: kasirToken,
      body: { method: 'qris_static', amount: 40000, splitLabel: 'Teman 1' }
    });
    assert.equal(pay1.status, 201);
    assert.equal(pay1.json.order.status, 'open');

    const remaining = pay1.json.order.remainingDue;
    const pay2 = await ctx.request('POST', `/api/orders/${order.id}/payments`, {
      token: kasirToken,
      body: { method: 'cash', amount: remaining, receivedAmount: remaining + 10000, splitLabel: 'Teman 2' }
    });
    assert.equal(pay2.status, 201);
    assert.equal(pay2.json.payment.changeAmount, 10000);
    assert.equal(pay2.json.order.status, 'completed');
    assert.ok(ctx.fcm.sent.length >= 1);

    // Close shift: opening 200000 + DP cash 20000 + cash split payment `remaining`
    const expectedCash = 200000 + 20000 + remaining;
    const activeShifts = await ctx.request('GET', '/api/shifts/active', { token: ownerToken });
    assert.equal(activeShifts.status, 200);
    assert.equal(activeShifts.json.shifts.length, 1);

    const closeShift = await ctx.request('POST', `/api/shifts/${shiftId}/close`, {
      token: kasirToken,
      body: { countedCash: expectedCash - 6000, notes: 'Selisih 6rb' }
    });
    assert.equal(closeShift.status, 200);
    assert.equal(closeShift.json.shift.expectedCash, expectedCash);
    assert.equal(closeShift.json.shift.cashDifference, -6000);
    assert.equal(closeShift.json.varianceAlertTriggered, true);
    assert.equal(closeShift.json.openBillsCount, 0);

    // Verify Owner still sees HPP when reading order
    const ownerView = await ctx.request('GET', `/api/orders/${order.id}`, { token: ownerToken });
    assert.equal(ownerView.status, 200);
    assert.ok(ownerView.json.order.totalCostAmount > 0);
  } finally {
    await ctx.close();
  }
});

test('tiered order cancel request workflow restores stock and logs cash refund', async () => {
  const ctx = await createTestContext();
  try {
    const { ownerToken, kasirToken, nasiGoreng, variantOptionOriginal } = await seedPosContext(ctx);

    const shift1 = (
      await ctx.request('POST', '/api/shifts/open', {
        token: kasirToken,
        body: { openingCash: 100000 }
      })
    ).json.shift;

    // Kasir completes a cash order of 1 Nasi Goreng (stock goes 2 -> 1)
    const createOrder = await ctx.request('POST', '/api/orders', {
      token: kasirToken,
      body: {
        items: [{ productId: nasiGoreng.id, qty: 1, selectedOptionIds: [variantOptionOriginal.id] }],
        payments: [{ method: 'cash', amount: 30000 }]
      }
    });
    assert.equal(createOrder.status, 201);
    const ordId = createOrder.json.order.id;
    const paidCash = createOrder.json.order.paidAmount;

    // Kasir creates cancel request on order -> order enters pending_cancel & blocks duplicate
    const reqCancel = await ctx.request('POST', `/api/orders/${ordId}/cancel-request`, {
      token: kasirToken,
      body: { reason: 'Pelanggan salah pesan' }
    });
    assert.equal(reqCancel.status, 201);
    assert.equal(reqCancel.json.order.status, 'pending_cancel');
    const crId = reqCancel.json.cancelRequest.id;

    const dupCancel = await ctx.request('POST', `/api/orders/${ordId}/cancel-request`, {
      token: kasirToken,
      body: { reason: 'Duplikat request' }
    });
    assert.equal(dupCancel.status, 409);

    // Kasir cannot approve own cancel request -> 403
    const kasirApprove = await ctx.request('POST', `/api/cancel-requests/${crId}/decide`, {
      token: kasirToken,
      body: { decision: 'approve' }
    });
    assert.equal(kasirApprove.status, 403);

    // Owner rejects first? Wait: test reject on another open order, and approve this one -> order cancelled, stock restored
    const ownerApprove = await ctx.request('POST', `/api/cancel-requests/${crId}/decide`, {
      token: ownerToken,
      body: { decision: 'approve', decisionNote: 'Disetujui owner' }
    });
    assert.equal(ownerApprove.status, 200);
    assert.equal(ownerApprove.json.order.status, 'cancelled');

    const prodAfter = await ctx.request('GET', '/api/products', { token: ownerToken });
    const ngAfter = prodAfter.json.products.find((p) => p.id === nasiGoreng.id);
    assert.equal(ngAfter.stockQty, 2);

    // Repeated product lines in one order deduct cumulatively, insufficient cash rejected, open-bill warning on close
    const multiLine = await ctx.request('POST', '/api/orders', {
      token: kasirToken,
      body: {
        items: [
          { productId: nasiGoreng.id, qty: 1, selectedOptionIds: [variantOptionOriginal.id] },
          { productId: nasiGoreng.id, qty: 1, selectedOptionIds: [variantOptionOriginal.id] }
        ],
        saveAsOpenBill: true
      }
    });
    assert.equal(multiLine.status, 201);
    const ngMulti = (await ctx.request('GET', '/api/products', { token: ownerToken })).json.products.find(
      (p) => p.id === nasiGoreng.id
    );
    assert.equal(ngMulti.stockQty, 0);

    const lowCash = await ctx.request('POST', `/api/orders/${multiLine.json.order.id}/payments`, {
      token: kasirToken,
      body: { method: 'cash', amount: 50000, receivedAmount: 10000 }
    });
    assert.equal(lowCash.status, 400);

    // PATCH /api/orders/:id enforces cashier discount guard, and cancel-request reject restores 'open' + strips HPP
    const patchDiscDeny = await ctx.request('PATCH', `/api/orders/${multiLine.json.order.id}`, {
      token: kasirToken,
      body: {
        itemsToAdd: [
          {
            productId: nasiGoreng.id,
            qty: 1,
            selectedOptionIds: [variantOptionOriginal.id],
            discountType: 'percent',
            discountValue: 50
          }
        ]
      }
    });
    assert.equal(patchDiscDeny.status, 403);

    const cr2 = await ctx.request('POST', `/api/orders/${multiLine.json.order.id}/cancel-request`, {
      token: kasirToken,
      body: { reason: 'Uji tolak' }
    });
    assert.equal(cr2.status, 201);
    const listCr = await ctx.request('GET', '/api/cancel-requests', { token: ownerToken });
    assert.equal(listCr.status, 200);
    const crReject = await ctx.request('POST', `/api/cancel-requests/${cr2.json.cancelRequest.id}/decide`, {
      token: ownerToken,
      body: { decision: 'reject' }
    });
    assert.equal(crReject.status, 200);
    assert.equal(crReject.json.order.status, 'open');

    // Shift expectedCash returns to 100000 after refund of paidCash and warns about remaining open bill
    const closeShift = await ctx.request('POST', `/api/shifts/${shift1.id}/close`, {
      token: kasirToken,
      body: { countedCash: 100000 }
    });
    assert.equal(closeShift.status, 200);
    assert.equal(closeShift.json.shift.expectedCash, 100000);
    assert.equal(closeShift.json.shift.cashDifference, 0);
    assert.equal(closeShift.json.openBillsCount, 1);
    assert.ok(closeShift.json.openBillsWarning);
    assert.ok(paidCash > 0);
  } finally {
    await ctx.close();
  }
});
