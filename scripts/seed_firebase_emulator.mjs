// Seed demo Firebase Emulator Suite — versi Node (tanpa Python).
// Jalankan setelah `firebase emulators:start`:
//     node scripts/seed_firebase_emulator.mjs
// Setara scripts/seed_firebase_emulator.py: akun admin/customer,
// profil users/{uid} ber-role, 8 produk, 4 kategori. Idempotent.
import { readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = join(dirname(fileURLToPath(import.meta.url)), "..");
const BASE = "http://localhost:9099/identitytoolkit.googleapis.com/v1";
const FS =
  "http://localhost:8080/v1/projects/demo-wibakery/databases/(default)/documents";

async function req(method, url, data) {
  const res = await fetch(url, {
    method,
    headers: {
      "Content-Type": "application/json",
      Authorization: "Bearer owner",
    },
    body: data === undefined ? undefined : JSON.stringify(data),
  });
  if (!res.ok) throw new Error(`${method} ${url} -> ${res.status}`);
  const text = await res.text();
  return text ? JSON.parse(text) : {};
}

async function signin(email, pw) {
  const body = { email, password: pw, returnSecureToken: true };
  try {
    return await req("POST", `${BASE}/accounts:signUp?key=fake-api-key`, body);
  } catch {
    return await req(
      "POST",
      `${BASE}/accounts:signInWithPassword?key=fake-api-key`,
      body,
    );
  }
}

const S = (v) => ({ stringValue: v });
const I = (v) => ({ integerValue: String(v) });

async function profile(uid, name, email, phone, role) {
  const fields = {
    name: S(name),
    email: S(email),
    phone: S(phone),
    role: S(role),
    photo: { nullValue: null },
    created_at: S("2026-12-13T00:00:00.000"),
    updated_at: S("2026-12-13T00:00:00.000"),
  };
  await req("PATCH", `${FS}/users/${uid}`, { fields });
}

async function main() {
  const admin = await signin("admin@wibbakery.com", "admin123");
  const cust = await signin("fanduy@gmail.com", "customer123");
  await profile(
    admin.localId,
    "Admin Bakery",
    "admin@wibbakery.com",
    "0812000000",
    "admin",
  );
  await profile(
    cust.localId,
    "Customer Demo",
    "fanduy@gmail.com",
    "0813000000",
    "customer",
  );
  console.log(`admin uid ${admin.localId} | customer uid ${cust.localId}`);

  const existing = await req("GET", `${FS}/products?pageSize=1`);
  let items = null;
  if (existing.documents?.length) {
    console.log("collection products sudah terisi, seed produk dilewati");
  } else {
    items = JSON.parse(
      readFileSync(join(ROOT, "assets/data/products.json"), "utf8"),
    ).data;
  }

  if (items) {
    for (const [i, it] of items.entries()) {
      const fields = {
        product_id: I(i + 1),
        category_id: I(1),
        category_name: S(it.category),
        product_name: S(it.name),
        description: S(it.description),
        price: { doubleValue: it.price },
        image: S(it.image),
        status: S("active"),
        sold: I(it.sold),
        rating: { doubleValue: it.rating },
        created_at: S("2026-12-13T00:00:00.000"),
        stock: I(20),
      };
      await req("POST", `${FS}/products`, { fields });
    }
    console.log(`seeded ${items.length} produk`);
  }

  // Kategori: unik dari products.json, status integer 1 (query
  // watchCategories: where status == 1). PATCH = idempotent.
  let src = items;
  if (!src) {
    const prods = await req("GET", `${FS}/products?pageSize=100`);
    src = (prods.documents ?? []).map((d) => ({
      category: d.fields.category_name.stringValue,
    }));
  }
  const seen = [...new Set(src.map((it) => it.category))];
  for (const [i, name] of seen.entries()) {
    const fields = {
      category_id: I(i + 1),
      category_name: S(name),
      description: S(`Koleksi ${name} WIB Bakery`),
      image: S(""),
      status: I(1),
    };
    await req("PATCH", `${FS}/categories/${i + 1}`, { fields });
  }
  console.log(`seeded ${seen.length} kategori: ${seen.join(", ")}`);
}

main().catch((e) => {
  console.error(e.message);
  process.exit(1);
});
