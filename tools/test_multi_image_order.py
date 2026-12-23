import urllib.request
import json
import base64
import time
import struct
import zlib

SUPABASE_URL = "https://nxauemxxmkxjthjeybpr.supabase.co"
ANON_KEY = __import__("os").environ["SUPABASE_ANON_KEY"]

def create_order(customer_name, customer_phone, notes, has_prescription=True):
    url = f"{SUPABASE_URL}/functions/v1/create-order"
    headers = {
        "Content-Type": "application/json",
        "apikey": ANON_KEY,
        "Authorization": f"Bearer {ANON_KEY}"
    }
    payload = {
        "customer_name": customer_name,
        "customer_phone": customer_phone,
        "delivery_address": "بساط كريم الدين - بجوار صيدلية د. مها",
        "customer_notes": notes,
        "has_prescription": has_prescription,
        "items": [],
        "order_type": "delivery"
    }
    req = urllib.request.Request(url, data=json.dumps(payload).encode('utf-8'), headers=headers, method='POST')
    with urllib.request.urlopen(req) as resp:
        return json.loads(resp.read().decode('utf-8'))

def upload_image(order_id, filename, image_bytes, content_type="image/jpeg"):
    url = f"{SUPABASE_URL}/functions/v1/upload-prescription"
    boundary = "----MultiImageBoundaryTest12345"
    
    body = bytearray()
    body.extend(f"--{boundary}\r\n".encode('utf-8'))
    body.extend(b'Content-Disposition: form-data; name="order_id"\r\n\r\n')
    body.extend(order_id.encode('utf-8'))
    
    body.extend(f"\r\n--{boundary}\r\n".encode('utf-8'))
    body.extend(f'Content-Disposition: form-data; name="file"; filename="{filename}"\r\n'.encode('utf-8'))
    body.extend(f"Content-Type: {content_type}\r\n\r\n".encode('utf-8'))
    body.extend(image_bytes)
    body.extend(f"\r\n--{boundary}--\r\n".encode('utf-8'))
    
    headers = {
        "Content-Type": f"multipart/form-data; boundary={boundary}",
        "apikey": ANON_KEY,
        "Authorization": f"Bearer {ANON_KEY}"
    }
    req = urllib.request.Request(url, data=bytes(body), headers=headers, method='POST')
    with urllib.request.urlopen(req) as resp:
        return json.loads(resp.read().decode('utf-8'))

def make_png(width, height, color):
    raw_filtered = bytearray()
    for y in range(height):
        raw_filtered.append(0)
        raw_filtered.extend(struct.pack("!BBB", *color) * width)
    compressed = zlib.compress(bytes(raw_filtered))
    png = bytearray(b"\x89PNG\r\n\x1a\n")
    ihdr_data = struct.pack("!IIBBBBB", width, height, 8, 2, 0, 0, 0)
    png.extend(struct.pack("!I", len(ihdr_data)))
    png.extend(b"IHDR")
    png.extend(ihdr_data)
    png.extend(struct.pack("!I", zlib.crc32(b"IHDR" + ihdr_data)))
    png.extend(struct.pack("!I", len(compressed)))
    png.extend(b"IDAT")
    png.extend(compressed)
    png.extend(struct.pack("!I", zlib.crc32(b"IDAT" + compressed)))
    png.extend(struct.pack("!I", 0))
    png.extend(b"IEND")
    png.extend(struct.pack("!I", zlib.crc32(b"IEND")))
    return bytes(png)

if __name__ == "__main__":
    print("=== Creating Single Order with MULTIPLE Photos (Prescription + Medicine Box) ===")
    order_data = create_order(
        customer_name="م. أحمد صقر (طلب مجمع: روشتة + علبة دواء)",
        customer_phone="01034677545",
        notes="روشتة كشف باطنة + علبة دواء ضغط إضافية نفس العلبة المرفقة",
        has_prescription=True
    )
    order = order_data["order"]
    order_id = order["id"]
    order_num = order["order_number"]
    print(f"Order Created: {order_num} (ID: {order_id})")

    # Image 1: Prescription (Dark Green)
    rx_image = make_png(100, 100, (16, 91, 69))
    print("Uploading Image 1: Prescription (doctor_prescription.png)...")
    res1 = upload_image(order_id, "doctor_prescription.png", rx_image, "image/png")
    print("Image 1 result:", res1["success"], res1["prescription"]["storage_path"])

    # Image 2: Medicine Box (Teal/Emerald)
    box_image = make_png(100, 100, (37, 211, 102))
    print("Uploading Image 2: Medicine Box (panadol_box_photo.jpg)...")
    res2 = upload_image(order_id, "panadol_box_photo.jpg", box_image, "image/jpeg")
    print("Image 2 result:", res2["success"], res2["prescription"]["storage_path"])

    print("\nCalling notify-admins to verify Telegram delivery of BOTH photos...")
    notify_url = f"{SUPABASE_URL}/functions/v1/notify-admins"
    req = urllib.request.Request(
        notify_url,
        data=json.dumps({"order_id": order_id}).encode('utf-8'),
        headers={
            "Content-Type": "application/json",
            "apikey": ANON_KEY,
            "Authorization": f"Bearer {ANON_KEY}"
        },
        method="POST"
    )
    with urllib.request.urlopen(req) as resp:
        notify_res = json.loads(resp.read().decode('utf-8'))
        print("Telegram Notification Response:")
        print(json.dumps(notify_res, indent=2, ensure_ascii=False))
