"""Seed demo Firebase Emulator Suite (Pertemuan 11-12).

Jalankan setelah `firebase emulators:start`:
    python scripts/seed_firebase_emulator.py

Membuat akun admin/customer, profil users/{uid} dengan role,
8 produk dari assets/data/products.json ke collection products,
dan kategori unik ke collection categories. Aman dijalankan ulang.
"""
import json
import pathlib
import urllib.error
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parent.parent
BASE = "http://localhost:9099/identitytoolkit.googleapis.com/v1"
FS = "http://localhost:8080/v1/projects/demo-wibakery/databases/(default)/documents"


def req(method, url, data=None, tok=None):
    r = urllib.request.Request(
        url,
        data=json.dumps(data).encode() if data is not None else None,
        headers={
            "Content-Type": "application/json",
            **({"Authorization": f"Bearer {tok}"} if tok else {}),
        },
        method=method,
    )
    with urllib.request.urlopen(r) as resp:
        return json.loads(resp.read() or b"{}")


def signin(email, pw):
    try:
        return req(
            "POST",
            f"{BASE}/accounts:signUp?key=fake-api-key",
            {"email": email, "password": pw, "returnSecureToken": True},
            tok="owner",
        )
    except urllib.error.HTTPError:
        return req(
            "POST",
            f"{BASE}/accounts:signInWithPassword?key=fake-api-key",
            {"email": email, "password": pw, "returnSecureToken": True},
            tok="owner",
        )


def profile(uid, name, email, phone, role):
    f = {
        "name": {"stringValue": name},
        "email": {"stringValue": email},
        "phone": {"stringValue": phone},
        "role": {"stringValue": role},
        "photo": {"nullValue": None},
        "created_at": {"stringValue": "2026-12-13T00:00:00.000"},
        "updated_at": {"stringValue": "2026-12-13T00:00:00.000"},
    }
    req("PATCH", f"{FS}/users/{uid}", {"fields": f}, tok="owner")


def main():
    admin = signin("admin@wibbakery.com", "admin123")
    cust = signin("fanduy@gmail.com", "customer123")
    profile(admin["localId"], "Admin Bakery", "admin@wibbakery.com", "0812000000", "admin")
    profile(cust["localId"], "Customer Demo", "fanduy@gmail.com", "0813000000", "customer")
    print("admin uid", admin["localId"], "| customer uid", cust["localId"])

    existing = req("GET", f"{FS}/products?pageSize=1", tok="owner")
    if existing.get("documents"):
        print("collection products sudah terisi, seed produk dilewati")
        items = None
    else:
        items = json.loads((ROOT / "assets/data/products.json").read_text(encoding="utf-8"))["data"]

    if items is not None:
        for i, it in enumerate(items, 1):
            f = {
                "product_id": {"integerValue": str(i)},
                "category_id": {"integerValue": "1"},
                "category_name": {"stringValue": it["category"]},
                "product_name": {"stringValue": it["name"]},
                "description": {"stringValue": it["description"]},
                "price": {"doubleValue": it["price"]},
                "image": {"stringValue": it["image"]},
                "status": {"stringValue": "active"},
                "sold": {"integerValue": str(it["sold"])},
                "rating": {"doubleValue": it["rating"]},
                "created_at": {"stringValue": "2026-12-13T00:00:00.000"},
                "stock": {"integerValue": "20"},
            }
            req("POST", f"{FS}/products", {"fields": f}, tok="owner")
        print(f"seeded {len(items)} produk")

    # Kategori: unik dari products.json, status integer 1 (sesuai
    # query watchCategories: where status == 1). PATCH = idempotent.
    src = items
    if src is None:
        prods = req("GET", f"{FS}/products?pageSize=100", tok="owner")
        src = [
            {"category": d["fields"]["category_name"]["stringValue"]}
            for d in prods.get("documents", [])
        ]
    seen = []
    for it in src:
        if it["category"] not in seen:
            seen.append(it["category"])
    for cid, name in enumerate(seen, 1):
        f = {
            "category_id": {"integerValue": str(cid)},
            "category_name": {"stringValue": name},
            "description": {"stringValue": f"Koleksi {name} WIB Bakery"},
            "image": {"stringValue": ""},
            "status": {"integerValue": "1"},
        }
        req("PATCH", f"{FS}/categories/{cid}", {"fields": f}, tok="owner")
    print(f"seeded {len(seen)} kategori: {', '.join(seen)}")


if __name__ == "__main__":
    main()
