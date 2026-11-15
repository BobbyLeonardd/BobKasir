const test = require('node:test');
const assert = require('node:assert/strict');

const { createTestContext } = require('../helpers/testApp');

async function seedStoreWithOwnerAndKasir(ctx) {
  await ctx.request('POST', '/api/auth/register', {
    body: {
      name: 'Owner Toko',
      email: 'owner@toko.id',
      password: 'password123',
      storeName: 'Toko Jaya',
      deviceName: 'Tab Owner',
      deviceFingerprint: 'toko-fp-1'
    }
  });
  const regOtp = ctx.mailer.sent.at(-1).meta.code;
  const ownerSession = (
    await ctx.request('POST', '/api/auth/verify-register-otp', {
      body: {
        email: 'owner@toko.id',
        otp: regOtp,
        deviceName: 'Tab Owner',
        deviceFingerprint: 'toko-fp-1'
      }
    })
  ).json;

  await ctx.request('POST', '/api/staff', {
    token: ownerSession.accessToken,
    body: { name: 'Kasir Toko', email: 'kasir@toko.id', role: 'kasir' }
  });
  const invOtp = ctx.mailer.sent.at(-1).meta.code;
  const kasirSession = (
    await ctx.request('POST', '/api/auth/accept-invite', {
      body: {
        email: 'kasir@toko.id',
        otp: invOtp,
        password: 'kasirpass1',
        pin: '1234',
        deviceName: 'Tab Kasir',
        deviceFingerprint: 'toko-fp-2'
      }
    })
  ).json;

  return { ownerToken: ownerSession.accessToken, kasirToken: kasirSession.accessToken };
}

test('catalog CRUD enforces HPP privacy, unique SKU, decimal stock adjustments, and barcode lookup', async () => {
  const ctx = await createTestContext();
  try {
    const { ownerToken, kasirToken } = await seedStoreWithOwnerAndKasir(ctx);

    // Kasir cannot create categories
    const kasirCat = await ctx.request('POST', '/api/categories', {
      token: kasirToken,
      body: { name: 'Minuman' }
    });
    assert.equal(kasirCat.status, 403);

    // Owner creates categories
    const cat1 = await ctx.request('POST', '/api/categories', {
      token: ownerToken,
      body: { name: 'Kopi', sortOrder: 1 }
    });
    assert.equal(cat1.status, 201);
    const categoryId = cat1.json.category.id;

    // Owner creates variant group with options + extraCostPrice
    const vg = await ctx.request('POST', '/api/variant-groups', {
      token: ownerToken,
      body: {
        name: 'Ukuran Cup',
        isRequired: true,
        selectionType: 'single',
        options: [
          { name: 'Regular', extraPrice: 0, extraCostPrice: 0, sortOrder: 1 },
          { name: 'Large', extraPrice: 5000, extraCostPrice: 1500, sortOrder: 2 }
        ]
      }
    });
    assert.equal(vg.status, 201);
    assert.equal(vg.json.variantGroup.options.length, 2);

    // Owner creates retail decimal-qty tracked product with barcode SKU and open-price F&B item
    const prodKg = await ctx.request('POST', '/api/products', {
      token: ownerToken,
      body: {
        categoryId,
        name: 'Biji Kopi Arabica',
        sellPrice: 120000,
        costPrice: 75000,
        sku: '8991234567890',
        unit: 'kg',
        allowDecimalQty: true,
        trackStock: true,
        stockQty: 10.5,
        variantGroupIds: [vg.json.variantGroup.id]
      }
    });
    assert.equal(prodKg.status, 201);
    assert.equal(prodKg.json.product.stockQty, 10.5);
    assert.equal(prodKg.json.product.costPrice, 75000);

    // Duplicate SKU on non-deleted product rejected
    const dupSku = await ctx.request('POST', '/api/products', {
      token: ownerToken,
      body: {
        categoryId,
        name: 'Produk Duplikat',
        sellPrice: 10000,
        sku: '8991234567890'
      }
    });
    assert.equal(dupSku.status, 409);

    // Open price item
    const prodOpen = await ctx.request('POST', '/api/products', {
      token: ownerToken,
      body: {
        categoryId,
        name: 'Tambahan Khusus',
        sellPrice: 0,
        isOpenPrice: true
      }
    });
    assert.equal(prodOpen.status, 201);
    assert.equal(prodOpen.json.product.isOpenPrice, true);

    // Kasir reads product & scans barcode, HPP costPrice & extraCostPrice hidden
    const barcodeRes = await ctx.request('GET', '/api/products/barcode/8991234567890', {
      token: kasirToken
    });
    assert.equal(barcodeRes.status, 200);
    assert.equal(barcodeRes.json.product.name, 'Biji Kopi Arabica');
    assert.equal(barcodeRes.json.product.costPrice, undefined);
    assert.equal(barcodeRes.json.product.variantGroups[0].variantGroup.options[1].extraCostPrice, undefined);

    // Owner records stock adjustment (out 1.25 kg -> 9.25, then opname to 4 -> lowStock filter matches <= 5)
    const adjOut = await ctx.request('POST', `/api/products/${prodKg.json.product.id}/stock-adjust`, {
      token: ownerToken,
      body: { type: 'out', deltaQty: 1.25, reason: 'Rusak kemasan' }
    });
    assert.equal(adjOut.status, 200);
    assert.equal(adjOut.json.product.stockQty, 9.25);

    const adjOpname = await ctx.request('POST', `/api/products/${prodKg.json.product.id}/stock-adjust`, {
      token: ownerToken,
      body: { type: 'opname', targetQty: 4, reason: 'Stock opname sore' }
    });
    assert.equal(adjOpname.status, 200);
    assert.equal(adjOpname.json.product.stockQty, 4);

    const lowRes = await ctx.request('GET', '/api/products?lowStock=true', { token: ownerToken });
    assert.equal(lowRes.status, 200);
    assert.equal(lowRes.json.products.length, 1);
    assert.equal(lowRes.json.products[0].id, prodKg.json.product.id);

    const movRes = await ctx.request('GET', `/api/products/${prodKg.json.product.id}/stock-movements`, {
      token: ownerToken
    });
    assert.equal(movRes.status, 200);
    assert.equal(movRes.json.movements.length, 3); // initial + out + opname

    // Cannot delete category while products remain active; soft-deleting product succeeds & frees SKU
    const delCatBusy = await ctx.request('DELETE', `/api/categories/${categoryId}`, { token: ownerToken });
    assert.equal(delCatBusy.status, 400);

    const delProd = await ctx.request('DELETE', `/api/products/${prodKg.json.product.id}`, { token: ownerToken });
    assert.equal(delProd.status, 200);

    const reuseSku = await ctx.request('POST', '/api/products', {
      token: ownerToken,
      body: {
        categoryId,
        name: 'Arabica Baru',
        sellPrice: 125000,
        sku: '8991234567890'
      }
    });
    assert.equal(reuseSku.status, 201);

    // Cross-tenant variantGroupIds are rejected
    const foreignGroup = await ctx.request('POST', '/api/products', {
      token: ownerToken,
      body: {
        categoryId,
        name: 'Produk Cross Tenant',
        sellPrice: 15000,
        variantGroupIds: ['00000000-0000-4000-8000-000000009999']
      }
    });
    assert.equal(foreignGroup.status, 400);

    // Deleting remaining active product lets category delete cleanly even with soft-deleted products
    await ctx.request('DELETE', `/api/products/${prodOpen.json.product.id}`, { token: ownerToken });
    await ctx.request('DELETE', `/api/products/${reuseSku.json.product.id}`, { token: ownerToken });
    const delCatFree = await ctx.request('DELETE', `/api/categories/${categoryId}`, { token: ownerToken });
    assert.equal(delCatFree.status, 200);
  } finally {
    await ctx.close();
  }
});

test('variant options create and patch advance sync pull sequence with variant_group entityType', async () => {
  const ctx = await createTestContext();
  try {
    const { ownerToken } = await seedStoreWithOwnerAndKasir(ctx);

    const vgRes = await ctx.request('POST', '/api/variant-groups', {
      token: ownerToken,
      body: {
        name: 'Level Gula',
        selectionType: 'single',
        options: [{ name: 'Normal', extraPrice: 0 }]
      }
    });
    assert.equal(vgRes.status, 201);
    const vg = vgRes.json.variantGroup;

    const pull1 = await ctx.request('GET', '/api/sync/pull?sinceSeq=0', { token: ownerToken });
    assert.equal(pull1.status, 200);
    const seq1 = pull1.json.currentSeq;

    const clientOptId = '90909090-9090-4090-8090-909090909090';
    const optRes = await ctx.request('POST', `/api/variant-groups/${vg.id}/options`, {
      token: ownerToken,
      body: {
        id: clientOptId,
        name: 'Less Sugar',
        extraPrice: 0,
        extraCostPrice: 0
      }
    });
    assert.equal(optRes.status, 201);
    assert.equal(optRes.json.option.id, clientOptId);

    const pull2 = await ctx.request('GET', `/api/sync/pull?sinceSeq=${seq1}`, { token: ownerToken });
    assert.equal(pull2.status, 200);
    assert.ok(pull2.json.changes.length >= 1);
    const changeOptCreate = pull2.json.changes.find(
      (c) => c.entityType === 'variant_group' && c.entityId === vg.id
    );
    assert.ok(changeOptCreate);
    const seq2 = pull2.json.nextSeq;

    const patchOptRes = await ctx.request(
      'PATCH',
      `/api/variant-groups/${vg.id}/options/${clientOptId}`,
      {
        token: ownerToken,
        body: { name: 'Half Sugar' }
      }
    );
    assert.equal(patchOptRes.status, 200);
    assert.equal(patchOptRes.json.option.name, 'Half Sugar');

    const pull3 = await ctx.request('GET', `/api/sync/pull?sinceSeq=${seq2}`, { token: ownerToken });
    assert.equal(pull3.status, 200);
    assert.ok(pull3.json.changes.length >= 1);
    const changeOptPatch = pull3.json.changes.find(
      (c) => c.entityType === 'variant_group' && c.entityId === vg.id
    );
    assert.ok(changeOptPatch);
    assert.ok(changeOptPatch.payload.options.some((o) => o.name === 'Half Sugar'));
  } finally {
    await ctx.close();
  }
});

